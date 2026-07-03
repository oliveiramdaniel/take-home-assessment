# frozen_string_literal: true

class Web::Account::ManagementsController < Web::BaseController
  layout "settings"

  before_action :authenticate_user!
  before_action :require_owner_or_admin!
  before_action :set_account

  def show
  end

  def update
    if @account.update(account_params)
      redirect_to account_management_path, notice: "Account updated."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def set_account = @account = Current.account

  def account_params = params.require(:account).permit(:name)
end
