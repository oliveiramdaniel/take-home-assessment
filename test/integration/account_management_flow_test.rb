# frozen_string_literal: true

require "test_helper"

class AccountManagementFlowTest < ActionDispatch::IntegrationTest
  test "an owner sees the management page for the current account" do
    sign_in_as users(:alice)
    post account_switches_url, params: { account_id: accounts(:acme).id }

    get account_management_url

    assert_response :success
    assert_select "h1", accounts(:acme).name
  end

  test "an owner can rename the current account" do
    sign_in_as users(:alice)
    post account_switches_url, params: { account_id: accounts(:acme).id }

    patch account_management_url, params: { account: { name: "Acme Renamed" } }

    assert_redirected_to account_management_url
    assert_equal "Acme Renamed", accounts(:acme).reload.name
  end

  test "renaming with a blank name re-renders the form" do
    sign_in_as users(:alice)
    post account_switches_url, params: { account_id: accounts(:acme).id }

    patch account_management_url, params: { account: { name: "" } }

    assert_response :unprocessable_entity
    assert_not_equal "", accounts(:acme).reload.name
  end

  test "a plain member cannot rename the account" do
    sign_in_as users(:bob)
    post account_switches_url, params: { account_id: accounts(:acme).id }

    patch account_management_url, params: { account: { name: "Bob Was Here" } }

    assert_redirected_to user_settings_url
    assert_not_equal "Bob Was Here", accounts(:acme).reload.name
  end
end
