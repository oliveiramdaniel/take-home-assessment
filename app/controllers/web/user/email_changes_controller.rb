# frozen_string_literal: true

# Confirms a pending email change from the link mailed to the new address. The
# token identifies the user, so this works whether or not they have a session,
# mirroring the password reset flow.
class Web::User::EmailChangesController < Web::BaseController
  before_action :set_user_by_token

  def edit
  end

  def update
    if @user.confirm_email_change!
      redirect_to confirm_destination, notice: "Your email address has been updated."
    else
      redirect_to confirm_destination, alert: "We couldn't confirm that change. The address may already be in use."
    end
  end

  private

  def set_user_by_token
    @token = params[:token]
    @user = User.find_by_token_for(:email_change, @token)

    redirect_to root_path, alert: "That confirmation link is invalid or has expired." unless @user
  end

  def confirm_destination
    Current.user == @user ? user_settings_path : new_user_session_path
  end
end
