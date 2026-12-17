# frozen_string_literal: true

# Author: Jacob Sanchez
# Request specs for the admin interface: user management, password updates,
# system overview user separation, and account deletion.

require 'rails_helper'

RSpec.describe 'Admin::Users', type: :request do
  fixtures :shelters, :users

  let(:admin) { users(:jacob_admin) }
  let(:adopter) { users(:one) }
  let(:shelter) { shelters(:one) }

  before do
    post login_path, params: { email: admin.email, password: 'jsan97password' }
  end

  describe 'GET /admin/dashboard - System Overview user separation' do
    # System overview must clearly separate users by their specific role.
    it 'displays distinct sections for Administrators, Shelter Admins, Shelter Staff, and Adopters' do
      get admin_dashboard_path
      expect(response.body).to include('Administrators')
      expect(response.body).to include('Shelter Admins')
      expect(response.body).to include('Shelter Staff')
    end

    it 'lists user details under their respective role sections' do
      get admin_dashboard_path
      expect(response.body).to include(users(:shelter_admin).name)
      expect(response.body).to include(users(:staff).name)
      expect(response.body).to include(adopter.name)
    end
  end

  describe 'Admin changing own password' do
    # Admins should be able to update their own password.
    it 'allows the admin to change their own password' do
      patch admin_password_path, params: {
        password: 'newSecretPassword123!',
        password_confirmation: 'newSecretPassword123!'
      }
      expect(response).to redirect_to(admin_dashboard_path)
      expect(admin.reload.authenticate('newSecretPassword123!')).to be_truthy
    end
  end

  describe 'Admin changing another user password' do
    # Admins can update passwords for users in the system list.
    it 'allows the admin to update an adopter user password' do
      patch password_admin_user_path(adopter), params: {
        user: {
          password: 'newAdopterPassword123!',
          password_confirmation: 'newAdopterPassword123!'
        }
      }
      expect(response).to redirect_to(admin_dashboard_path)
      expect(adopter.reload.authenticate('newAdopterPassword123!')).to be_truthy
    end
  end

  describe 'POST /admin/users - Admin creating users' do
    # Only administrators can provision shelter staff accounts and assign shelter affiliations.
    it 'allows an admin to create a shelter staff user with an assigned shelter' do
      staff_params = {
        name: 'Authorized Staff',
        email: 'authorized_staff@example.com',
        password: 'staffPassword123!',
        password_confirmation: 'staffPassword123!',
        role: 'shelter_staff',
        shelter_id: shelter.id
      }

      expect { post admin_users_path, params: { user: staff_params } }.to change(User, :count).by(1)
      expect(response).to redirect_to(admin_dashboard_path)
      created_staff = User.find_by(email: 'authorized_staff@example.com')
      expect(created_staff).to have_attributes(role: 'shelter_staff', shelter_id: shelter.id)
    end

    # Administrators can also provision shelter admin accounts assigned to a specific shelter.
    it 'allows an admin to create a shelter admin user with an assigned shelter' do
      shelter_admin_params = {
        name: 'Authorized Shelter Admin',
        email: 'authorized_shelter_admin@example.com',
        password: 'shelterAdminPassword123!',
        password_confirmation: 'shelterAdminPassword123!',
        role: 'shelter_admin',
        shelter_id: shelter.id
      }

      expect { post admin_users_path, params: { user: shelter_admin_params } }.to change(User, :count).by(1)
      expect(response).to redirect_to(admin_dashboard_path)
      created_admin = User.find_by(email: 'authorized_shelter_admin@example.com')
      expect(created_admin).to have_attributes(role: 'shelter_admin', shelter_id: shelter.id)
    end
  end

  describe 'Admin deleting users and other admins' do
    let(:other_admin) { users(:fabiola_admin) }

    # Admins can delete regular user accounts.
    it 'allows deleting an adopter user' do
      expect do
        delete admin_user_path(adopter)
      end.to change(User, :count).by(-1)
      expect(response).to redirect_to(admin_dashboard_path)
    end

    # Admins can delete other admin accounts.
    it 'allows deleting another admin account' do
      expect do
        delete admin_user_path(other_admin)
      end.to change(User, :count).by(-1)
      expect(User.find_by(id: other_admin.id)).to be_nil
    end
  end

  describe 'Admin managing adopter shelters' do
    let(:other_shelter) { shelters(:two) }

    # Admins can add an associated shelter to an existing adopter.
    it 'allows adding an associated shelter to an adopter' do
      patch shelters_admin_user_path(adopter), params: {
        user: { shelter_ids: [shelter.id] }
      }
      expect(response).to redirect_to(admin_dashboard_path)
      expect(adopter.reload.shelters).to contain_exactly(shelter)
    end

    # Adopters can belong to multiple shelters or be moved to another shelter.
    it 'allows updating an adopter to belong to multiple shelters' do
      adopter.shelters << shelter
      patch shelters_admin_user_path(adopter), params: {
        user: { shelter_ids: [shelter.id, other_shelter.id] }
      }
      expect(response).to redirect_to(admin_dashboard_path)
      expect(adopter.reload.shelters).to contain_exactly(shelter, other_shelter)
    end
  end
end
