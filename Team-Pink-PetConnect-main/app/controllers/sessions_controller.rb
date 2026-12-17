# frozen_string_literal: true

# Author: Jacob Sanchez
# SessionsController handles authentication lifecycle: rendering specific login views
# (Admin Login, Shelter Staff Login, Adoptee Login), verifying credentials,
# issuing user session cookies, and logging out.

class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[login_admin login_shelter_staff login_adoptee new create]

  def login_admin
    @portal_title = 'Admin Login'
    render :login
  end

  def login_shelter_staff
    @portal_title = 'Shelter Staff Login'
    render :login
  end

  def login_adoptee
    @portal_title = 'Adoptee Login'
    render :login
  end

  def new
    @portal_title = 'Login'
    render :login
  end

  def create
    email = params[:email].to_s.strip.downcase
    user = User.find_by(email: email)

    if user&.authenticate(params[:password])
      reset_session
      start_new_session_for(user)
      session[:user_id] = user.id

      if user.role == 'admin'
        redirect_to admin_dashboard_path, notice: 'Logged in successfully.'
      else
        redirect_to dashboard_path, notice: 'Logged in successfully.'
      end
    else
      @portal_title = params[:portal_title].presence || 'Login'
      flash.now[:alert] = 'Invalid email or password.'
      render :login, status: :unprocessable_content
    end
  end

  def destroy
    terminate_session
    reset_session
    @current_user = nil
    redirect_to root_path, notice: 'Logged out successfully.'
  end
end
