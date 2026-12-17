# Author: Jacob Sanchez
# Feature testing the simple user registration form for brand new adopters

Feature: User Registration
  As a friendly pet lover visiting the site
  I want to register for a brand new adopter account
  So that I can start looking for adorable pets to adopt

  Scenario: New adopter registers with valid information
    When I go to the registration page
    And I type "Alex Adopter" into the name box
    And I type "alex@example.com" into the email box
    And I type "password123" into the password box
    And I type "password123" into the password confirmation box
    And I press the "Register" button
    Then I should see "Account created successfully."
    And I should see "Welcome to your account dashboard, Alex Adopter."

  Scenario: Registration page does not show staff role or shelter dropdowns
    When I go to the registration page
    Then I should not see any role selection dropdown
    And I should not see any shelter affiliation dropdown

  Scenario: Registration fails when the password confirmation does not match
    When I go to the registration page
    And I type "Alex Adopter" into the name box
    And I type "alex@example.com" into the email box
    And I type "password123" into the password box
    And I type "mismatched123" into the password confirmation box
    And I press the "Register" button
    Then I should see "Password confirmation doesn't match Password"
