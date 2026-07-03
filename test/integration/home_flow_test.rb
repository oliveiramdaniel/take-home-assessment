# frozen_string_literal: true

require "test_helper"

class HomeFlowTest < ActionDispatch::IntegrationTest
  test "a signed-in user sees the home page" do
    sign_in_as users(:alice)

    get home_url

    assert_response :success
    assert_select "h1", text: /Welcome, #{users(:alice).username}/
  end

  test "guests are redirected to sign in" do
    get home_url

    assert_redirected_to new_user_session_url
  end
end
