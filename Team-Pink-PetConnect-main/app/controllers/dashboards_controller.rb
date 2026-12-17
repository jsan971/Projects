# frozen_string_literal: true

class DashboardsController < ApplicationController
  before_action :require_login
  before_action :authenticate_shelter_employee!

  private

  def authenticate_shelter_employee!
    return if current_user&.shelter_staff? || current_user&.shelter_admin?

    redirect_to root_path, alert: 'You are not authorized to access this page'
  end

  public

  def show
    load_shelter_application_dashboard(current_user.shelter_id)
  end
end
