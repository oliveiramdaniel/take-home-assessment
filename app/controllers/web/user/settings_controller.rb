# frozen_string_literal: true

class Web::User::SettingsController < Web::BaseController
  layout "settings"

  before_action :authenticate_user!

  def show
  end
end
