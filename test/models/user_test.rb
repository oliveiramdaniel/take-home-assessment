# frozen_string_literal: true

require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "fixture user is valid" do
    assert users(:alice).valid?
  end

  test "exposes the accounts it is a member of through memberships" do
    assert_includes users(:alice).memberships, account_memberships(:alice_owns_acme)
    assert_includes users(:alice).accounts, accounts(:acme)
  end

  test "generates a base36 uuid v7 primary key at .new, before saving" do
    user = User.new(email: "new@example.com", username: "newbie", password: "password")

    assert_match(/\A[0-9a-z]{25}\z/, user.id)
  end

  test "primary keys sort chronologically, since the uuid is v7" do
    first = User.create!(email: "first@example.com", username: "first", password: "password")
    second = User.create!(email: "second@example.com", username: "second", password: "password")

    assert first.id < second.id
  end

  test "preserves an explicitly provided id" do
    id = ActiveRecord::Type::Uuid.generate
    user = User.create!(id: id, email: "explicit@example.com", username: "explicit", password: "password")

    assert_equal id, user.id
  end

  test "normalizes email by stripping and downcasing" do
    user = User.create!(email: "  Mixed@Example.COM ", username: "mixed", password: "password")

    assert_equal "mixed@example.com", user.email
  end

  test "normalizes username by stripping and downcasing" do
    user = User.create!(email: "case@example.com", username: "  CamelCase ", password: "password")

    assert_equal "camelcase", user.username
  end

  test "requires an email" do
    user = User.new(username: "noemail", password: "password")

    assert_not user.valid?
    assert_includes user.errors[:email], "can't be blank"
  end

  test "rejects a malformed email" do
    user = User.new(email: "not-an-email", username: "bademail", password: "password")

    assert_not user.valid?
    assert_includes user.errors[:email], "is invalid"
  end

  test "enforces email uniqueness case-insensitively" do
    duplicate = User.new(email: "ALICE@example.com", username: "alice2", password: "password")

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:email], "has already been taken"
  end

  test "requires a username" do
    user = User.new(email: "nouser@example.com", password: "password")

    assert_not user.valid?
    assert_includes user.errors[:username], "can't be blank"
  end

  test "rejects a username shorter than three characters" do
    user = User.new(email: "short@example.com", username: "ab", password: "password")

    assert_not user.valid?
  end

  test "rejects a username with invalid characters" do
    user = User.new(email: "weird@example.com", username: "has spaces", password: "password")

    assert_not user.valid?
    assert_includes user.errors[:username], "only allows letters, numbers, and underscores"
  end

  test "enforces username uniqueness case-insensitively" do
    duplicate = User.new(email: "alias@example.com", username: "ALICE", password: "password")

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:username], "has already been taken"
  end

  test "rejects a password shorter than eight characters" do
    user = User.new(email: "weak@example.com", username: "weak", password: "short")

    assert_not user.valid?
    assert_includes user.errors[:password], "is too short (minimum is 8 characters)"
  end

  test "rejects a mismatched password confirmation" do
    user = User.new(
      email: "mismatch@example.com",
      username: "mismatch",
      password: "password",
      password_confirmation: "different"
    )

    assert_not user.valid?
    assert_includes user.errors[:password_confirmation], "doesn't match Password"
  end

  test "authenticates with the correct password" do
    assert users(:alice).authenticate("password")
    assert_not users(:alice).authenticate("wrong")
  end

  test "does not require a password when updating other attributes" do
    user = users(:alice)

    assert user.update(username: "alice_renamed")
  end

  test "derives initials from the username" do
    assert_equal "AL", users(:alice).initials
  end

  test "generates and consumes a reset_password token" do
    user = users(:alice)
    token = user.generate_token_for(:reset_password)

    assert_equal user, User.find_by_token_for(:reset_password, token)
  end

  test "request_email_change stages the new address without touching the live email" do
    user = users(:alice)

    assert user.request_email_change("new@example.com")
    assert_equal "new@example.com", user.pending_email
    assert_equal "alice@example.com", user.reload.email
    assert_predicate user, :email_change_pending?
  end

  test "request_email_change normalizes the pending address" do
    user = users(:alice)

    user.request_email_change("  New@Example.COM ")

    assert_equal "new@example.com", user.pending_email
  end

  test "request_email_change rejects an address already taken by another user" do
    user = users(:alice)

    assert_not user.request_email_change(users(:bob).email)
    assert_includes user.errors[:pending_email], "has already been taken"
    assert_nil user.reload.pending_email
  end

  test "request_email_change rejects the user's own current address" do
    user = users(:alice)

    assert_not user.request_email_change("alice@example.com")
    assert_includes user.errors[:pending_email], "is already your email address"
  end

  test "request_email_change rejects a malformed address" do
    user = users(:alice)

    assert_not user.request_email_change("not-an-email")
    assert_includes user.errors[:pending_email], "is invalid"
  end

  test "confirm_email_change! promotes the pending address and clears it" do
    user = users(:alice)
    user.request_email_change("confirmed@example.com")

    assert user.confirm_email_change!

    user.reload
    assert_equal "confirmed@example.com", user.email
    assert_nil user.pending_email
    assert_not_predicate user, :email_change_pending?
  end

  test "confirm_email_change! returns false when there is no pending change" do
    assert_not users(:alice).confirm_email_change!
  end

  test "confirm_email_change! fails if the address was taken between request and confirmation" do
    user = users(:alice)
    user.request_email_change("race@example.com")
    User.create!(email: "race@example.com", username: "racer", password: "password")

    assert_not user.confirm_email_change!
    assert_equal "alice@example.com", user.reload.email
  end

  test "consumes an email_change token while the pending address holds" do
    user = users(:alice)
    user.request_email_change("changed@example.com")
    token = user.generate_token_for(:email_change)

    assert_equal user, User.find_by_token_for(:email_change, token)
  end

  test "an email_change token is invalidated when the pending address changes" do
    user = users(:alice)
    user.request_email_change("first@example.com")
    token = user.generate_token_for(:email_change)

    user.request_email_change("second@example.com")

    assert_nil User.find_by_token_for(:email_change, token)
  end
end
