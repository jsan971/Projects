# frozen_string_literal: true

When('I try to rename {string} to {string}') do |pet_name, new_name|
  pet = Pet.find_by!(name: pet_name)
  @access_error = nil

  begin
    page.driver.submit(:patch, pet_path(pet), { pet: { name: new_name } })
  rescue ActiveRecord::RecordNotFound => e
    @access_error = e
  end
end

When('I try to remove the pet {string}') do |pet_name|
  pet = Pet.find_by!(name: pet_name)
  @access_error = nil

  begin
    page.driver.delete(pet_path(pet))
  rescue ActiveRecord::RecordNotFound => e
    @access_error = e
  end
end

Then('access to the pet is denied') do
  expect(@access_error).to be_a(ActiveRecord::RecordNotFound)
end

Then('the pet {string} still exists') do |pet_name|
  expect(Pet.find_by(name: pet_name)).to be_present
end

Given('an application for {string} at {string} includes {string}') do |pet_name, shelter_name, note|
  shelter = Shelter.find_or_create_by!(name: shelter_name)
  pet = Pet.find_by(name: pet_name, shelter: shelter) || Pet.create!(
    shelter: shelter,
    name: pet_name,
    species: 'Dog',
    breed: 'Labrador',
    age: 3,
    sex: 'Female',
    size: 'Medium',
    description: 'A dog at another shelter.',
    adoption_status: 'available'
  )
  adopter = User.create!(
    name: 'Outside Adopter',
    email: "outside-#{SecureRandom.hex(4)}@example.com",
    password: 'TestPassword123!',
    role: 'adopter'
  )

  @other_application = AdoptionApplication.create!(
    user: adopter,
    pet: pet,
    housing_type: 'Apartment',
    household_description: note,
    previous_pet_experience: 'None'
  )
end

When('I try to change that application status to {string}') do |status|
  @access_error = nil

  begin
    page.driver.submit(
      :patch,
      adoption_application_path(@other_application),
      { adoption_application: { status: status } }
    )
  rescue ActiveRecord::RecordNotFound => e
    @access_error = e
  end
end

Then('that application status is still {string}') do |status|
  expect(@other_application.reload.status).to eq(status)
end
