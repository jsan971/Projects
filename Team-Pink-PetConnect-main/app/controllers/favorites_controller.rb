# frozen_string_literal: true

class FavoritesController < ApplicationController
  before_action :require_login
  before_action :require_adopter
  before_action :set_pet, only: :create

  def index
    @pets = current_user.favorites.includes(pet: :shelter).map(&:pet)
  end

  def create
    @pet.favorites.find_or_create_by!(user: current_user)
    redirect_to pet_path(@pet), notice: I18n.t('pet_connect.favorite.added')
  end

  private

  def set_pet
    @pet = Pet.find(params.expect(:pet_id))
  end

  def require_adopter
    return if current_user.adopter?

    redirect_to root_path, alert: I18n.t('pet_connect.adopter_required')
  end
end
