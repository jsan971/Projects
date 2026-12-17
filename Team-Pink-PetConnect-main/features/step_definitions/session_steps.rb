# frozen_string_literal: true

Given('a login account exists') do
  shelter = Shelter.create!(name: 'Login Test Shelter')
  User.create!(
    shelter_id: shelter.id,
    name: 'Login Test User',
    email: 'login-user@test.com',
    password: 'correct-password',
    role: 'adopter'
  )
end

When('I attempt to log in with {string} and {string}') do |email, password|
  page.driver.submit(:post, login_path, { email: email, password: password })
end

Then('I should see the login error') do
  expect(page).to have_content('Invalid email or password')
end
