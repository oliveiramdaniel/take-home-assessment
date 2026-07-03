# frozen_string_literal: true

class Web::Account::Invitations::AcceptancesController < Web::BaseController
  before_action :set_invitation

  def show
    if @invitation.accepted?
      redirect_to user_settings_path, notice: "This invitation has already been accepted."
    elsif Current.user
      show_for_signed_in_user
    elsif existing_user?
      redirect_to_sign_in
    else
      @user = User.new(email: @invitation.email)
    end
  end

  def update
    Current.user ? accept_as_member : register_and_join
  end

  private

  def show_for_signed_in_user
    if !@invitation.addressed_to?(Current.user)
      redirect_to user_settings_path, alert: "This invitation was sent to a different email address."
    elsif @invitation.account.member?(Current.user)
      redirect_to user_settings_path, notice: "You are already a member of this account."
    end
  end

  def accept_as_member
    unless @invitation.acceptable_by?(Current.user)
      return redirect_to user_settings_path, alert: "This invitation can no longer be accepted."
    end

    Account::Admission.new(account: @invitation.account).call(user: Current.user, invitation: @invitation)
    join(@invitation.account)
  end

  def register_and_join
    if @invitation.accepted?
      return redirect_to user_settings_path, notice: "This invitation has already been accepted."
    elsif existing_user?
      return redirect_to_sign_in
    end

    @user = Account::Invitation::Enrollment.call(
      invitation: @invitation,
      username: enrollment_params[:username],
      password: enrollment_params[:password],
      password_confirmation: enrollment_params[:password_confirmation]
    )

    if @user.persisted?
      sign_in(@user)
      join(@invitation.account)
    else
      render :show, status: :unprocessable_entity
    end
  end

  def join(account)
    switch_account(account)
    redirect_to home_path, notice: "You've joined #{account.name}."
  end

  def existing_user? = User.exists?(email: @invitation.email)

  def redirect_to_sign_in
    redirect_to new_user_session_path, notice: "Sign in to accept your invitation to #{@invitation.account.name}."
  end

  def set_invitation = @invitation = Account::Invitation.find_by!(token: params[:token])

  def enrollment_params = params.require(:user).permit(:username, :password, :password_confirmation)
end
