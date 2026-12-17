# frozen_string_literal: true

# Author: Jacob Sanchez
# ApplicationController provides global session helpers and authorization filters.
class ApplicationController < ActionController::Base
  include Authentication

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_user, :logged_in?

  private

  def current_user
    if session[:user_id]
      @current_user ||= User.find_by(id: session[:user_id])
      session[:user_id] = nil if @current_user.nil?
    end
    @current_user
  end

  def logged_in?
    current_user.present?
  end

  def require_login
    return if logged_in?

    flash[:alert] = 'Please log in to access this page.'
    redirect_to login_path
  end
  alias authenticate_user! require_login
  alias require_user require_login

  def load_shelter_application_dashboard(shelter_id)
    applications = AdoptionApplication.for_shelter(shelter_id)
    @pending_applications = applications.where(status: 'Submitted').includes(:user, pet: :shelter)
    @under_review_applications = applications.where(status: 'Under Review').includes(:user, pet: :shelter)
    @accepted_applications = applications.where(status: 'Approved').includes(:user, pet: :shelter)
    @rejected_applications = applications.where(status: 'Denied').includes(:user, pet: :shelter)
    @recent_applications = applications.order(created_at: :desc).limit(5).includes(:user, pet: :shelter)
  end

  def require_admin
    redirect_to login_path and return unless logged_in?

    return if current_user.admin?

    flash[:alert] = 'Access denied. Admins only.'
    redirect_to root_path
  end

  def require_shelter_admin
    redirect_to login_path and return unless logged_in?

    return if current_user.shelter_admin?

    flash[:alert] = 'Access denied. Shelter admins only.'
    redirect_to root_path
  end

  def require_shelter_staff
    redirect_to login_path and return unless logged_in?

    return if current_user.shelter_staff? || current_user.shelter_admin?

    flash[:alert] = 'Access denied. Shelter staff only.'
    redirect_to root_path
  end

  def update_target_user_password(user, success_redirect_path, template: :edit_password)
    password = params.dig(:user, :password) || params[:password]
    confirmation = params.dig(:user, :password_confirmation) || params[:password_confirmation]

    if password.blank?
      flash.now[:alert] = 'Password cannot be blank.'
      render template, status: :unprocessable_content
    elsif user.update(password: password, password_confirmation: confirmation)
      redirect_to success_redirect_path, notice: 'Password updated successfully.'
    else
      render template, status: :unprocessable_content
    end
  end
end
