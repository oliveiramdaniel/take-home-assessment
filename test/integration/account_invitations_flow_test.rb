# frozen_string_literal: true

require "test_helper"

class AccountInvitationsFlowTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  setup do
    sign_in_as users(:alice)
    post account_switches_url, params: { account_id: accounts(:acme).id }
  end

  test "an owner sees pending invitations" do
    get account_invitations_url

    assert_response :success
    assert_select "p", text: account_invitations(:pending_carol).email
  end

  test "the new invitation form renders" do
    get new_account_invitation_url

    assert_response :success
    assert_select "form[action=?]", account_invitations_path
  end

  test "an owner can invite a new email and the invitee is emailed" do
    assert_enqueued_emails 1 do
      assert_difference -> { accounts(:acme).invitations.count }, 1 do
        post account_invitations_url, params: { invitation: { email: "newbie@example.com" } }
      end
    end

    assert_redirected_to account_invitations_url
    assert accounts(:acme).invitations.exists?(email: "newbie@example.com")
  end

  test "inviting an already-invited email re-renders the form" do
    assert_no_difference -> { accounts(:acme).invitations.count } do
      post account_invitations_url, params: { invitation: { email: "carol@example.com" } }
    end

    assert_response :unprocessable_entity
  end

  test "an owner can revoke a pending invitation" do
    assert_difference -> { accounts(:acme).invitations.count }, -1 do
      delete account_invitation_url(account_invitations(:pending_carol))
    end

    assert_redirected_to account_invitations_url
  end

  test "a plain member cannot manage invitations" do
    delete user_session_url
    sign_in_as users(:bob)
    post account_switches_url, params: { account_id: accounts(:acme).id }

    get new_account_invitation_url

    assert_redirected_to user_settings_url
  end
end
