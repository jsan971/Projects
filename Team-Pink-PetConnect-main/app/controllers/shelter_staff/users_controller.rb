# frozen_string_literal: true

# Author: Jacob Sanchez
# ShelterStaff::UsersController lets shelter staff create adopter accounts for their shelter,
# update passwords for their shelter's adopters, and remove adopters from their shelter.
module ShelterStaff
  class UsersController < ApplicationController
    before_action :require_shelter_staff
    before_action :set_shelter_adopter, only: %i[edit_password update_password destroy]

    def new
      @shelter = current_user.shelter
      @user = User.new(role: 'adopter', shelter: @shelter)
    end

    def create
      @shelter = current_user.shelter
      @user = User.new(shelter_adopter_params)
      @user.role = 'adopter'
      @user.shelter_id = current_user.shelter_id

      if @user.save
        @user.shelters << current_user.shelter
        redirect_to dashboard_path, notice: 'Shelter adopter created successfully.'
      else
        render :new, status: :unprocessable_content
      end
    end

    # Show form to update password for an adopter associated with this shelter
    def edit_password; end

    # Update password for an adopter associated with this shelter
    def update_password
      update_target_user_password(@user, dashboard_path)
    end

    # Remove an associated adopter from this shelter
    def destroy
      @user.shelters.delete(current_user.shelter)
      redirect_to dashboard_path, notice: 'Adopter removed from shelter successfully.'
    end

    private

    def set_shelter_adopter
      @user = User.find(params.expect(:id))
      return if @user.adopter? && @user.shelters.include?(current_user.shelter)

      redirect_to dashboard_path, alert: 'Access denied. Adopter is not part of your shelter.'
    end

    def shelter_adopter_params
      params.expect(user: %i[name email password password_confirmation])
    end
  end
end
