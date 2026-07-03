# frozen_string_literal: true

require "test_helper"

class Account::MembershipTest < ActiveSupport::TestCase
  test "fixture membership is valid" do
    assert account_memberships(:alice_owns_acme).valid?
  end

  test "assigns a base36 uuid v7 primary key" do
    membership = Account.create!(name: "Fresh").add_member(users(:alice), role: :owner)

    assert_match(/\A[0-9a-z]{25}\z/, membership.id)
  end

  test "requires a role" do
    membership = Account::Membership.new(user: users(:alice), account: accounts(:acme), role: nil)

    assert_not membership.valid?
  end

  test "rejects an unknown role" do
    assert_raises ArgumentError do
      Account::Membership.new(role: "wizard")
    end
  end

  test "a user can belong to an account only once" do
    duplicate = Account::Membership.new(user: users(:alice), account: accounts(:acme), role: :admin)

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:user_id], "has already been taken"
  end

  test "grant creates a membership once and is idempotent afterward" do
    account = Account.create!(name: "Grant")

    first = account.memberships.grant(users(:alice), role: :member)
    second = account.memberships.grant(users(:alice), role: :admin)

    assert_equal first, second
    assert first.member?, "grant must not change the role of an existing membership"
  end

  test "granted_to? reflects membership" do
    assert Account::Membership.granted_to?(users(:alice))
    stranger = User.create!(email: "nobody@example.com", username: "nobody", password: "password")
    assert_not Account::Membership.granted_to?(stranger)
  end

  test "owner_or_admin? only counts owners and admins" do
    assert Account::Membership.owner_or_admin?(users(:alice))
    assert_not Account::Membership.owner_or_admin?(users(:bob))
  end

  test "owner membership is not removable" do
    assert_not account_memberships(:alice_owns_acme).removable_by?(users(:bob))
  end

  test "a member cannot remove their own membership" do
    membership = account_memberships(:bob_member_acme)

    assert_not membership.removable_by?(users(:bob))
  end

  test "a non-owner membership is removable by another member" do
    membership = account_memberships(:bob_member_acme)

    assert membership.removable_by?(users(:alice))
  end
end
