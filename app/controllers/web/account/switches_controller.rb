# frozen_string_literal: true

class Web::Account::SwitchesController < Web::BaseController
  before_action :authenticate_user!

  def create
    account = Current.user.accounts.find_by(id: params[:account_id])

    if account
      switch_account(account)
      redirect_to account_management_path, notice: "Switched to #{account.name}."
    else
      redirect_to account_management_path, alert: "You don't have access to that account."
    end
  end
end
