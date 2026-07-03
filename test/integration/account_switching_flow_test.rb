# frozen_string_literal: true

require "test_helper"

class AccountSwitchingFlowTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:alice) }

  test "switching to an account the user belongs to changes the current account" do
    post account_switches_url, params: { account_id: accounts(:acme).id }

    assert_redirected_to account_management_url

    get account_management_url
    assert_select "h1", accounts(:acme).name
  end

  test "switching to an account the user does not belong to is rejected" do
    other = Account.create!(name: "Strangers")

    post account_switches_url, params: { account_id: other.id }

    assert_redirected_to account_management_url
    follow_redirect!
    assert_select "h1", { text: other.name, count: 0 }
  end

  test "guests cannot switch accounts" do
    delete user_session_url

    post account_switches_url, params: { account_id: accounts(:acme).id }

    assert_redirected_to new_user_session_url
  end
end
