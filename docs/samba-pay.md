# Samba Pay

API reference for the Samba Pay payment gateway.

This document covers the webhook API: the events Samba Pay sends to your
application, their payloads, how requests are signed, and how delivery behaves.
A local simulator is included so you can drive the integration end to end
without a Samba Pay account.

## Webhooks

Samba Pay notifies your application of activity (payments, invoices,
subscriptions) by sending HTTP `POST` requests to an endpoint you control. Each
request body is a single event object.

### Configuring your endpoint

You register one HTTPS endpoint that receives every event. In local
development the simulator delivers to `SAMBA_TARGET_URL`, which defaults to
`http://localhost:3000/webhooks/samba_pay`. Your endpoint should accept a JSON
`POST` at that path.

### The event object

Every delivery has the same envelope. The `type` field tells you what happened,
and `data.object` carries the resource the event is about.

| Field | Type | Description |
|---|---|---|
| `id` | string | Unique identifier for the event, prefixed `evt_`. The same value repeats if the event is redelivered. |
| `object` | string | Always `event`. |
| `api_version` | string | The API version used to render the payload. |
| `created` | integer | Unix timestamp (seconds) when the event was created. |
| `livemode` | boolean | `false` for test traffic. |
| `type` | string | The event type, e.g. `invoice.paid`. |
| `pending_webhooks` | integer | Number of endpoints still pending delivery. |
| `request` | object | The API request that caused the event, or nulls if none. |
| `data.object` | object | The resource at the time the event fired. |

Example `invoice.paid`:

```json
{
  "id": "evt_1NzC8k2eZvKYlo2C0a1bDe9F",
  "object": "event",
  "api_version": "2024-04-10",
  "created": 1718000003,
  "livemode": false,
  "type": "invoice.paid",
  "pending_webhooks": 0,
  "request": { "id": null, "idempotency_key": null },
  "data": {
    "object": {
      "id": "in_1NzC8k2eZvKYlo2CqRs7TuV8",
      "object": "invoice",
      "amount_due": 899,
      "amount_paid": 899,
      "amount_remaining": 0,
      "billing_reason": "subscription_create",
      "charge": "ch_3NzC8k2eZvKYlo2C1aBcDeFg",
      "currency": "brl",
      "customer": "cus_Qk9Pz1aB2cD3eF",
      "customer_email": "ana@example.com",
      "customer_name": "Ana Souza",
      "paid": true,
      "payment_intent": "pi_3NzC8k2eZvKYlo2C1xY9zAbC",
      "period_start": 1718000003,
      "period_end": 1720678403,
      "status": "paid",
      "subscription": "sub_1NzC8k2eZvKYlo2CqRs7TuV8",
      "lines": {
        "object": "list",
        "data": [
          {
            "id": "il_1NzC8k2eZvKYlo2CqRs7TuV8",
            "object": "line_item",
            "amount": 899,
            "currency": "brl",
            "description": "1 × Pro subscription (monthly)",
            "period": { "start": 1718000003, "end": 1720678403 },
            "plan": {
              "id": "price_1MtES03eZvKYlo2C",
              "object": "plan",
              "amount": 899,
              "currency": "brl",
              "interval": "month",
              "interval_count": 1,
              "product": "prod_NWjs8kKbJWmuuc"
            }
          }
        ]
      }
    }
  }
}
```

