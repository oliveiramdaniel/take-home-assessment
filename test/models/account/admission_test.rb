# frozen_string_literal: true

require "test_helper"

class Account::AdmissionTest < ActiveSupport::TestCase
  test "adds the user to the account with the requested role" do
    account = Account.create!(name: "Team")
    user = users(:alice)

    membership = Account::Admission.new(account: account).call(user: user, role: :admin)

    assert membership.admin?
    assert account.member?(user)
  end

  test "defaults the role to member" do
    account = Account.create!(name: "Team")

    membership = Account::Admission.new(account: account).call(user: users(:alice))

    assert membership.member?
  end

  test "accepts the invitation that brought the user in" do
    invitation = account_invitations(:pending_carol)
    carol = User.create!(email: "carol@example.com", username: "carol", password: "password")

    Account::Admission.new(account: invitation.account).call(user: carol, invitation: invitation)

    assert invitation.reload.accepted?
  end
end
