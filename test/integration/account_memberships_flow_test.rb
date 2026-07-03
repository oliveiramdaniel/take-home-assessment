# frozen_string_literal: true

require "test_helper"

class AccountMembershipsFlowTest < ActionDispatch::IntegrationTest
  test "a member can list the account members" do
    sign_in_as users(:bob)
    post account_switches_url, params: { account_id: accounts(:acme).id }

    get account_memberships_url

    assert_response :success
    assert_select "p", text: users(:alice).username
    assert_select "p", text: users(:bob).username
  end

  test "an owner can remove a removable member" do
    sign_in_as users(:alice)
    post account_switches_url, params: { account_id: accounts(:acme).id }

    assert_difference -> { accounts(:acme).memberships.count }, -1 do
      delete account_membership_url(account_memberships(:bob_member_acme))
    end

    assert_redirected_to account_memberships_url
  end

  test "the owner membership cannot be removed" do
    sign_in_as users(:alice)
    post account_switches_url, params: { account_id: accounts(:acme).id }

    assert_no_difference -> { accounts(:acme).memberships.count } do
      delete account_membership_url(account_memberships(:alice_owns_acme))
    end

    assert_redirected_to account_memberships_url
  end

  test "a plain member cannot remove members" do
    sign_in_as users(:bob)
    post account_switches_url, params: { account_id: accounts(:acme).id }

    assert_no_difference -> { accounts(:acme).memberships.count } do
      delete account_membership_url(account_memberships(:bob_member_acme))
    end

    assert_redirected_to user_settings_url
  end
end
