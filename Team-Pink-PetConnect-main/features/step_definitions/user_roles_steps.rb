# frozen_string_literal: true

# Author: Jacob Sanchez
# Step definitions for user roles, authentication, and admin shelter assignment features.
# These steps use Capybara methods to simulate browser interactions.

Given('the following shelters exist:') do |table|
  table.hashes.each do |row|
    shelter = Shelter.find_or_initialize_by(name: row['name'])
    shelter.update!(address: row['address'], phone: row['phone'], email: row['email'])
  end
end

Given('the following users exist:') do |table|
  table.hashes.each do |row|
    shelter = row['shelter'].present? ? Shelter.find_by!(name: row['shelter']) : nil
    user = User.find_or_initialize_by(email: row['email'])
    user.update!(
      name: row['name'],
      password: row['password'],
      password_confirmation: row['password'],
      role: row['role'],
      shelter: shelter
    )
    user.shelters << shelter if shelter && user.adopter? && user.shelters.exclude?(shelter)
  end
end

When('I visit the registration page') do
  visit register_path
end

When('I visit the login page') do
  visit login_path
end

Given('I am logged in as {string} with password {string}') do |email, password|
  visit login_path
  fill_in 'Email', with: email
  fill_in 'Password', with: password
  click_button 'Login'
end

When('I visit the dashboard page') do
  visit dashboard_path
end

When('I visit the admin dashboard page') do
  visit admin_dashboard_path
end

When('I visit the new admin user page') do
  visit new_admin_user_path
end

Then('I should see {string}') do |content|
  expect(page).to have_content(content)
end

Then('I should be redirected to the admin dashboard') do
  expect(current_path).to eq(admin_dashboard_path)
end

Then('I should be redirected to the home page') do
  expect(current_path).to eq(root_path)
end

Then('the user {string} should have the role {string}') do |email, expected_role|
  user = User.find_by(email: email)
  expect(user).not_to be_nil
  expect(user.role).to eq(expected_role)
end

Then('the user {string} should have the role {string} and shelter {string}') do |email, expected_role, shelter_name|
  user = User.find_by(email: email)
  expect(user).not_to be_nil
  expect(user.role).to eq(expected_role)
  expect(user.shelter).not_to be_nil
  expect(user.shelter.name).to eq(shelter_name)
end
