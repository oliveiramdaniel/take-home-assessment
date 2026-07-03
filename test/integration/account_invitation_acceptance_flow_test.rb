# frozen_string_literal: true

require "test_helper"

class AccountInvitationAcceptanceFlowTest < ActionDispatch::IntegrationTest
  setup do
    @carol = User.create!(email: "carol@example.com", username: "carol", password: "password")
    @invitation = account_invitations(:pending_carol)
  end

  test "an invited user sees the acceptance page" do
    sign_in_as @carol

    get account_invitations_acceptance_url(token: @invitation.token)

    assert_response :success
    assert_select "h1", "You're invited"
  end

  test "accepting the invitation admits the user and stamps it accepted" do
    sign_in_as @carol

    assert_difference -> { accounts(:acme).memberships.count }, 1 do
      patch account_invitations_acceptance_url(token: @invitation.token)
    end

    assert @invitation.reload.accepted?
    assert accounts(:acme).member?(@carol)
    assert_redirected_to home_url
  end

  test "an already-accepted invitation cannot be accepted again" do
    sign_in_as @carol
    @invitation.accept

    assert_no_difference -> { accounts(:acme).memberships.count } do
      patch account_invitations_acceptance_url(token: @invitation.token)
    end

    assert_redirected_to user_settings_url
  end

  test "a user whose email does not match the invite cannot view it" do
    sign_in_as users(:bob)

    get account_invitations_acceptance_url(token: @invitation.token)

    assert_redirected_to user_settings_url
  end

  test "a user whose email does not match the invite cannot accept it" do
    sign_in_as users(:bob)

    assert_no_difference -> { accounts(:acme).memberships.count } do
      patch account_invitations_acceptance_url(token: @invitation.token)
    end

    assert_not @invitation.reload.accepted?
    assert_redirected_to user_settings_url
  end

  test "a guest whose email already has an account is sent to sign in" do
    get account_invitations_acceptance_url(token: @invitation.token)

    assert_redirected_to new_user_session_url
  end

  test "a guest without an account sees the registration form" do
    invitation = account_invitations(:pending_erin)

    get account_invitations_acceptance_url(token: invitation.token)

    assert_response :success
    assert_select "h1", "You're invited"
    assert_select "input[name='user[username]']"
    assert_select "input[name='user[password]']"
  end

  test "a guest without an account registers and joins" do
    invitation = account_invitations(:pending_erin)

    assert_difference -> { User.count } => 1, -> { accounts(:acme).memberships.count } => 1 do
      patch account_invitations_acceptance_url(token: invitation.token), params: {
        user: { username: "erin", password: "password", password_confirmation: "password" }
      }
    end

    erin = User.find_by(email: "erin@example.com")
    assert accounts(:acme).member?(erin)
    assert invitation.reload.accepted?
    assert_redirected_to home_url
  end

  test "a guest registration with invalid data re-renders the form" do
    invitation = account_invitations(:pending_erin)

    assert_no_difference [ -> { User.count }, -> { accounts(:acme).memberships.count } ] do
      patch account_invitations_acceptance_url(token: invitation.token), params: {
        user: { username: "no", password: "password", password_confirmation: "password" }
      }
    end

    assert_response :unprocessable_entity
    assert_not invitation.reload.accepted?
  end

  test "a guest cannot register when the email already has an account" do
    assert_no_difference -> { User.count } do
      patch account_invitations_acceptance_url(token: @invitation.token), params: {
        user: { username: "carol2", password: "password", password_confirmation: "password" }
      }
    end

    assert_redirected_to new_user_session_url
  end
end
