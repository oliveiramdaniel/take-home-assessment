# frozen_string_literal: true

class Web::User::Settings::ProfilesController < Web::BaseController
  layout "settings"

  before_action :authenticate_user!

  def edit
    @user = Current.user
  end

  def update
    @user = Current.user

    if @user.update(profile_params)
      redirect_to user_settings_path, notice: "Your profile has been updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def profile_params
    params.require(:user).permit(:username)
  end
end
