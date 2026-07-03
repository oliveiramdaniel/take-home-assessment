# frozen_string_literal: true

require "test_helper"

class Account::Invitation::EnrollmentTest < ActiveSupport::TestCase
  setup do
    @invitation = account_invitations(:pending_erin)
    @account    = @invitation.account
  end

  def enroll(attrs = {})
    Account::Invitation::Enrollment.call(**{
      invitation: @invitation,
      username: "erin",
      password: "password",
      password_confirmation: "password"
    }.merge(attrs))
  end

  test "registers the user, admits them, and accepts the invitation" do
    user = nil

    assert_difference -> { User.count } => 1, -> { @account.memberships.count } => 1 do
      user = enroll
    end

    assert user.persisted?
    assert @account.member?(user)
    assert @invitation.reload.accepted?
  end

  test "the user's email comes from the invitation, not the form" do
    assert_equal @invitation.email, enroll.email
  end

  test "a new member joins with the member role" do
    membership = @account.memberships.find_by(user: enroll)

    assert_equal "member", membership.role
  end

  test "an invalid username creates nothing and leaves the invitation pending" do
    user = nil

    assert_no_difference [ -> { User.count }, -> { @account.memberships.count } ] do
      user = enroll(username: "no")
    end

    assert_not user.persisted?
    assert user.errors[:username].present?
    assert_not @invitation.reload.accepted?
  end

  test "a password confirmation mismatch returns an invalid user" do
    user = enroll(password_confirmation: "different")

    assert_not user.persisted?
    assert user.errors[:password_confirmation].present?
  end

  test "an email that already has a user is rejected without a second membership" do
    User.create!(email: @invitation.email, username: "taken", password: "password")

    assert_no_difference -> { @account.memberships.count } do
      user = enroll
      assert_not user.persisted?
      assert user.errors[:email].present?
    end
  end
end
