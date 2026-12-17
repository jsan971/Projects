# frozen_string_literal: true

# Author: Jacob Sanchez
# ShelterAdmin::UsersController lets shelter admins create shelter staff or adopter accounts
# for their shelter, update their passwords, and remove or delete them.
module ShelterAdmin
  class UsersController < ApplicationController
    before_action :require_shelter_admin
    before_action :set_managed_user, only: %i[edit_password update_password destroy]

    def new
      @shelter = current_user.shelter
      initial_role = params[:role] == 'adopter' ? 'adopter' : 'shelter_staff'
      @user = User.new(role: initial_role, shelter: @shelter)
    end

    def create
      @shelter = current_user.shelter
      @user = User.new(shelter_user_params)
      @user.role = permitted_shelter_role
      @user.shelter_id = current_user.shelter_id

      if @user.save
        finalize_shelter_user_creation
      else
        render :new, status: :unprocessable_content
      end
    end

    # Show form to update password for a shelter staff member or associated adopter
    def edit_password; end

    # Update password for a staff member or adopter belonging to this shelter
    def update_password
      update_target_user_password(@user, dashboard_path)
    end

    # Delete a shelter staff member or remove an associated adopter from this shelter
    def destroy
      if @user.adopter?
        @user.shelters.delete(current_user.shelter)
        redirect_to dashboard_path, notice: 'Adopter removed from shelter successfully.'
      else
        @user.destroy
        redirect_to dashboard_path, notice: 'Shelter staff deleted successfully.'
      end
    end

    private

    def finalize_shelter_user_creation
      if @user.adopter?
        @user.shelters << current_user.shelter
        redirect_to dashboard_path, notice: 'Shelter adopter created successfully.'
      else
        redirect_to dashboard_path, notice: 'Shelter staff user created successfully.'
      end
    end

    def permitted_shelter_role
      params.dig(:user, :role) == 'adopter' ? 'adopter' : 'shelter_staff'
    end

    def set_managed_user
      @user = User.find(params.expect(:id))
      return if user_belongs_to_current_shelter?(@user)

      redirect_to dashboard_path, alert: 'Access denied. User is not part of your shelter.'
    end

    def user_belongs_to_current_shelter?(user)
      return true if user.shelter_staff? && user.shelter_id == current_user.shelter_id

      user.adopter? && user.shelters.include?(current_user.shelter)
    end

    # Only allow basic account fields so shelter admins cannot assign other shelters.
    def shelter_user_params
      params.expect(user: %i[name email password password_confirmation])
    end
  end
end
