# frozen_string_literal: true

class Web::Account::MembershipsController < Web::BaseController
  layout "settings"

  before_action :authenticate_user!
  before_action :require_member!
  before_action :require_owner_or_admin!, only: %i[destroy]

  def index
    @memberships = Current.account.memberships.includes(:user).order(:role, :created_at)
  end

  def destroy
    membership = Current.account.memberships.find(params[:id])

    unless membership.removable_by?(Current.user)
      message = membership.owner? ? "Cannot remove the account owner." : "Cannot remove yourself."

      return redirect_to account_memberships_path, alert: message, status: :see_other
    end

    membership.destroy!

    redirect_to account_memberships_path, notice: "Member removed.", status: :see_other
  end
end
