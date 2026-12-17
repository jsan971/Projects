# frozen_string_literal: true

# Author: Jacob Sanchez
# Request specs for shelter staff creating, updating passwords for, and removing
# adopter accounts associated with their shelter.

require 'rails_helper'

RSpec.describe 'ShelterStaff::Users', type: :request do
  fixtures :shelters, :users

  let(:shelter) { shelters(:one) }
  let(:staff) { users(:staff) }
  let(:adopter) { users(:one) }

  before do
    adopter.shelters << shelter
  end

  context 'when authenticated as shelter staff' do
    before do
      post login_path, params: { email: staff.email, password: 'secret123' }
    end

    describe 'GET /shelter_staff/users/new' do
      it 'renders the new shelter adopter form for their assigned shelter' do
        get new_shelter_staff_user_path
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Create Shelter Adopter')
        expect(response.body).to include(shelter.name)
      end
    end

    describe 'POST /shelter_staff/users' do
      let(:valid_adopter_params) do
        {
          user: {
            name: 'New Shelter Adopter',
            email: 'new_shelter_adopter@example.com',
            password: 'adopterPassword123',
            password_confirmation: 'adopterPassword123'
          }
        }
      end

      it 'creates an adopter user automatically associated with the staff member shelter' do
        expect { post shelter_staff_users_path, params: valid_adopter_params }.to change(User, :count).by(1)
        expect(response).to redirect_to(dashboard_path)
        created_user = User.find_by(email: 'new_shelter_adopter@example.com')
        expect(created_user.shelters).to include(shelter)
      end

      it 'ignores attempts to override role or shelter_id and locks to adopter and own shelter' do
        override_params = {
          user: valid_adopter_params[:user].merge(role: 'shelter_staff', shelter_id: shelters(:two).id)
        }
        post shelter_staff_users_path, params: override_params
        created_user = User.find_by(email: 'new_shelter_adopter@example.com')
        expect(created_user.role).to eq('adopter')
        expect(created_user.shelters).to contain_exactly(shelter)
      end

      it 'rejects invalid user parameters with unprocessable content' do
        invalid_params = {
          user: { name: '', email: 'bad-email', password: 'short', password_confirmation: 'mismatch' }
        }
        expect { post shelter_staff_users_path, params: invalid_params }.not_to change(User, :count)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    describe 'PATCH /shelter_staff/users/:id/password - Updating shelter adopter passwords' do
      let(:unassociated_adopter) { users(:two) }

      it 'renders the password edit page for an associated adopter' do
        get password_shelter_staff_user_path(adopter)
        expect(response).to have_http_status(:success)
        expect(response.body).to include(adopter.name)
      end

      it 'allows shelter staff to update an associated shelter adopter password' do
        patch password_shelter_staff_user_path(adopter), params: {
          user: { password: 'staffUpdatedAdopter123!', password_confirmation: 'staffUpdatedAdopter123!' }
        }
        expect(response).to redirect_to(dashboard_path)
        expect(adopter.reload.authenticate('staffUpdatedAdopter123!')).to be_truthy
      end

      it 'blocks shelter staff from updating an unassociated adopter password' do
        patch password_shelter_staff_user_path(unassociated_adopter), params: {
          user: { password: 'hackedPassword123!', password_confirmation: 'hackedPassword123!' }
        }
        expect(response).to redirect_to(dashboard_path)
        expect(unassociated_adopter.reload.authenticate('hackedPassword123!')).to be_falsey
      end
    end

    describe 'DELETE /shelter_staff/users/:id - Removing shelter adopters' do
      it 'allows shelter staff to remove an associated adopter from their shelter' do
        delete shelter_staff_user_path(adopter)
        expect(response).to redirect_to(dashboard_path)
        expect(adopter.reload.shelters).not_to include(shelter)
      end
    end
  end

  context 'when authenticated as a regular adopter' do
    before do
      post login_path, params: { email: adopter.email, password: 'secret123' }
    end

    it 'denies access to shelter staff adopter management' do
      get new_shelter_staff_user_path
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq('Access denied. Shelter staff only.')
    end
  end
end
