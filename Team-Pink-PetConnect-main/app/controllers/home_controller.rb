# frozen_string_literal: true

# Author: Jacob Sanchez
# HomeController handles the public home page and sends logged-in users to the right dashboard for their role.
class HomeController < ApplicationController
  allow_unauthenticated_access only: :index
  before_action :require_login, only: [:dashboard]

  def index; end

  # Send users to the right dashboard based on their role:
  # - Site admins go to the admin management dashboard.
  # - Shelter admins see their shelter info, staff list, associated adopters, and user controls.
  # - Shelter staff see their assigned shelter details.
  # - Adopters see their normal account dashboard.
  def dashboard
    if current_user.admin?
      redirect_to admin_dashboard_path
    elsif current_user.shelter_admin?
      @shelter = current_user.shelter
      @shelter_staff = User.where(role: 'shelter_staff', shelter_id: current_user.shelter_id).order(:name)
      @shelter_adopters = @shelter.adopters.order(:name)
      render :shelter_admin_dashboard
    elsif current_user.shelter_staff?
      @shelter = current_user.shelter
      @shelter_adopters = @shelter.adopters.order(:name)
      load_shelter_application_dashboard(@shelter.id)
      render :shelter_staff_dashboard
    else
      render :dashboard
    end
  end
end
