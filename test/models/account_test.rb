# frozen_string_literal: true

require "test_helper"

class AccountTest < ActiveSupport::TestCase
  test "fixture account is valid" do
    assert accounts(:acme).valid?
  end

  test "assigns a base36 uuid v7 primary key" do
    account = Account.create!(name: "Fresh")

    assert_match(/\A[0-9a-z]{25}\z/, account.id)
  end

  test "requires a name" do
    account = Account.new(name: nil)

    assert_not account.valid?
    assert_includes account.errors[:name], "can't be blank"
  end

  test "defaults personal to false" do
    assert_not Account.create!(name: "Team").personal?
  end

  test "normalizes name by stripping whitespace" do
    assert_equal "Spaced", Account.create!(name: "  Spaced  ").name
  end

  test "member? is true for a granted user" do
    assert accounts(:acme).member?(users(:alice))
  end

  test "member? is false for a stranger" do
    stranger = User.create!(email: "stranger@example.com", username: "stranger", password: "password")

    assert_not accounts(:acme).member?(stranger)
  end

  test "add_member grants a membership with the given role" do
    account = Account.create!(name: "New")
    membership = account.add_member(users(:alice), role: :admin)

    assert membership.admin?
    assert account.member?(users(:alice))
  end

  test "add_member is idempotent for the same user" do
    account = accounts(:acme)

    assert_no_difference -> { account.memberships.count } do
      account.add_member(users(:alice), role: :member)
    end
  end

  test "owner returns the user behind the owner membership" do
    assert_equal users(:alice), accounts(:acme).owner
  end

  test "owner_or_admin? is true for an owner and false for a member" do
    assert accounts(:acme).owner_or_admin?(users(:alice))
    assert_not accounts(:acme).owner_or_admin?(users(:bob))
  end

  test "destroying an account destroys its memberships and invitations" do
    account = accounts(:acme)

    account.destroy

    assert_empty Account::Membership.where(account_id: account.id)
    assert_empty Account::Invitation.where(account_id: account.id)
  end
end
