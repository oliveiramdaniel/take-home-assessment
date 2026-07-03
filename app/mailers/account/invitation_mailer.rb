# frozen_string_literal: true

class Account::InvitationMailer < ApplicationMailer
  def invite(invitation)
    @invitation = invitation
    @account = invitation.account
    @url = account_invitations_acceptance_url(token: invitation.token)

    mail to: invitation.email, subject: "You've been invited to #{@account.name}"
  end
end
