# frozen_string_literal: true

# Author: Jacob Sanchez
# UsersController manages public account registration strictly for prospective adopters.
# Elevated roles (shelter staff, administrator) and shelter affiliations cannot be self-selected.
class UsersController < ApplicationController
  allow_unauthenticated_access

  def new
    @user = User.new(role: 'adopter')
  end

  def create
    @user = User.new(user_params)
    @user.role = 'adopter'
    @user.shelter_id = nil

    if @user.save
      reset_session
      start_new_session_for(@user)
      session[:user_id] = @user.id
      redirect_to dashboard_path, notice: 'Account created successfully.'
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  # Filter permitted registration attributes from incoming public parameters.
  # Role and shelter affiliation are strictly excluded to prevent unauthorized privilege escalation.
  def user_params
    params.expect(user: %i[name email password password_confirmation])
  end
end
