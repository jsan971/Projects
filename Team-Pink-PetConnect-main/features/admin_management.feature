# Author: Jacob Sanchez
# Feature testing specific login portals and comprehensive admin management capabilities.

Feature: Admin Management and Role Specific Login Portals
  As a system administrator
  I want specific login portals and full administrative control
  So that I can manage users, update passwords, and oversee shelters securely

  Background:
    Given the following shelters exist:
      | name                | address                    | phone        | email                         |
      | City Animal Shelter | 100 Rescue Way, Austin, TX | 512-555-0100 | contact@cityanimalshelter.org |
      | Hill Country Rescue | 200 Hill Rd, Austin, TX    | 512-555-0200 | info@hillcountryrescue.org    |
    And the following users exist:
      | name                | email                     | password       | role          | shelter             |
      | Jacob Sanchez       | jsan97@tamu.edu           | jsan97password | admin         |                     |
      | Fabiola Nino        | fl0werfabi@tamu.edu       | fl0werfabi     | admin         |                     |
      | Mario Bolivar Pando | mbolivar@tamu.edu         | mbolivar       | admin         |                     |
      | Sam Shelter Admin   | shelter_admin@example.com | secret123      | shelter_admin | City Animal Shelter |
      | Sarah Staff         | staff@example.com         | secret123      | shelter_staff | City Animal Shelter |
      | Jane Doe            | jane@example.com          | secret123      | adopter       |                     |

  Scenario: Admin logs in via specific Admin Login portal
    When I visit the admin login page
    Then I should see "Admin Login"
    When I fill in "Email" with "jsan97@tamu.edu"
    And I fill in "Password" with "jsan97password"
    And I press "Login"
    Then I should be redirected to the admin dashboard
    And I should see "Admin Management Dashboard"

  Scenario: Shelter Staff logs in via specific Shelter Staff Login portal
    When I visit the shelter staff login page
    Then I should see "Shelter Staff Login"
    When I fill in "Email" with "staff@example.com"
    And I fill in "Password" with "secret123"
    And I press "Login"
    Then I should see "Shelter Staff Dashboard"
    And I should see "City Animal Shelter"

  Scenario: Adoptee logs in via specific Adoptee Login portal
    When I visit the adoptee login page
    Then I should see "Adoptee Login"
    When I fill in "Email" with "jane@example.com"
    And I fill in "Password" with "secret123"
    And I press "Login"
    Then I should see "Welcome to your account dashboard, Jane Doe."

  Scenario: System overview separates users by role on admin dashboard
    Given I am logged in as admin "jsan97@tamu.edu" with password "jsan97password"
    When I visit the admin dashboard page
    Then I should see "Administrators"
    And I should see "Shelter Admins"
    And I should see "Shelter Staff"
    And I should see "Adopters"
    And I should see "City Animal Shelter"

  Scenario: Admin creates a new shelter
    Given I am logged in as admin "jsan97@tamu.edu" with password "jsan97password"
    When I visit the admin dashboard page
    And I click "Add Shelter"
    And I fill in "Name" with "Hill Country Sanctuary"
    And I fill in "Address" with "777 Hill St, Austin, TX"
    And I press "Create Shelter"
    Then I should see "Shelter created successfully."
    And I should see "Hill Country Sanctuary"

  Scenario: Admin changes their own password
    Given I am logged in as admin "jsan97@tamu.edu" with password "jsan97password"
    When I visit the admin dashboard page
    And I click "Change My Password"
    And I fill in "New Password" with "brandNewSecret99!"
    And I fill in "Confirm Password" with "brandNewSecret99!"
    And I press "Update Password"
    Then I should see "Password updated successfully."

  Scenario: Admin changes another user's password
    Given I am logged in as admin "jsan97@tamu.edu" with password "jsan97password"
    When I visit the admin dashboard page
    And I click "Change Password" for user "jane@example.com"
    And I fill in "New Password" with "updatedAdopter123"
    And I fill in "Confirm Password" with "updatedAdopter123"
    And I press "Update User Password"
    Then I should see "Password updated successfully."

  Scenario: Admin deletes a user and another admin
    Given I am logged in as admin "jsan97@tamu.edu" with password "jsan97password"
    When I visit the admin dashboard page
    And I click "Delete" for user "jane@example.com"
    Then I should see "User deleted successfully."
    When I click "Delete" for user "fl0werfabi@tamu.edu"
    Then I should see "User deleted successfully."

  Scenario: Admin adds and updates multiple associated shelters for an adopter
    Given I am logged in as admin "jsan97@tamu.edu" with password "jsan97password"
    When I visit the admin dashboard page
    And I click "Manage Shelters" for user "jane@example.com"
    And I check "City Animal Shelter"
    And I check "Hill Country Rescue"
    And I press "Update Shelters"
    Then I should see "Adopter shelters updated successfully."
    And I should see "City Animal Shelter, Hill Country Rescue"
