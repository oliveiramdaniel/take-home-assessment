# frozen_string_literal: true

require "test_helper"

class Account::InvitationMailerTest < ActionMailer::TestCase
  test "invite is addressed to the invitee and carries the acceptance link" do
    invitation = account_invitations(:pending_carol)

    mail = Account::InvitationMailer.invite(invitation)

    assert_equal [ invitation.email ], mail.to
    assert_match accounts(:acme).name, mail.subject
    assert_match invitation.token, mail.body.encoded
    assert_match "/account/invitations/acceptance", mail.body.encoded
  end
end
