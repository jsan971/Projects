# frozen_string_literal: true

Given('I am an Employee') do
  shelter = Shelter.find_or_create_by!(name: 'Test Shelter')
  employee = User.find_or_create_by!(email: 'dashboard-employee@test.com') do |user|
    user.shelter_id = shelter.id
    user.name = 'Dashboard Employee'
    user.password = 'password123'
    user.role = 'shelter_staff'
  end

  page.driver.submit(:post, login_path, { email: employee.email, password: 'password123' })
end

Given('I am a user') do
  shelter = Shelter.find_or_create_by!(name: 'Test Shelter')
  user = User.find_or_create_by!(email: 'dashboard-user@test.com') do |record|
    record.shelter_id = shelter.id
    record.name = 'Dashboard User'
    record.password = 'password123'
    record.role = 'adopter'
  end

  page.driver.submit(:post, login_path, { email: user.email, password: 'password123' })
end

When('I visit the application dashboard') do
  visit shelter_dashboard_path
end

When('I visit the dashboard') do
  visit shelter_dashboard_path
end

And('there are no adoption applications') do
  AdoptionApplication.delete_all
end

Then('I should be on the home page') do
  expect(page).to have_current_path(root_path)
end

Then('I should be on the employee dashboard') do
  expect(page).to have_current_path(shelter_dashboard_path)
end

Then('I should be on the login page') do
  expect(page).to have_current_path(login_path)
end
