# frozen_string_literal: true

require "test_helper"

class Account::InvitationTest < ActiveSupport::TestCase
  test "fixture invitation is valid" do
    assert account_invitations(:pending_carol).valid?
  end

  test "assigns a base36 uuid v7 primary key and a token on create" do
    invitation = Account::Invitation.create!(account: accounts(:acme), invited_by: users(:alice), email: "new@example.com")

    assert_match(/\A[0-9a-z]{25}\z/, invitation.id)
    assert invitation.token.present?
  end

  test "requires a well-formed email" do
    invitation = Account::Invitation.new(account: accounts(:acme), invited_by: users(:alice), email: "nope")

    assert_not invitation.valid?
  end

  test "normalizes email by stripping and downcasing" do
    invitation = Account::Invitation.create!(account: accounts(:acme), invited_by: users(:alice), email: "  New@Example.COM ")

    assert_equal "new@example.com", invitation.email
  end

  test "the same email cannot be invited to one account twice" do
    duplicate = Account::Invitation.new(account: accounts(:acme), invited_by: users(:alice), email: "carol@example.com")

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:email], "has already been invited to this account"
  end

  test "pending and accepted scopes partition by accepted_at" do
    assert_includes Account::Invitation.pending, account_invitations(:pending_carol)
    assert_includes Account::Invitation.accepted, account_invitations(:accepted_dave)
    assert_not_includes Account::Invitation.pending, account_invitations(:accepted_dave)
  end

  test "accept stamps accepted_at once" do
    invitation = account_invitations(:pending_carol)

    assert invitation.accept
    assert invitation.accepted?
  end

  test "accept is a no-op on an already accepted invitation" do
    assert_not account_invitations(:accepted_dave).accept
  end

  test "acceptable_by? is true for the addressed user who is not yet a member" do
    invited = User.create!(email: "carol@example.com", username: "carol", password: "password")

    assert account_invitations(:pending_carol).acceptable_by?(invited)
  end

  test "acceptable_by? is false for a user whose email does not match the invite" do
    other = User.create!(email: "someone@example.com", username: "someone", password: "password")

    assert_not account_invitations(:pending_carol).acceptable_by?(other)
  end

  test "acceptable_by? is false when the addressed user already belongs to the account" do
    accounts(:acme).add_member(users(:bob), role: :member)
    bobs_invite = Account::Invitation.create!(account: accounts(:acme), invited_by: users(:alice), email: users(:bob).email)

    assert_not bobs_invite.acceptable_by?(users(:bob))
  end

  test "acceptable_by? is false once accepted" do
    assert_not account_invitations(:accepted_dave).acceptable_by?(nil)
  end

  test "addressed_to? matches only the invited email" do
    invited = User.create!(email: "carol@example.com", username: "carol", password: "password")

    assert account_invitations(:pending_carol).addressed_to?(invited)
    assert_not account_invitations(:pending_carol).addressed_to?(users(:alice))
  end
end
