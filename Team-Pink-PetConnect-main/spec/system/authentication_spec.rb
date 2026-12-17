# frozen_string_literal: true

# Author: Jacob Sanchez
# End-to-end system specs for specific logins, user separation, and admin capabilities.
# These simulate browser interactions using Capybara to confirm all UI flows operate cohesively.

require 'rails_helper'

RSpec.describe 'Authentication and Admin Management', type: :system do
  fixtures :shelters, :users

  let(:adopter) { users(:one) }
  let(:staff) { users(:staff) }
  let(:admin) { users(:jacob_admin) }
  let(:shelter) { shelters(:one) }

  before do
    driven_by(:rack_test)
  end

  describe 'Specific login portals' do
    # Dedicated Admin Login portal directs to admin management dashboard.
    it 'allows admin to log in via Admin Login portal' do
      visit admin_login_path

      fill_in 'Email', with: admin.email
      fill_in 'Password', with: 'jsan97password'
      click_button 'Login'

      expect(page).to have_content('Admin Management Dashboard')
    end

    # Dedicated Shelter Staff Login portal directs to shelter staff dashboard.
    it 'allows shelter staff to log in via Shelter Staff Login portal' do
      visit shelter_staff_login_path

      fill_in 'Email', with: staff.email
      fill_in 'Password', with: 'secret123'
      click_button 'Login'

      visit dashboard_path
      expect(page).to have_content('Shelter Staff Dashboard')
      expect(page).to have_content(shelter.name)
    end

    # Dedicated Adoptee Login portal directs to regular user dashboard.
    it 'allows adopter to log in via Adoptee Login portal' do
      visit adoptee_login_path

      fill_in 'Email', with: adopter.email
      fill_in 'Password', with: 'secret123'
      click_button 'Login'

      visit dashboard_path
      expect(page).to have_content("Welcome to your account dashboard, #{adopter.name}.")
    end
  end

  describe 'Admin Management Dashboard - User separation and shelter management' do
    before do
      visit admin_login_path
      fill_in 'Email', with: admin.email
      fill_in 'Password', with: 'jsan97password'
      click_button 'Login'
    end

    # System overview must separate users by their role into distinct sections.
    it 'displays users separated by role' do
      expect(page).to have_content('Administrators')
      expect(page).to have_content('Shelter Staff')
      expect(page).to have_content('Adopters')
    end

    it 'lists shelters' do
      expect(page).to have_content(shelter.name)
    end

    # Admins can create new shelters directly from the dashboard.
    it 'allows creating a new shelter' do
      click_link 'Add Shelter'

      fill_in 'Name', with: 'Paws & Claws Sanctuary'
      fill_in 'Address', with: '999 Rescue Way'
      click_button 'Create Shelter'

      expect(page).to have_content('Shelter created successfully.')
      expect(page).to have_content('Paws & Claws Sanctuary')
    end

    # Admins can change their own password.
    it 'allows admin to change their own password' do
      click_link 'Change My Password'

      fill_in 'New Password', with: 'newAdminSecret123!'
      fill_in 'Confirm Password', with: 'newAdminSecret123!'
      click_button 'Update Password'

      expect(page).to have_content('Password updated successfully.')
      expect(admin.reload.authenticate('newAdminSecret123!')).to be_truthy
    end
  end
end
