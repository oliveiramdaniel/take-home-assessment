# frozen_string_literal: true

require "test_helper"

class SessionFlowTest < ActionDispatch::IntegrationTest
  test "the sign-in page renders" do
    get new_user_session_url

    assert_response :success
    assert_select "form[action=?]", user_session_path
  end

  test "signing in with valid credentials redirects home" do
    sign_in_as users(:alice)

    assert_redirected_to home_url
    follow_redirect!
    assert_response :success
  end

  test "signing in is case-insensitive on email" do
    post user_session_url, params: { user: { email: "ALICE@example.com", password: "password" } }

    assert_redirected_to home_url
  end

  test "signing in with the wrong password re-renders the form" do
    post user_session_url, params: { user: { email: users(:alice).email, password: "wrong" } }

    assert_response :unprocessable_entity
  end

  test "signing out clears the session" do
    sign_in_as users(:alice)

    delete user_session_url
    assert_redirected_to new_user_session_url

    get user_settings_url
    assert_redirected_to new_user_session_url
  end

  test "protected pages redirect guests to sign in" do
    get user_settings_url

    assert_redirected_to new_user_session_url
  end
end
