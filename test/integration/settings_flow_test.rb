# frozen_string_literal: true

require "test_helper"

class SettingsFlowTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:alice) }

  test "the settings page renders for a signed-in user" do
    get user_settings_url

    assert_response :success
    assert_select "h1", users(:alice).username
    assert_select "h2", "Personal details"
  end

  test "updating the profile changes the username" do
    patch user_settings_profile_url, params: { user: { username: "alice_renamed" } }

    assert_redirected_to user_settings_url
    assert_equal "alice_renamed", users(:alice).reload.username
  end

  test "the profile form cannot change the email address" do
    patch user_settings_profile_url, params: { user: { username: "alice", email: users(:bob).email } }

    assert_equal "alice@example.com", users(:alice).reload.email
  end

  test "the password edit page renders for a signed-in user" do
    get edit_user_settings_password_url

    assert_response :success
    assert_select "h1", "Change password"
  end

  test "changing the password with the correct current password succeeds" do
    patch user_settings_password_url, params: {
      user: { password_challenge: "password", password: "totally-new-pw", password_confirmation: "totally-new-pw" }
    }

    assert_redirected_to user_settings_url
    assert users(:alice).reload.authenticate("totally-new-pw")
  end

  test "changing the password with the wrong current password fails" do
    patch user_settings_password_url, params: {
      user: { password_challenge: "wrong", password: "totally-new-pw", password_confirmation: "totally-new-pw" }
    }

    assert_response :unprocessable_entity
    assert_not users(:alice).reload.authenticate("totally-new-pw")
  end
end
