# frozen_string_literal: true

# Author: Jacob Sanchez
# Request specs for public user registration and account creation endpoints.
# Public registration strictly creates adopter accounts, preventing unverified users
# from gaining elevated shelter staff or administrative privileges.

require 'rails_helper'

RSpec.describe 'Users', type: :request do
  fixtures :shelters

  describe 'GET /register' do
    # Verify the registration form renders with all required inputs so the UI contract isn't broken.
    it 'returns a successful response' do
      get register_path
      expect(response).to have_http_status(:success)
    end

    it 'renders the register form with required fields' do
      get register_path
      expect(response.body).to include('Register')
      expect(response.body).to include('name="user[name]"')
      expect(response.body).to include('name="user[email]"')
    end

    it 'renders password fields' do
      get register_path
      expect(response.body).to include('name="user[password]"')
      expect(response.body).to include('name="user[password_confirmation]"')
    end

    # Authorization guard: public registration must not offer role or shelter affiliation selection.
    it 'does not render role selector or shelter affiliation options' do
      get register_path
      expect(response.body).not_to include('name="user[role]"')
      expect(response.body).not_to include('name="user[shelter_id]"')
    end
  end

  describe 'GET /signup' do
    # /signup is a user-friendly alias for /register, so make sure it loads properly.
    it 'returns a successful response via signup alias route without role dropdown' do
      get signup_path
      expect(response).to have_http_status(:success)
      expect(response.body).not_to include('name="user[role]"')
    end
  end

  describe 'POST /register' do
    context 'with valid parameters for an adopter' do
      let(:valid_params) do
        {
          user: {
            name: 'New Adopter',
            email: 'new_adopter@example.com',
            password: 'password123',
            password_confirmation: 'password123'
          }
        }
      end

      # A successful signup should create the record, sign the user in, and redirect to dashboard with a notice.
      it 'creates a new user and redirects to dashboard' do
        expect do
          post register_path, params: valid_params
        end.to change(User, :count).by(1)
        expect(response).to redirect_to(dashboard_path)
      end

      it 'logs in the user and assigns adopter role' do
        post register_path, params: valid_params
        new_user = User.find_by(email: 'new_adopter@example.com')
        expect(session[:user_id]).to eq(new_user.id)
        expect(new_user.role).to eq('adopter')
        expect(new_user.shelter_id).to be_nil
      end

      it 'displays a success notice' do
        post register_path, params: valid_params
        expect(flash[:notice]).to eq('Account created successfully.')
      end
    end

    context 'when attempting to pass shelter staff role or shelter affiliation in registration params' do
      let(:shelter) { shelters(:one) }
      let(:staff_attempt_params) do
        {
          user: {
            name: 'Dedicated Staff',
            email: 'dedicated_staff@example.com',
            password: 'password123',
            password_confirmation: 'password123',
            role: 'shelter_staff',
            shelter_id: shelter.id
          }
        }
      end

      it 'safely defaults role to adopter and ignores shelter affiliation' do
        expect do
          post register_path, params: staff_attempt_params
        end.to change(User, :count).by(1)

        created_user = User.find_by(email: 'dedicated_staff@example.com')
        expect(created_user.role).to eq('adopter')
        expect(created_user.shelter_id).to be_nil
      end

      it 'redirects the new adopter user to the dashboard' do
        post register_path, params: staff_attempt_params
        expect(response).to redirect_to(dashboard_path)
      end
    end

    context 'when attempting to pass an unpermitted shelter_admin role in registration params' do
      let(:shelter) { shelters(:one) }
      let(:shelter_admin_attempt_params) do
        {
          user: {
            name: 'Sneaky Shelter Admin',
            email: 'sneaky_shelter_admin@example.com',
            password: 'password123',
            password_confirmation: 'password123',
            role: 'shelter_admin',
            shelter_id: shelter.id
          }
        }
      end

      it 'ignores shelter_admin role in public signup and defaults safely to adopter' do
        post register_path, params: shelter_admin_attempt_params
        created_user = User.find_by(email: 'sneaky_shelter_admin@example.com')
        expect(created_user.role).to eq('adopter')
        expect(created_user.shelter_id).to be_nil
      end
    end

    context 'when attempting to pass an unpermitted admin role in registration params' do
      let(:admin_attempt_params) do
        {
          user: {
            name: 'Sneaky Admin',
            email: 'sneaky_admin@example.com',
            password: 'password123',
            password_confirmation: 'password123',
            role: 'admin'
          }
        }
      end

      # Security requirement: public sign-up must reject admin escalation and default safely to adopter.
      it 'ignores admin role in public signup and defaults safely to adopter' do
        post register_path, params: admin_attempt_params
        created_user = User.find_by(email: 'sneaky_admin@example.com')
        expect(created_user.role).to eq('adopter')
        expect(created_user.shelter_id).to be_nil
      end
    end

    context 'with an email that is already registered' do
      before do
        User.create!(
          name: 'Jane Doe',
          email: 'taken-email@example.com',
          password: 'password123',
          password_confirmation: 'password123',
          role: 'adopter'
        )
      end

      # A second account must not be created, and the form must say the email is taken.
      it 'does not create a user and reports that the email is already taken' do
        expect do
          post register_path, params: {
            user: {
              name: 'Imposter',
              email: 'taken-email@example.com',
              password: 'password123',
              password_confirmation: 'password123',
              role: 'adopter'
            }
          }
        end.not_to change(User, :count)

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include('Email has already been taken')
      end
    end

    context 'with invalid parameters' do
      let(:invalid_params) do
        {
          user: {
            name: '',
            email: 'invalid-email',
            password: 'password123',
            password_confirmation: 'mismatch'
          }
        }
      end

      # Reject bad inputs with 422 Unprocessable Entity and don't create or log in a blank/invalid user.
      it 'does not create a user and returns unprocessable entity' do
        expect do
          post register_path, params: invalid_params
        end.not_to change(User, :count)
        expect(response).to have_http_status(:unprocessable_content)
      end

      it 'does not log the user in' do
        post register_path, params: invalid_params
        expect(session[:user_id]).to be_nil
      end
    end
  end

  describe 'POST /signup' do
    let(:valid_params) do
      {
        user: {
          name: 'Signup User',
          email: 'signup_user@example.com',
          password: 'password123',
          password_confirmation: 'password123'
        }
      }
    end

    # Confirm the /signup alias route also accepts POST requests and registers as adopter.
    it 'creates a new adopter user via signup alias' do
      expect do
        post signup_path, params: valid_params
      end.to change(User, :count).by(1)
      expect(User.find_by(email: 'signup_user@example.com').role).to eq('adopter')
    end
  end
end
