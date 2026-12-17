# frozen_string_literal: true

class PetsController < ApplicationController
  allow_unauthenticated_access only: %i[index show]
  before_action :resume_session, only: %i[index show]
  before_action :require_shelter_staff, only: %i[new create edit update destroy]
  before_action :require_assigned_shelter, only: %i[new create edit update destroy]
  before_action :set_owned_pet, only: %i[edit update destroy]

  helper_method :shelter_member?, :show_all_shelters?

  def index
    @filters = params.permit(:species, :breed, :sex, :shelter_id, :adoption_status)

    visible_pets = listed_pets
    populate_filter_options(visible_pets)
    @pets = filter_pets(visible_pets).includes(:shelter).order(*pet_ordering)
  end

  def show
    @pet = Pet.includes(:shelter).find(params.expect(:id))
    @favorited = Current.user&.favorites&.exists?(pet_id: @pet.id) || false
  end

  def new
    @pet = Current.user.shelter.pets.build
  end

  def edit; end

  def create
    @pet = Current.user.shelter.pets.build(pet_params)

    if @pet.save
      redirect_to pet_path(@pet), notice: I18n.t('pet_connect.pet.created')
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @pet.update(pet_params)
      redirect_to pet_path(@pet), notice: I18n.t('pet_connect.pet.updated')
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @pet.destroy!
    redirect_to pets_path, notice: I18n.t('pet_connect.pet.deleted')
  end

  private

  def shelter_member?
    current_user&.shelter_member?
  end

  def require_assigned_shelter
    return if shelter_member?

    redirect_to pets_path, alert: 'Your account is not assigned to a shelter yet.'
  end

  def show_all_shelters?
    params[:all] == '1'
  end

  def listed_pets
    return Pet.all unless shelter_member? && !show_all_shelters?

    Pet.where(shelter_id: current_user.shelter_id)
  end

  def pet_ordering
    return [:name] unless shelter_member?

    own_shelter_first = Pet.sanitize_sql_array(['CASE WHEN pets.shelter_id = ? THEN 0 ELSE 1 END',
                                                current_user.shelter_id])
    [Arel.sql(own_shelter_first), :name]
  end

  def set_owned_pet
    @pet = Current.user.shelter.pets.find(params.expect(:id))
  end

  def pet_params
    params.expect(pet: %i[
                    name species breed age sex size description adoption_status image_url
                  ])
  end

  def populate_filter_options(pets)
    @species_options = filter_options(pets, :species)
    @breed_options = filter_options(pets, :breed)
    @sex_options = filter_options(pets, :sex)
    @shelter_options = pets.joins(:shelter).distinct.order('shelters.name').pluck('shelters.name', 'shelters.id')
  end

  def filter_options(pets, attribute)
    pets.where.not(attribute => [nil, '']).distinct.order(attribute).pluck(attribute)
  end

  def filter_pets(pets)
    @filters.each do |attribute, value|
      pets = pets.where(attribute => value) if value.present?
    end
    pets
  end
end
