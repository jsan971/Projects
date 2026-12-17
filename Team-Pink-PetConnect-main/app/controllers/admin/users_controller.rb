# frozen_string_literal: true

# Author: Jacob Sanchez
# Admin::UsersController lets site admins create users with any role,
# manage adopter shelter links, reset passwords, and delete accounts.
module Admin
  class UsersController < BaseController
    before_action :set_user, only: %i[edit_password update_password edit_shelters update_shelters destroy]

    def index
      redirect_to admin_dashboard_path
    end

    def new
      @user = User.new
      @shelters = Shelter.order(:name)
    end

    def create
      @user = User.new(admin_user_params)
      @user.role = permitted_admin_role

      if @user.save
        redirect_to admin_dashboard_path, notice: 'User created successfully.'
      else
        @shelters = Shelter.order(:name)
        render :new, status: :unprocessable_content
      end
    end

    # Show form to add or update associated shelters for an adopter
    def edit_shelters
      @shelters = Shelter.order(:name)
    end

    # Save the adopter's associated shelters (adopters can belong to many shelters)
    def update_shelters
      raw_ids = params.dig(:user, :shelter_ids) || params[:shelter_ids] || []
      shelter_ids = Array(raw_ids).compact_blank.map(&:to_i)
      @user.shelters = Shelter.where(id: shelter_ids)
      @user.update(shelter_id: shelter_ids.first)
      redirect_to admin_dashboard_path, notice: 'Adopter shelters updated successfully.'
    end

    # Render form allowing admin to reset a user's password
    def edit_password; end

    # Update password for a specified user in the system list
    def update_password
      update_target_user_password(@user, admin_dashboard_path)
    end

    # Delete users, shelter staff, or other admins
    def destroy
      @user.destroy
      redirect_to admin_dashboard_path, notice: 'User deleted successfully.'
    end

    private

    def set_user
      @user = User.find(params.expect(:id))
    end

    def admin_user_params
      params.expect(user: %i[name email password password_confirmation shelter_id])
    end

    def permitted_admin_role
      requested_role = params.dig(:user, :role).to_s
      User::ROLES.include?(requested_role) ? requested_role : 'adopter'
    end
  end
end
