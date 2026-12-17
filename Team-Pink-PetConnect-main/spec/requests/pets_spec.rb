# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Pets', type: :request do
  let!(:shelter) { Shelter.create!(name: 'Test Shelter') }
  let!(:pet) do
    Pet.create!(
      shelter: shelter,
      name: 'Test Pet',
      species: 'Dog',
      breed: 'Labrador',
      age: 2,
      sex: 'Male',
      size: 'Medium',
      description: 'A friendly test pet',
      adoption_status: 'available'
    )
  end

  describe 'GET /pets' do
    it 'shows pets page with all the listing' do
      get pets_path

      expect(response).to have_http_status(:success)
      expect(response.body).to include('Test Pet')
    end
  end

  describe 'GET /pets shelter scoping' do
    let(:password) { 'testpassword' }

    before do
      Pet.create!(
        shelter: Shelter.create!(name: 'Across Town Shelter'),
        name: 'Faraway Pet',
        species: 'Cat',
        adoption_status: 'available'
      )
    end

    def sign_in(role, assigned: true)
      user = User.create!(
        name: 'Scoped User', email: "scoped-#{role}@example.com", password: password,
        role: role, shelter: role == 'adopter' || !assigned ? nil : shelter
      )
      post login_path, params: { email: user.email, password: password }
    end

    it 'shows visitors every shelter without a toggle' do
      get pets_path

      expect(response.body).to include('Test Pet', 'Faraway Pet')
      expect(response.body).not_to include('All shelters')
    end

    it 'shows adopters every shelter without a toggle' do
      sign_in('adopter')
      get pets_path

      expect(response.body).to include('Test Pet', 'Faraway Pet')
      expect(response.body).not_to include('All shelters')
    end

    it 'limits staff to their own shelter by default and offers the toggle off' do
      sign_in('shelter_staff')
      get pets_path

      expect(response.body).to include('Test Pet', 'All shelters: Off')
      expect(response.body).not_to include('Faraway Pet')
    end

    it 'shows staff every shelter when the toggle is on' do
      sign_in('shelter_staff')
      get pets_path(all: 1)

      expect(response.body).to include('Test Pet', 'Faraway Pet', 'All shelters: On')
    end

    it 'lists staff their own shelter first, then by name, when the toggle is on' do
      Pet.create!(shelter: Shelter.create!(name: 'Elsewhere'), name: 'Aardvark', species: 'Dog',
                  adoption_status: 'available')
      sign_in('shelter_staff')
      get pets_path(all: 1)

      expect(response.body.index('Test Pet')).to be < response.body.index('Aardvark')
    end

    it 'keeps plain name order for adopters' do
      Pet.create!(shelter: Shelter.create!(name: 'Elsewhere'), name: 'Aardvark', species: 'Dog',
                  adoption_status: 'available')
      sign_in('adopter')
      get pets_path

      expect(response.body.index('Aardvark')).to be < response.body.index('Test Pet')
    end

    it 'treats staff without a shelter like a visitor on the pet list' do
      sign_in('shelter_staff', assigned: false)
      get pets_path

      expect(response.body).to include('Test Pet', 'Faraway Pet')
      expect(response.body).not_to include('All shelters', 'Add New Pet')
    end

    it 'sends staff without a shelter away from the new listing form' do
      sign_in('shelter_staff', assigned: false)

      get new_pet_path

      expect(response).to redirect_to(pets_path)
    end

    it 'does not let staff without a shelter create a listing' do
      sign_in('shelter_admin', assigned: false)

      expect { post pets_path, params: { pet: { name: 'Ghost Pet', species: 'Dog' } } }.not_to change(Pet, :count)
      expect(response).to redirect_to(pets_path)
    end

    it 'applies the same default to shelter admins' do
      sign_in('shelter_admin')
      get pets_path

      expect(response.body).to include('Test Pet', 'All shelters: Off')
      expect(response.body).not_to include('Faraway Pet')
    end
  end

  describe 'GET /pets/:id' do
    before { get pet_path(pet) }

    it 'shows the pet name and returns success' do
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Test Pet')
    end

    it 'shows the pet species and breed' do
      expect(response.body).to include('Dog')
      expect(response.body).to include('Labrador')
    end

    it 'shows the pet age, sex, and size' do
      expect(response.body).to include('2 years')
      expect(response.body).to include('Male')
      expect(response.body).to include('Medium')
    end

    it 'shows the description and shelter' do
      expect(response.body).to include('A friendly test pet')
      expect(response.body).to include('Test Shelter')
    end
  end

  describe 'GET /pets/:id for an unknown pet' do
    it 'returns not found' do
      get pet_path(id: -1)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'staff pet management' do
    let(:password) { 'testpassword' }
    let(:listing_attributes) do
      {
        name: 'New Pet',
        species: 'Cat',
        breed: 'Siamese',
        age: 1,
        sex: 'Female',
        size: 'Small',
        description: 'A cute new pet',
        adoption_status: 'available'
      }
    end
    let(:staff) do
      User.create!(
        name: 'test staff',
        email: 'teststaff@tamu.edu',
        password: password,
        role: 'shelter_staff',
        shelter: shelter
      )
    end

    before do
      post login_path, params: { email: staff.email, password: password }
    end

    it 'creates a listing for the staff members' do
      expect { post pets_path, params: { pet: listing_attributes } }.to change(Pet, :count).by(1)

      created_pet = Pet.find_by!(name: 'New Pet')
      expect(created_pet.shelter).to eq(shelter)
      expect(response).to redirect_to(pet_path(created_pet))
    end

    it 'rejects listing with missing required field' do
      expect { post pets_path, params: { pet: listing_attributes.merge(name: '') } }.not_to change(Pet, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('Name can&#39;t be blank')
    end

    it 'cant update listing for another shelter' do
      other_pet = create_other_shelter_pet
      patch pet_path(other_pet), params: { pet: { name: 'Updated Pet Name' } }

      expect(response).to have_http_status(:not_found)
      expect(other_pet.reload.name).to eq('Another Pet')
    end

    it 'cant open the edit form for another shelter' do
      other_pet = create_other_shelter_pet

      get edit_pet_path(other_pet)

      expect(response).to have_http_status(:not_found)
      expect(other_pet.reload.name).to eq('Another Pet')
    end

    it 'cant remove a listing for another shelter' do
      other_pet = create_other_shelter_pet

      expect { delete pet_path(other_pet) }.not_to change(Pet, :count)
      expect(response).to have_http_status(:not_found)
      expect(other_pet.reload.name).to eq('Another Pet')
    end

    it 'shows the edit form for its own listing' do
      get edit_pet_path(pet)
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Edit pet listing')
    end

    it 'updates its own listing' do
      patch pet_path(pet), params: { pet: { name: 'New Pet Name' } }
      expect(response).to have_http_status(:redirect)
      expect(pet.reload.name).to eq('New Pet Name')
    end

    it 'rejects an update without name' do
      patch pet_path(pet), params: { pet: { name: '' } }
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('Name can&#39;t be blank')
    end

    it 'deletes listing' do
      expect { delete pet_path(pet) }.to change(Pet, :count).by(-1)
      expect(response).to redirect_to(pets_path)
    end

    def create_other_shelter_pet
      other_shelter = Shelter.create!(name: 'Another test Shelter')
      Pet.create!(shelter: other_shelter, name: 'Another Pet', species: 'Dog', adoption_status: 'available')
    end
  end
end
