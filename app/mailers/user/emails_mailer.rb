# frozen_string_literal: true

class User::EmailsMailer < ApplicationMailer
  def confirm(user)
    @user = user
    @token = user.generate_token_for(:email_change)

    mail to: user.pending_email, subject: "Confirm your new email address"
  end
end
