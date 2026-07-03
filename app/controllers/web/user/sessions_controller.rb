# frozen_string_literal: true

class Web::User::SessionsController < Web::BaseController
  before_action :require_guest_access!, only: %i[new create]
  before_action :authenticate_user!, only: %i[destroy]

  def new
    @user = User.new
  end

  def create
    user = User.authenticate_by(session_params)

    if user
      sign_in(user)
      redirect_to home_path, notice: "You are signed in."
    else
      @user = User.new(email: session_params[:email])
      flash.now[:alert] = "Wrong email or password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    sign_out
    redirect_to new_user_session_path, notice: "You are signed out."
  end

  private

  def session_params
    params.require(:user).permit(:email, :password)
  end
end
