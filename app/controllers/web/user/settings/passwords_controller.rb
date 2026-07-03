# frozen_string_literal: true

class Web::User::Settings::PasswordsController < Web::BaseController
  layout "settings"

  before_action :authenticate_user!

  def edit
    @user = Current.user
  end

  def update
    @user = Current.user

    if @user.update(password_params)
      redirect_to user_settings_path, notice: "Your password has been changed."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def password_params
    params.require(:user).permit(:password_challenge, :password, :password_confirmation)
  end
end
