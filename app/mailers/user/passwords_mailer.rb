# frozen_string_literal: true

class User::PasswordsMailer < ApplicationMailer
  def reset(user)
    @user = user
    @token = user.generate_token_for(:reset_password)

    mail to: user.email, subject: "Reset your password"
  end
end
