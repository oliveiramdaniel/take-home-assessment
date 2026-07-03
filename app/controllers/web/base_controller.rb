# frozen_string_literal: true

class Web::BaseController < ApplicationController
  prepend_view_path Rails.root.join("app/views/web")

  before_action :resume_session
  before_action :resume_account

  private

  def resume_session
    Current.user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def resume_account
    Current.account = Current::Resolver.account_for(user: Current.user, account_id: session[:account_id])
  end

  def current_account = Current.account

  def switch_account(account)
    session[:account_id] = account.id
    Current.account = account
  end

  def authenticate_user!
    return if Current.user

    redirect_to new_user_session_path, alert: "You need to sign in or sign up before continuing."
  end

  def require_guest_access!
    return unless Current.user

    redirect_to user_settings_path, notice: "You are already signed in."
  end

  def require_member!
    return if Current.account&.member?(Current.user)

    redirect_to user_settings_path, alert: "You don't have access to this account."
  end

  def require_owner_or_admin!
    return if Current.account&.owner_or_admin?(Current.user)

    redirect_to user_settings_path, alert: "Only owners and admins can manage this account."
  end
end
