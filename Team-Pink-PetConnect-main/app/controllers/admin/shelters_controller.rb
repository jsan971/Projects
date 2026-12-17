# frozen_string_literal: true

# Author: Jacob Sanchez
# Admin::SheltersController allows administrators to view, create, and delete shelters.
module Admin
  class SheltersController < BaseController
    before_action :set_shelter, only: [:destroy]

    def index
      @shelters = Shelter.order(:name)
    end

    def new
      @shelter = Shelter.new
    end

    def create
      @shelter = Shelter.new(shelter_params)
      if @shelter.save
        redirect_to admin_dashboard_path, notice: 'Shelter created successfully.'
      else
        render :new, status: :unprocessable_content
      end
    end

    def destroy
      @shelter.destroy
      redirect_to admin_dashboard_path, notice: 'Shelter deleted successfully.'
    end

    private

    def set_shelter
      @shelter = Shelter.find(params.expect(:id))
    end

    def shelter_params
      params.expect(shelter: %i[name address phone email])
    end
  end
end
