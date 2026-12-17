# frozen_string_literal: true

# Author: Jacob Sanchez
# Step definitions for checking login screens, clean navigation links,
# role dashboards, and new user registration.

Given('these basic test users exist:') do |table|
  table.hashes.each do |row|
    shelter = row['shelter_name'].present? ? Shelter.find_or_create_by!(name: row['shelter_name']) : nil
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

When('I go to the home page') do
  visit root_path
end

When('I go to the main login page') do
  visit login_path
end

When('I go to the registration page') do
  visit register_path
end

When('I type {string} into the email box') do |email_value|
  fill_in 'Email', with: email_value
end

When('I type {string} into the password box') do |password_value|
  fill_in 'Password', with: password_value
end

When('I type {string} into the name box') do |name_value|
  fill_in 'Name', with: name_value
end

When('I type {string} into the password confirmation box') do |confirmation_value|
  fill_in 'Password Confirmation', with: confirmation_value
end

When('I press the {string} button') do |button_text|
  click_button button_text
end

When('I click the logout button') do
  # The default rack_test driver in Capybara needs a delete request for Rails Turbo logout links
  if page.driver.respond_to?(:submit)
    page.driver.submit :delete, logout_path, {}
  else
    click_link 'Logout'
  end
end

Then('I should see the link {string}') do |link_text|
  expect(page).to have_link(link_text)
end

Then('I should not see the link {string}') do |link_text|
  expect(page).to have_no_link(link_text)
end

Then('I should not see any role selection dropdown') do
  expect(page).to have_no_field('Account Role')
  expect(page).to have_no_css('select[name="user[role]"]')
end

Then('I should not see any shelter affiliation dropdown') do
  expect(page).to have_no_field('Shelter Affiliation')
  expect(page).to have_no_css('select[name="user[shelter_id]"]')
end
