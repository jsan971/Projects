# frozen_string_literal: true

# Author: Jacob Sanchez
# Request specs for shelter admins: dashboard separation by user type, creating shelter staff,
# updating passwords for staff and associated adopters, and deleting/removing them from the shelter.

require 'rails_helper'

RSpec.describe 'ShelterAdmin::Users', type: :request do
  fixtures :shelters, :users

  let(:shelter) { shelters(:one) }
  let(:staff) { users(:staff) }
  let(:adopter) { users(:one) }

  before do
    adopter.shelters << shelter
  end

  context 'when authenticated as a shelter admin' do
    before do
      post login_path, params: { email: users(:shelter_admin).email, password: 'secret123' }
    end

    describe 'GET /dashboard - Shelter Admin Dashboard per user type' do
      it 'displays separate sections for Shelter Staff and Shelter Adopters' do
        get dashboard_path
        expect(response.body).to include('Shelter Staff')
        expect(response.body).to include('Shelter Adopters')
      end

      it 'lists the associated shelter staff and shelter adopters' do
        get dashboard_path
        expect(response.body).to include(staff.name)
        expect(response.body).to include(adopter.name)
        expect(response.body).not_to include(users(:two).name)
      end
    end

    describe 'GET /shelter_admin/users/new' do
      it 'renders the new shelter staff form for their assigned shelter' do
        get new_shelter_admin_user_path
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Create Shelter Staff')
        expect(response.body).to include(shelter.name)
      end
    end

    describe 'POST /shelter_admin/users' do
      let(:valid_staff_params) do
        {
          user: {
            name: 'New Shelter Worker',
            email: 'new_worker@example.com',
            password: 'workerPassword123',
            password_confirmation: 'workerPassword123'
          }
        }
      end

      it 'creates a shelter_staff user automatically assigned to the shelter admin shelter' do
        expect { post shelter_admin_users_path, params: valid_staff_params }.to change(User, :count).by(1)
        expect(response).to redirect_to(dashboard_path)
        created_user = User.find_by(email: 'new_worker@example.com')
        expect(created_user).to have_attributes(role: 'shelter_staff', shelter_id: shelter.id)
      end

      it 'allows shelter admin to create an adopter user automatically associated with their shelter' do
        adopter_params = {
          user: valid_staff_params[:user].merge(email: 'shelter_adopter@example.com', role: 'adopter')
        }
        expect { post shelter_admin_users_path, params: adopter_params }.to change(User, :count).by(1)
        created_adopter = User.find_by(email: 'shelter_adopter@example.com')
        expect(created_adopter.role).to eq('adopter')
        expect(created_adopter.shelters).to include(shelter)
      end

      it 'ignores attempts to override role or shelter_id and locks to shelter_staff and own shelter' do
        override_params = {
          user: valid_staff_params[:user].merge(role: 'admin', shelter_id: shelters(:two).id)
        }
        post shelter_admin_users_path, params: override_params
        created_user = User.find_by(email: 'new_worker@example.com')
        expect(created_user).to have_attributes(role: 'shelter_staff', shelter_id: shelter.id)
      end

      it 'rejects invalid user parameters with unprocessable entity' do
        invalid_params = {
          user: { name: '', email: 'bad-email', password: 'short', password_confirmation: 'mismatch' }
        }
        expect { post shelter_admin_users_path, params: invalid_params }.not_to change(User, :count)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    describe 'PATCH /shelter_admin/users/:id/password - Updating passwords' do
      let(:unassociated_adopter) { users(:two) }

      it 'renders the password edit page for a shelter staff member' do
        get password_shelter_admin_user_path(staff)
        expect(response).to have_http_status(:success)
        expect(response.body).to include(staff.name)
      end

      it 'allows shelter admin to update a shelter staff password' do
        patch password_shelter_admin_user_path(staff), params: {
          user: { password: 'updatedStaff123!', password_confirmation: 'updatedStaff123!' }
        }
        expect(response).to redirect_to(dashboard_path)
        expect(staff.reload.authenticate('updatedStaff123!')).to be_truthy
      end

      it 'allows shelter admin to update an associated shelter adopter password' do
        patch password_shelter_admin_user_path(adopter), params: {
          user: { password: 'updatedAdopter123!', password_confirmation: 'updatedAdopter123!' }
        }
        expect(response).to redirect_to(dashboard_path)
        expect(adopter.reload.authenticate('updatedAdopter123!')).to be_truthy
      end

      it 'rejects a blank password when updating a shelter user password' do
        patch password_shelter_admin_user_path(staff), params: {
          user: { password: '', password_confirmation: '' }
        }
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include('Password cannot be blank.')
      end

      it 'rejects a mismatched password confirmation when updating a shelter user password' do
        patch password_shelter_admin_user_path(staff), params: {
          user: { password: 'validPassword123', password_confirmation: 'mismatch123' }
        }
        expect(response).to have_http_status(:unprocessable_content)
      end

      it 'blocks updating password for a user not associated with their shelter' do
        patch password_shelter_admin_user_path(unassociated_adopter), params: {
          user: { password: 'hackedPassword123!', password_confirmation: 'hackedPassword123!' }
        }
        expect(response).to redirect_to(dashboard_path)
        expect(unassociated_adopter.reload.authenticate('hackedPassword123!')).to be_falsey
      end
    end

    describe 'DELETE /shelter_admin/users/:id - Deleting or removing users' do
      it 'allows shelter admin to delete a shelter staff member in their shelter' do
        expect do
          delete shelter_admin_user_path(staff)
        end.to change(User, :count).by(-1)
        expect(response).to redirect_to(dashboard_path)
      end

      it 'allows shelter admin to remove an associated adopter from their shelter' do
        delete shelter_admin_user_path(adopter)
        expect(response).to redirect_to(dashboard_path)
        expect(adopter.reload.shelters).not_to include(shelter)
      end
    end
  end

  context 'when authenticated as regular shelter staff' do
    before do
      post login_path, params: { email: staff.email, password: 'secret123' }
    end

    it 'denies access to shelter admin user management' do
      get new_shelter_admin_user_path
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq('Access denied. Shelter admins only.')
    end
  end

  context 'when authenticated as a regular adopter' do
    before do
      post login_path, params: { email: adopter.email, password: 'secret123' }
    end

    it 'denies access to shelter admin user management' do
      get new_shelter_admin_user_path
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq('Access denied. Shelter admins only.')
    end
  end
end
