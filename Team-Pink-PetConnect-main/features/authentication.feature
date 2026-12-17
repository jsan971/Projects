# Author: Jacob Sanchez
# Feature testing the clean login page, top navigation bar, and role dashboards

Feature: User Login and Navigation
  As a registered pet adopter, hardworking shelter worker, or site administrator
  I want to see simple Login and Register links and sign into my account
  So that I can view my personal dashboard without seeing confusing extra portal links

  Background:
    Given these basic test users exist:
      | name              | email                     | password  | role          | shelter_name       |
      | Jane Adopter      | jane@example.com          | secret123 | adopter       | Happy Paws Shelter |
      | Sarah Staff       | staff@example.com         | secret123 | shelter_staff | Happy Paws Shelter |
      | Sam Shelter Admin | shelter_admin@example.com | secret123 | shelter_admin | Happy Paws Shelter |
      | Jacob Admin       | admin@example.com         | secret123 | admin         |                    |

  Scenario: Visitor sees only Login and Register links on the home page
    When I go to the home page
    Then I should see the link "Login"
    And I should see the link "Register"
    And I should not see the link "Adoptee Login"
    And I should not see the link "Shelter Staff Login"
    And I should not see the link "Admin Login"

  Scenario: Visitor sees only the simple login form on the login page
    When I go to the main login page
    Then I should see "Login"
    And I should not see the link "Adoptee Login"
    And I should not see the link "Shelter Staff Login"
    And I should not see the link "Admin Login"

  Scenario: Regular adopter logs in successfully and sees their account dashboard
    When I go to the main login page
    And I type "jane@example.com" into the email box
    And I type "secret123" into the password box
    And I press the "Login" button
    Then I should see "Welcome to your account dashboard, Jane Adopter."
    And I should see "Logout"

  Scenario: Dedicated shelter worker logs in and sees their assigned shelter details
    When I go to the main login page
    And I type "staff@example.com" into the email box
    And I type "secret123" into the password box
    And I press the "Login" button
    Then I should see "Shelter Staff Dashboard"
    And I should see "Happy Paws Shelter"

  Scenario: Shelter staff logs in and creates, updates, and removes a shelter adopter for their assigned shelter
    When I go to the main login page
    And I type "staff@example.com" into the email box
    And I type "secret123" into the password box
    And I press the "Login" button
    When I click "Create Shelter Adopter"
    And I type "Staff Created Adopter" into the name box
    And I type "staff_adopter@happypaws.org" into the email box
    And I type "password123" into the password box
    And I type "password123" into the password confirmation box
    And I press the "Create Shelter Adopter" button
    Then I should see "Shelter adopter created successfully."
    And I should see "Staff Created Adopter"
    When I click "Change Password" for user "staff_adopter@happypaws.org"
    And I fill in "New Password" with "staffUpdatedPass123"
    And I fill in "Confirm Password" with "staffUpdatedPass123"
    And I press "Update User Password"
    Then I should see "Password updated successfully."
    When I click "Remove" for user "staff_adopter@happypaws.org"
    Then I should see "Adopter removed from shelter successfully."

  Scenario: Shelter admin logs in and creates a new shelter staff user and adopter for their assigned shelter
    When I go to the main login page
    And I type "shelter_admin@example.com" into the email box
    And I type "secret123" into the password box
    And I press the "Login" button
    Then I should see "Shelter Admin Dashboard"
    And I should see "Happy Paws Shelter"
    When I click "Create Shelter Staff"
    And I type "New Happy Worker" into the name box
    And I type "newworker@happypaws.org" into the email box
    And I type "password123" into the password box
    And I type "password123" into the password confirmation box
    And I press the "Create Shelter Staff" button
    Then I should see "Shelter staff user created successfully."
    And I should see "New Happy Worker"
    When I click "Create Shelter Adopter"
    And I type "Admin Created Adopter" into the name box
    And I type "admin_adopter@happypaws.org" into the email box
    And I type "password123" into the password box
    And I type "password123" into the password confirmation box
    And I press the "Create Shelter Staff" button
    Then I should see "Shelter adopter created successfully."
    And I should see "Admin Created Adopter"

  Scenario: Shelter admin manages passwords and removes or deletes shelter staff and associated adopters
    When I go to the main login page
    And I type "shelter_admin@example.com" into the email box
    And I type "secret123" into the password box
    And I press the "Login" button
    Then I should see "Shelter Staff"
    And I should see "Shelter Adopters"
    When I click "Change Password" for user "staff@example.com"
    And I fill in "New Password" with "updatedStaff123"
    And I fill in "Confirm Password" with "updatedStaff123"
    And I press "Update User Password"
    Then I should see "Password updated successfully."
    When I click "Change Password" for user "jane@example.com"
    And I fill in "New Password" with "updatedAdopter123"
    And I fill in "Confirm Password" with "updatedAdopter123"
    And I press "Update User Password"
    Then I should see "Password updated successfully."
    When I click "Remove" for user "jane@example.com"
    Then I should see "Adopter removed from shelter successfully."
    When I click "Delete" for user "staff@example.com"
    Then I should see "Shelter staff deleted successfully."

  Scenario: Site administrator logs in and gets redirected to the admin management dashboard
    When I go to the main login page
    And I type "admin@example.com" into the email box
    And I type "secret123" into the password box
    And I press the "Login" button
    Then I should see "Admin Management Dashboard"

  Scenario: Typing the wrong password shows a friendly warning message
    When I go to the main login page
    And I type "jane@example.com" into the email box
    And I type "wrongpassword" into the password box
    And I press the "Login" button
    Then I should see "Invalid email or password."

  Scenario: Logged-in user clicks logout and returns to the home page
    When I go to the main login page
    And I type "jane@example.com" into the email box
    And I type "secret123" into the password box
    And I press the "Login" button
    When I click the logout button
    Then I should see "Logged out successfully."
    And I should see "Login"
