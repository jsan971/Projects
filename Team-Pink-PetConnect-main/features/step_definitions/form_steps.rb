# frozen_string_literal: true

# Shared Capybara steps for interacting with application forms.

When('I fill in {string} with {string}') do |field, value|
  fill_in field, with: value
end

When('I press {string}') do |button|
  click_button button
end

When('I select {string} from {string}') do |option, field|
  select option, from: field
end

When('I click {string}') do |link_text|
  click_link link_text
end
