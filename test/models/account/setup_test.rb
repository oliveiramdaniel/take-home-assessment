# frozen_string_literal: true

require "test_helper"

class Account::SetupTest < ActiveSupport::TestCase
  test "creates a personal account owned by the user" do
    user = User.create!(email: "fresh@example.com", username: "fresh", password: "password")

    account = Account::Setup.call(user: user)

    assert account.personal?
    assert_equal user, account.owner
    assert account.member?(user)
  end

  test "names the account after the user's username" do
    user = User.create!(email: "jane.doe@example.com", username: "janedoe", password: "password")

    account = Account::Setup.call(user: user)

    assert_equal "janedoe's account", account.name
  end
end
