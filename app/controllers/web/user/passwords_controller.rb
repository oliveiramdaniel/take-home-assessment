# frozen_string_literal: true

class Web::User::PasswordsController < Web::BaseController
  before_action :require_guest_access!, only: %i[new create]
  before_action :set_user_by_token, only: %i[edit update]

  def new
    @user = User.new
  end

  def create
    User.find_by(email: params.dig(:user, :email))&.deliver_password_reset_later

    redirect_to new_user_session_path, notice: "Check your email to reset your password."
  end

  def edit
    @token = params[:token]
  end

  def update
    if @user.update(password_params)
      redirect_to new_user_session_path, notice: "Your password has been reset. Please sign in."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_user_by_token
    @token = params[:token]
    @user = User.find_by_token_for(:reset_password, @token)

    redirect_to new_user_password_path, alert: "That reset link is invalid or has expired." unless @user
  end

  def password_params
    params.require(:user).permit(:password, :password_confirmation)
  end
end
