# frozen_string_literal: true

# Author: Jacob Sanchez
# Request specs for shelter management in the admin dashboard:
# viewing list of shelters, creating shelters, and deleting shelters.

require 'rails_helper'

RSpec.describe 'Admin::Shelters', type: :request do
  fixtures :shelters, :users

  let(:admin) { users(:jacob_admin) }
  let(:adopter) { users(:one) }
  let(:shelter) { shelters(:one) }

  context 'when authenticated as admin' do
    before do
      post login_path, params: { email: admin.email, password: 'jsan97password' }
    end

    # Admin must be able to view list of shelters.
    it 'renders the list of shelters on the admin dashboard and index' do
      get admin_shelters_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include(shelter.name)
    end

    # Admin must be able to create a new shelter.
    it 'allows admin to create a new shelter' do
      expect do
        post admin_shelters_path, params: {
          shelter: {
            name: 'New Hope Animal Rescue',
            address: '500 Rescue Blvd, Austin, TX',
            phone: '512-555-9999',
            email: 'info@newhope.org'
          }
        }
      end.to change(Shelter, :count).by(1)
      expect(response).to redirect_to(admin_dashboard_path)
    end

    # Admin must be able to delete a shelter.
    it 'allows admin to delete an existing shelter' do
      expect do
        delete admin_shelter_path(shelter)
      end.to change(Shelter, :count).by(-1)
      expect(response).to redirect_to(admin_dashboard_path)
    end
  end

  context 'when authenticated as a regular adopter' do
    before do
      post login_path, params: { email: adopter.email, password: 'secret123' }
    end

    # Non-admins must not be able to manage shelters.
    it 'denies access to shelter creation' do
      get new_admin_shelter_path
      expect(response).to redirect_to(root_path)
    end
  end
end
