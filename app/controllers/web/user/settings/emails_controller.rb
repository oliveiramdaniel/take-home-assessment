# frozen_string_literal: true

class Web::User::Settings::EmailsController < Web::BaseController
  layout "settings"

  before_action :authenticate_user!

  def edit
    @user = Current.user
  end

  def update
    @user = Current.user

    if @user.request_email_change(email_params[:pending_email])
      @user.deliver_email_change_confirmation_later
      redirect_to user_settings_path, notice: "Check #{@user.pending_email} to confirm your new email address."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def email_params
    params.require(:user).permit(:pending_email)
  end
end
