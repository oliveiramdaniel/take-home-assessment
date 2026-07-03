# frozen_string_literal: true

class Web::HomesController < Web::BaseController
  before_action :authenticate_user!

  def show
  end
end