Full example payloads for every event type are in the bundled scenarios under
`vendor/samba/scenarios/`. You can deliver them to your endpoint with the
simulator (see [Local development](#local-development)).

### Verifying the signature

Every request carries an `X-Samba-Signature` header so your application can
confirm the payload came from Samba Pay and was not altered in transit:

```
X-Samba-Signature: t=1718000003,v1=4f9a1c2e8b7d6a5f0e3c2b1a9d8c7e6f5a4b3c2d1e0f9a8b7c6d5e4f3a2b1c0d
```

The header has two parts: `t`, the Unix timestamp when the request was signed,
and `v1`, a hex HMAC-SHA256 signature. To compute the expected signature,
concatenate the timestamp, a literal `.`, and the exact raw request body, then
HMAC that string with your endpoint's signing secret. The secret in local
development is `SAMBA_WEBHOOK_SECRET` (default `whsec_sambapay_dev`).

Sign and compare against the raw request body exactly as received, before any
JSON parsing or re-serialization, since reformatting changes the bytes and
breaks the signature. The `t` value lets you reject deliveries whose timestamp
is too far from the present if you choose to.

### Delivery and retries

Samba Pay expects your endpoint to respond with a `2xx` status within 5 seconds.
Behavior on delivery:

- If your endpoint does not return `2xx` within the timeout, or the connection
  fails, Samba Pay retries the same event. Retries happen up to 3 times total,
  5 seconds apart.
- A retried delivery carries the same event `id` and an identical body. The
  signature is recomputed each attempt, so its timestamp changes while the
  payload does not.
- Because of retries, an event may be delivered more than once.
- Events are not guaranteed to arrive in the order they occurred.
- After the final attempt, Samba Pay stops retrying that event and continues
  with the others. Each event is delivered independently.

A single action produces many events. A subscription signup, for example, emits
the customer and payment-method setup, the invoice lifecycle (`invoice.created`
→ `invoice.finalized` → `invoice.paid` → `invoice.payment_succeeded`), the
`charge.succeeded` and `payment_intent.succeeded` that collect the funds, and
the `customer.subscription.created`/`updated` that activate the subscription —
each as its own event with its own `evt_` id, all referring to the same
underlying customer and subscription. The signal that a subscription's funds
were collected is `invoice.paid`, along with its companion
`invoice.payment_succeeded`, emitted for the same invoice.

## Event types

| Type | Sent when |
|---|---|
| `payment_intent.created` | A payment intent is created at the start of a purchase. |
| `payment_intent.succeeded` | A payment intent has collected the funds successfully. |
| `payment_intent.payment_failed` | A payment intent failed, e.g. the card was declined. |
| `charge.succeeded` | A charge on a card succeeded. |
| `charge.failed` | A charge on a card was declined. |
| `payment_method.attached` | A payment method was attached to a customer. |
| `customer.updated` | A customer's details changed. |
| `customer.tax_id.created` | A tax ID was added to a customer. |
| `customer.subscription.created` | A subscription started. It may be `incomplete` until its first invoice is paid. |
| `customer.subscription.updated` | A subscription changed, e.g. its status moved to `active` or `past_due`. |
| `customer.subscription.deleted` | A subscription ended. |
| `invoice.created` | A draft invoice was created. |
| `invoice.finalized` | An invoice was finalized and is ready for payment. |
| `invoice.updated` | An invoice's details changed. |
| `invoice.paid` | An invoice was paid, e.g. a subscription's first or recurring charge. |
| `invoice.payment_succeeded` | An invoice's payment succeeded. Emitted alongside `invoice.paid` for the same invoice. |
| `invoice.payment_failed` | An invoice's payment attempt failed, e.g. a failed renewal. |

The resource in `data.object` matches the type: a `payment_intent` for
`payment_intent.*`, a `charge` for `charge.*`, a `payment_method` for
`payment_method.attached`, a `customer` for `customer.updated`, a `tax_id` for
`customer.tax_id.created`, a `subscription` for `customer.subscription.*`, and an
`invoice` for `invoice.*`.

Example `customer.subscription.deleted`:

```json
{
  "id": "evt_1NzD0p2eZvKYlo2CqRs7TuV8",
  "object": "event",
  "api_version": "2024-04-10",
  "created": 1718004600,
  "livemode": false,
  "type": "customer.subscription.deleted",
  "pending_webhooks": 0,
  "request": { "id": null, "idempotency_key": null },
  "data": {
    "object": {
      "id": "sub_1NzC8k2eZvKYlo2CqRs7TuV8",
      "object": "subscription",
      "customer": "cus_Qk9Pz1aB2cD3eF",
      "status": "canceled",
      "currency": "brl",
      "cancel_at_period_end": false,
      "canceled_at": 1718004600,
      "created": 1715326200,
      "current_period_start": 1717918200,
      "current_period_end": 1720510200,
      "start_date": 1715326200,
      "latest_invoice": "in_1NzC8k2eZvKYlo2CqRs7TuV8",
      "items": {
        "object": "list",
        "data": [
          {
            "id": "si_NWjsbKb1eZvKYl",
            "object": "subscription_item",
            "current_period_start": 1717918200,
            "current_period_end": 1720510200,
            "price": {
              "id": "price_1MtES03eZvKYlo2C",
              "object": "price",
              "currency": "brl",
              "product": "prod_NWjs8kKbJWmuuc",
              "recurring": { "interval": "month", "interval_count": 1 }
            }
          }
        ]
      }
    }
  }
}
```

## Local development

The simulator is a small command-line tool, `bin/samba`. It delivers signed
events to your endpoint exactly as the live gateway would: real HTTP, real
signatures, real timeouts and retries.

### Running the simulator

`bin/samba serve` is wired into `Procfile.dev`, so it starts alongside the app
when you run `bin/dev`. The three commands:

```
bin/samba serve                  # run the delivery daemon
bin/samba scenarios              # list available scenarios
bin/samba deliver <scenario>     # deliver a scenario to your endpoint
```

For example, with `bin/dev` running:

```
bin/samba deliver approved_purchase
```

delivers the events of a successful subscription signup to your endpoint.
Run `bin/samba scenarios` to see the available scenarios.

### Configuration

The simulator reads these environment variables, all optional:

| Variable | Default | Purpose |
|---|---|---|
| `SAMBA_PORT` | `8484` | Port the daemon listens on for `deliver`/`scenarios`. |
| `SAMBA_TARGET_URL` | `http://localhost:3000/webhooks/samba_pay` | Where events are delivered. |
| `SAMBA_WEBHOOK_SECRET` | `whsec_sambapay_dev` | Secret used to sign deliveries. |
| `SAMBA_TIMEOUT_S` | `5` | Seconds to wait for your endpoint to respond. |
| `SAMBA_MAX_ATTEMPTS` | `3` | Delivery attempts per event before giving up. |
| `SAMBA_RETRY_DELAY_S` | `5` | Seconds between retries. |
| `SAMBA_LOG_FILE` | `log/samba.jsonl` | File the daemon appends its delivery log to. |

### Logs

The daemon prints one JSON object per line, to both stdout (visible in the
`bin/dev` terminal) and `log/samba.jsonl`. Each line records a delivery fact,
so you can follow exactly what was sent, what your endpoint answered, and when a
retry happened:

```
{"event":"delivery_attempted","scenario":"approved_purchase","scenario_id":"run_2712eb5d","event_type":"charge.succeeded","evt_id":"evt_pM9eJ1","attempt":1,"max_attempts":3,"target":"http://localhost:3000/webhooks/samba_pay"}
{"event":"response_received","scenario":"approved_purchase","scenario_id":"run_2712eb5d","evt_id":"evt_pM9eJ1","status":200,"duration_ms":42,"attempt":1,"max_attempts":3}
```

Each scenario run gets a `scenario_id` that tags all of its lines, so you can
follow one run even when several interleave. Per-attempt lines carry `attempt`
and `max_attempts`. Tail it live with `tail -f log/samba.jsonl`.
