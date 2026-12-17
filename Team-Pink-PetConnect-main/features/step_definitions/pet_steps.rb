# frozen_string_literal: true

Given('a pet named {string} is available at {string}') do |pet_name, shelter_name|
  shelter = Shelter.create!(name: shelter_name)
  Pet.create!(
    shelter: shelter,
    name: pet_name,
    species: 'Dog',
    breed: 'Labrador',
    age: 2,
    sex: 'Male',
    size: 'Medium',
    description: 'A friendly test pet',
    adoption_status: 'available'
  )
end

When('I visit the pets page') do
  visit pets_path
end

When('I click the all shelters toggle') do
  click_button 'All shelters: Off'
end

Then('I should not see {string}') do |content|
  expect(page).to have_no_content(content)
end

When('I validate a pet with image URL {string}') do |image_url|
  @image_test_pet = Pet.new(
    shelter: Shelter.create!(name: 'Test Shelter'),
    name: 'Test Pet',
    species: 'Dog',
    breed: 'Labrador',
    age: 2,
    sex: 'Male',
    size: 'Medium',
    description: 'A friendly test pet',
    adoption_status: 'available',
    image_url: image_url
  )
  @image_test_pet.valid?
end

Then('the image URL should be valid') do
  expect(@image_test_pet.errors[:image_url]).to be_empty
end

Then('the image URL should be invalid') do
  expect(@image_test_pet.errors[:image_url]).to be_present
end

Given('I am signed in as staff at {string}') do |shelter_name|
  shelter = Shelter.find_by!(name: shelter_name)
  password = 'testpassword'
  user = User.create!(
    name: 'Test Staff',
    email: "staff-#{SecureRandom.hex(4)}@example.com",
    password: password,
    role: 'shelter_staff',
    shelter: shelter
  )

  visit login_path
  fill_in 'Email', with: user.email
  fill_in 'Password', with: password
  click_button 'Login'
end

Given('a pet named {string} belongs to shelter {string}') do |pet_name, shelter_name|
  shelter = Shelter.find_by!(name: shelter_name)
  Pet.create!(
    shelter: shelter,
    name: pet_name,
    species: 'Dog',
    breed: 'Labrador',
    age: 2,
    sex: 'Male',
    size: 'Medium',
    description: 'A friendly test pet',
    adoption_status: 'available'
  )
end

When('I open the new pet listing form') do
  visit new_pet_path
end

When('I enter a pet named {string} with species {string} and status {string}') do |name, species, status|
  fill_in 'Name', with: name
  fill_in 'Species', with: species
  select status, from: 'Adoption status'
end

When('I submit the pet listing') do
  click_button 'Create Pet'
end

When('I submit a pet listing without a name') do
  fill_in 'Name', with: ''
  fill_in 'Species', with: 'Dog'
  select 'available', from: 'Adoption status'
  click_button 'Create Pet'
end

When('I open the edit form for {string}') do |pet_name|
  pet = Pet.find_by!(name: pet_name)
  visit edit_pet_path(pet)
end

When('I change the pet name to {string}') do |new_name|
  fill_in 'Name', with: new_name
end

When('I save the pet listing') do
  click_button 'Update Pet'
end

World(ActiveJob::TestHelper)

Given('I am signed in as an adopter') do
  password = 'testingpass'
  @adopter = User.create!(
    name: 'Test Adopter',
    email: 'testtest@testers.com',
    password: password,
    role: 'adopter'
  )

  visit login_path
  fill_in 'Email', with: @adopter.email
  fill_in 'Password', with: password
  click_button 'Login'
end

When('I favorite the pet') do
  @pet = Pet.find_by!(name: 'Test Pet')
  visit pet_path(@pet)
  click_button 'Add to favorites'
end

When('the pet status changes to {string}') do |status|
  ActionMailer::Base.deliveries.clear

  perform_enqueued_jobs do
    @pet.update!(adoption_status: status)
  end
end

Then('I receive an adoption status email') do
  email = ActionMailer::Base.deliveries.find do |message|
    Array(message.to).include?(@adopter.email)
  end

  expect(email).not_to be_nil
  expect(email.subject).to include(@pet.name)
end
