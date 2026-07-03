# frozen_string_literal: true

class Web::Account::InvitationsController < Web::BaseController
  layout "settings"

  before_action :authenticate_user!
  before_action :require_member!, only: %i[index]
  before_action :require_owner_or_admin!, only: %i[new create destroy]

  def index
    @invitations = Current.account.invitations.pending.order(created_at: :desc)
  end

  def new
    @invitation = Current.account.invitations.new
  end

  def create
    @invitation = Current.account.invite(email: invitation_params[:email], invited_by: Current.user)

    if @invitation.save
      redirect_to account_invitations_path, notice: "Invitation sent to #{@invitation.email}."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    invitation = Current.account.invitations.find(params[:id])
    invitation.destroy!

    redirect_to account_invitations_path, notice: "Invitation revoked.", status: :see_other
  end

  private

  def invitation_params = params.require(:invitation).permit(:email)
end
