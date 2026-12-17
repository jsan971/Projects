# frozen_string_literal: true

module AdoptionApplicationFixtureHelpers
  def create_adoption_application(shelter:, pet_name:, applicant_name:, applicant_email:, status:)
    applicant = User.create!(
      shelter_id: shelter.id,
      name: applicant_name,
      email: applicant_email,
      password: 'test-password',
      role: 'adopter'
    )
    pet = Pet.create!(
      shelter: shelter,
      name: pet_name,
      species: 'Dog',
      breed: 'Labrador',
      age: 2,
      sex: 'Male',
      size: 'Medium',
      description: 'Test pet',
      adoption_status: 'available'
    )

    AdoptionApplication.create!(
      user: applicant,
      pet: pet,
      status: status,
      housing_type: 'House',
      household_description: 'Test household',
      previous_pet_experience: 'Previously owned dogs'
    )
  end
end
World(AdoptionApplicationFixtureHelpers)

Given('an adoption application exists for {string} with status {string}') do |pet_name, status|
  shelter = Shelter.create!(name: 'Test Shelter')
  @application = create_adoption_application(
    shelter: shelter,
    pet_name: pet_name,
    applicant_name: 'Test Applicant',
    applicant_email: 'applicant@test.com',
    status: status
  )
end

Given('another application for this shelter has pet {string} with status {string}') do |pet_name, status|
  @same_shelter_application = create_adoption_application(
    shelter: @application.pet.shelter,
    pet_name: pet_name,
    applicant_name: 'Same Shelter Applicant',
    applicant_email: 'same-shelter-applicant@test.com',
    status: status
  )
end

Given('an application for another shelter has pet {string} with status {string}') do |pet_name, status|
  shelter = Shelter.create!(name: 'Other Shelter')
  @other_shelter_application = create_adoption_application(
    shelter: shelter,
    pet_name: pet_name,
    applicant_name: 'Other Shelter Applicant',
    applicant_email: 'other-shelter-applicant@test.com',
    status: status
  )
end

Given('I am signed in as an employee') do
  shelter = @application.pet.shelter
  employee = User.find_or_create_by!(email: 'dashboard-employee@test.com') do |user|
    user.shelter_id = shelter.id
    user.name = 'Dashboard Employee'
    user.password = 'test-password'
    user.role = 'shelter_staff'
  end

  page.driver.submit(:post, login_path, { email: employee.email, password: 'test-password' })
end

Given('I am signed in as a shelter staff without an assigned shelter') do
  password = 'password123'
  staff = User.create!(
    name: 'Unassigned Staff',
    email: 'unassigned@test.com',
    password: password,
    role: 'shelter_staff',
    shelter: @application.pet.shelter
  )

  page.driver.submit(:post, login_path, { email: staff.email, password: password })
  staff.update!(shelter: nil)
end

Given('I am signed in as a regular user') do
  page.driver.submit(
    :post,
    login_path,
    { email: @application.user.email, password: 'test-password' }
  )
end

When("I update the application's status to {string}") do |status|
  page.driver.submit(
    :patch,
    adoption_application_path(@application),
    { adoption_application: { status: status } }
  )
end

When('I visit the adoption applications page') do
  visit adoption_applications_path
end

When('I filter the adoption applications by status {string}') do |status|
  visit adoption_applications_path(status: status)
end

Then("the application's status should be {string}") do |status|
  expect(@application.reload.status).to eq(status)
end

Then('I should be told that I am not authorized') do
  expect(page).to have_current_path(root_path)
end
