# frozen_string_literal: true

require "test_helper"

class PasswordResetFlowTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  test "requesting a reset for a known email enqueues an email" do
    assert_enqueued_emails 1 do
      post user_password_url, params: { user: { email: users(:alice).email } }
    end

    assert_redirected_to new_user_session_url
  end

  test "requesting a reset for an unknown email leaks nothing and sends no email" do
    assert_no_enqueued_emails do
      post user_password_url, params: { user: { email: "nobody@example.com" } }
    end

    assert_redirected_to new_user_session_url
  end

  test "a valid token lets the user set a new password" do
    token = users(:alice).generate_token_for(:reset_password)

    get edit_user_password_url(token: token)
    assert_response :success

    patch user_password_url, params: {
      token: token,
      user: { password: "brand-new-pw", password_confirmation: "brand-new-pw" }
    }
    assert_redirected_to new_user_session_url

    assert users(:alice).reload.authenticate("brand-new-pw")
  end

  test "an invalid token is rejected" do
    get edit_user_password_url(token: "garbage")

    assert_redirected_to new_user_password_url
  end

  test "mismatched confirmation re-renders the reset form" do
    token = users(:alice).generate_token_for(:reset_password)

    patch user_password_url, params: {
      token: token,
      user: { password: "brand-new-pw", password_confirmation: "different" }
    }

    assert_response :unprocessable_entity
  end
end
