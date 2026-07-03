# frozen_string_literal: true

require "test_helper"

class NavbarDropdownTest < ActionDispatch::IntegrationTest
  test "a signed-in user gets an avatar trigger and a menu with profile, settings, and sign out" do
    sign_in_as users(:alice)

    get home_url

    assert_response :success
    assert_select "button[data-action~=?][aria-haspopup=true]", "dropdown#toggle"
    assert_select "[data-dropdown-target=menu]" do
      assert_select "a[href=?]", edit_user_settings_profile_path
      assert_select "a[href=?]", user_settings_path
      # button_to renders a DELETE form for sign out
      assert_select "form[action=?]", user_session_path
    end
  end

  test "owners and admins see an account link in the menu" do
    sign_in_as users(:alice) # owns her personal account by default

    get home_url

    assert_select "[data-dropdown-target=menu] a[href=?]", account_management_path
  end

  test "a plain member does not see the account link" do
    sign_in_as users(:bob) # member of acme, owns nothing
    post account_switches_url, params: { account_id: accounts(:acme).id }

    get home_url

    assert_select "[data-dropdown-target=menu]"
    assert_select "[data-dropdown-target=menu] a[href=?]", account_management_path, false
  end

  test "guests see a sign-in link and no account menu" do
    get new_user_session_url

    assert_response :success
    assert_select "[data-dropdown-target=menu]", false
    assert_select "a[href=?]", new_user_session_path
  end
end
