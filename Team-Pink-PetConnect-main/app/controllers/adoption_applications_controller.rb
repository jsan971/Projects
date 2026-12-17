# frozen_string_literal: true

class AdoptionApplicationsController < ApplicationController
  helper_method :shelter_reviewer?

  before_action :require_login
  before_action :require_application_access, only: %i[index show]
  before_action :require_adopter, only: %i[new create]
  before_action :require_shelter_staff, only: %i[update update_status]
  before_action :set_adoption_application, only: :show
  before_action :set_staff_adoption_application, only: %i[update update_status]

  def index
    @staff_view = shelter_reviewer?
    applications = applications_for_current_user
    applications = applications.where(status: params[:status]) if AdoptionApplication::STATUSES.include?(params[:status])
    @adoption_applications = applications.order(created_at: :desc)
  end

  def show
    @staff_view = shelter_reviewer?
    @adoption_application.set_under_review_status if @staff_view
  end

  def new
    @adoption_application = current_user.adoption_applications.build(pet_id: params[:pet_id])
  end

  def create
    @adoption_application = current_user.adoption_applications.build(adoption_application_params)

    if @adoption_application.save
      redirect_to @adoption_application, notice: I18n.t('adoption_applications.submitted')
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    update_application(application_params)
  end

  def update_status
    update_application(status: params.expect(:status))
  end

  private

  def require_application_access
    return if adopter? || shelter_reviewer?

    redirect_to root_path, alert: 'You are not authorized to access this page'
  end

  def require_adopter
    return if adopter?

    redirect_to adoption_applications_path,
                alert: I18n.t('adoption_applications.adopter_only')
  end

  def require_shelter_staff
    return if current_user.shelter_staff? || current_user.shelter_admin?

    redirect_to root_path, alert: 'You are not authorized to access this page'
  end

  def adopter?
    current_user.adopter?
  end

  def shelter_reviewer?
    current_user.shelter_member?
  end

  def applications_for_current_user
    if shelter_reviewer?
      shelter_applications.includes(:pet, :user)
    elsif current_user.shelter_staff? || current_user.shelter_admin?
      AdoptionApplication.none
    else
      current_user.adoption_applications.includes(:pet, :user)
    end
  end

  def shelter_applications
    return AdoptionApplication.none if current_user.shelter_id.blank?

    AdoptionApplication.for_shelter(current_user.shelter_id)
  end

  def set_adoption_application
    @adoption_application = applications_for_current_user.find(params.expect(:id))
  end

  def set_staff_adoption_application
    @adoption_application = shelter_applications.find(params.expect(:id))
  end

  def update_application(attributes)
    if @adoption_application.update(attributes)
      redirect_to @adoption_application, notice: 'Application updated successfully'
    else
      redirect_to @adoption_application, alert: 'Unable to update application'
    end
  end

  def adoption_application_params
    params.expect(
      adoption_application: %i[
        pet_id
        housing_type
        household_description
        previous_pet_experience
        additional_comments
      ]
    )
  end

  def application_params
    params.expect(adoption_application: [:status])
  end
end
