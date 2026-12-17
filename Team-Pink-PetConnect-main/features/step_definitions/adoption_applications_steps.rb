# frozen_string_literal: true

Given('an available pet named {string} exists') do |name|
  shelter = Shelter.create!(name: 'Adoption Feature Shelter')

  Pet.create!(
    shelter: shelter,
    name: name,
    species: 'Dog',
    breed: 'Labrador',
    age: 2,
    sex: 'Male',
    size: 'Medium',
    description: 'A friendly dog looking for a home.',
    adoption_status: 'available'
  )
end

Given('an adopter account exists') do
  User.create!(
    name: 'Test Adopter',
    email: 'adoption-feature@example.com',
    password: 'TestPassword123!',
    password_confirmation: 'TestPassword123!',
    role: 'adopter'
  )
end

Given('I am logged in as the test adopter') do
  visit login_path
  fill_in 'Email', with: 'adoption-feature@example.com'
  fill_in 'Password', with: 'TestPassword123!'
  click_button 'Login'
end

When('I visit the details page for {string}') do |name|
  pet = Pet.find_by!(name: name)
  visit pet_path(pet)
end

# When('I click {string}') do |link_text|
#   click_link link_text
# end

Then('an adoption application for {string} should exist') do |name|
  pet = Pet.find_by!(name: name)
  adopter = User.find_by!(email: 'adoption-feature@example.com')

  application = AdoptionApplication.find_by(pet: pet, user: adopter)

  expect(application).not_to be_nil
  expect(application.status).to eq('Submitted')
end

When('I complete the adoption application form') do
  fill_in 'Housing Type', with: 'House'
  fill_in 'Household Description', with: 'A family household'
  fill_in 'Previous Pet Experience', with: 'Previously owned dogs'
  click_button 'Submit Application'
end

Then('my application for {string} should be submitted') do |name|
  pet = Pet.find_by!(name: name)
  adopter = User.find_by!(email: 'adoption-feature@example.com')

  application = AdoptionApplication.find_by!(pet: pet, user: adopter)

  expect(application.status).to eq('Submitted')
  expect(page).to have_content('Adoption application submitted successfully.')
end

When('I open the application form for {string}') do |name|
  pet = Pet.find_by!(name: name)
  visit new_adoption_application_path(pet_id: pet.id)
end

When('I submit an application without required information') do
  fill_in 'Housing Type', with: ''
  click_button 'Submit Application'
end

Then('the adoption application should not be saved') do
  adopter = User.find_by!(email: 'adoption-feature@example.com')

  expect(adopter.adoption_applications.count).to eq(0)
end

Given('{string} is no longer available') do |name|
  Pet.find_by!(name: name).update!(adoption_status: 'adopted')
end

When('I submit an application for {string}') do |name|
  pet = Pet.find_by!(name: name)

  page.driver.post(
    adoption_applications_path,
    {
      adoption_application: {
        pet_id: pet.id,
        housing_type: 'House',
        household_description: 'Family household',
        previous_pet_experience: 'Previously owned dogs'
      }
    }
  )
end

Given('I have submitted an application for {string}') do |name|
  pet = Pet.find_by!(name: name)
  adopter = User.find_by!(email: 'adoption-feature@example.com')

  AdoptionApplication.create!(
    user: adopter,
    pet: pet,
    housing_type: 'House',
    household_description: 'Family household',
    previous_pet_experience: 'Previously owned dogs'
  )
end

When('I visit my applications page') do
  visit adoption_applications_path
end

When('I open my application for {string}') do |name|
  pet = Pet.find_by!(name: name)
  adopter = User.find_by!(email: 'adoption-feature@example.com')
  application = AdoptionApplication.find_by!(pet: pet, user: adopter)

  visit adoption_application_path(application)
end

Given('another adopter has submitted an application for {string}') do |name|
  other_adopter = User.create!(
    name: 'Other Adopter',
    email: 'other-adopter-feature@example.com',
    password: 'TestPassword123!',
    role: 'adopter'
  )

  pet = Pet.find_by!(name: name)

  @other_application = AdoptionApplication.create!(
    user: other_adopter,
    pet: pet,
    housing_type: 'Apartment',
    household_description: 'Two adults',
    previous_pet_experience: 'Previously owned pets'
  )
end

When("I try to view the other adopter's application") do
  @access_error = nil

  begin
    visit adoption_application_path(@other_application)
  rescue ActiveRecord::RecordNotFound => e
    @access_error = e
  end
end

Then('access to the application should be denied') do
  expect(@access_error).to be_a(ActiveRecord::RecordNotFound)
end
