# frozen_string_literal: true

# Author: Jacob Sanchez
# Step definitions for admin management and specific login portal features.

When('I visit the admin login page') do
  visit admin_login_path
end

When('I visit the shelter staff login page') do
  visit shelter_staff_login_path
end

When('I visit the adoptee login page') do
  visit adoptee_login_path
end

Given('I am logged in as admin {string} with password {string}') do |email, password|
  visit admin_login_path
  fill_in 'Email', with: email
  fill_in 'Password', with: password
  click_button 'Login'
end

# When('I click {string}') do |link_text|
#   click_link link_text
# end

When('I click {string} for user {string}') do |action, email|
  user = User.find_by!(email: email)
  within("#user-row-#{user.id}") do
    if %w[Delete Remove].include?(action)
      click_button action
    else
      click_link action
    end
  end
end

When('I check {string}') do |checkbox_label|
  check checkbox_label
end
