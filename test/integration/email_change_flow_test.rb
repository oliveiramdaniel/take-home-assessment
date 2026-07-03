# frozen_string_literal: true

require "test_helper"

class EmailChangeFlowTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  test "requesting a change stages the address and emails the new one" do
    sign_in_as users(:alice)

    assert_enqueued_emails 1 do
      patch user_settings_email_url, params: { user: { pending_email: "fresh@example.com" } }
    end

    assert_redirected_to user_settings_url
    assert_equal "fresh@example.com", users(:alice).reload.pending_email
    assert_equal "alice@example.com", users(:alice).reload.email
  end

  test "requesting a change to a taken address re-renders the form and sends nothing" do
    sign_in_as users(:alice)

    assert_no_enqueued_emails do
      patch user_settings_email_url, params: { user: { pending_email: users(:bob).email } }
    end

    assert_response :unprocessable_entity
    assert_nil users(:alice).reload.pending_email
  end

  test "the confirmation page renders for a valid token" do
    users(:alice).request_email_change("confirmed@example.com")
    token = users(:alice).generate_token_for(:email_change)

    get edit_user_email_change_url(token: token)

    assert_response :success
    assert_select "h1", "Confirm your new email"
  end

  test "a valid token confirms the change without an active session" do
    users(:alice).request_email_change("offsite@example.com")
    token = users(:alice).generate_token_for(:email_change)

    patch user_email_change_url, params: { token: token }

    assert_redirected_to new_user_session_url
    assert_equal "offsite@example.com", users(:alice).reload.email
    assert_nil users(:alice).reload.pending_email
  end

  test "confirming while signed in returns to settings" do
    sign_in_as users(:alice)
    users(:alice).request_email_change("confirmed@example.com")
    token = users(:alice).generate_token_for(:email_change)

    patch user_email_change_url, params: { token: token }

    assert_redirected_to user_settings_url
    assert_equal "confirmed@example.com", users(:alice).reload.email
  end

  test "an invalid token is rejected" do
    get edit_user_email_change_url(token: "garbage")

    assert_redirected_to root_url
  end

  test "confirmation fails gracefully if the address was taken after the request" do
    users(:alice).request_email_change("race@example.com")
    token = users(:alice).generate_token_for(:email_change)
    User.create!(email: "race@example.com", username: "racer", password: "password")

    patch user_email_change_url, params: { token: token }

    assert_equal "alice@example.com", users(:alice).reload.email
  end
end
