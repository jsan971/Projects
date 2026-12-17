# frozen_string_literal: true

# Author: Jacob Sanchez
# Admin dashboard controller showing a breakdown of all user types
# (Administrators, Shelter Admins, Shelter Staff, Adopters) and shelter management.
module Admin
  class DashboardController < BaseController
    def index
      # Group users by role so the admin can see everyone clearly on the dashboard
      @admins = User.where(role: 'admin').order(:name)
      @shelter_admins = User.where(role: 'shelter_admin').includes(:shelter).order(:name)
      @shelter_staff = User.where(role: 'shelter_staff').includes(:shelter).order(:name)
      @adopters = User.where(role: 'adopter').includes(:shelters, :shelter).order(:name)
      @shelters = Shelter.order(:name)
    end
  end
end
