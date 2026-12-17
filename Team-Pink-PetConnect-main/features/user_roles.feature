# Author: Jacob Sanchez
# Feature testing user roles, registration defaults, dashboard access, and admin management.

Feature: User Roles and Authentication System
  As a user of PetConnect
  I want a secure, role-based authentication system
  So that adopters, shelter staff, and admins access only their appropriate dashboards and features

  Background:
    Given the following shelters exist:
      | name                | address                    | phone        | email                         |
      | City Animal Shelter | 100 Rescue Way, Austin, TX | 512-555-0100 | contact@cityanimalshelter.org |
    And the following users exist:
      | name          | email             | password   | role          | shelter             |
      | Jane Doe      | jane@example.com  | secret123  | adopter       |                     |
      | Sarah Staff   | staff@example.com | secret123  | shelter_staff | City Animal Shelter |
      | Jacob Sanchez | jsan97@tamu.edu   | jsan97password     | admin         |                     |

  Scenario: Public registration creates an adopter account
    When I visit the registration page
    And I fill in "Name" with "Bob Adopter"
    And I fill in "Email" with "bob@example.com"
    And I fill in "Password" with "password123"
    And I fill in "Password Confirmation" with "password123"
    And I press "Register"
    Then I should see "Account created successfully."
    And the user "bob@example.com" should have the role "adopter"

  Scenario: User logs in using the renamed login view
    When I visit the login page
    And I fill in "Email" with "jane@example.com"
    And I fill in "Password" with "secret123"
    And I press "Login"
    Then I should see "Logged in successfully."
    And I should see "Welcome, Jane Doe!"

  Scenario: Adopter accesses the regular user dashboard
    Given I am logged in as "jane@example.com" with password "secret123"
    When I visit the dashboard page
    Then I should see "Welcome to your account dashboard, Jane Doe."

  Scenario: Shelter staff sees their assigned shelter details on dashboard
    Given I am logged in as "staff@example.com" with password "secret123"
    When I visit the dashboard page
    Then I should see "Shelter Staff Dashboard"
    And I should see "City Animal Shelter"
    And I should see "100 Rescue Way, Austin, TX"

  Scenario: Admin user accesses management dashboard
    Given I am logged in as "jsan97@tamu.edu" with password "jsan97password"
    When I visit the dashboard page
    Then I should be redirected to the admin dashboard
    And I should see "Admin Management Dashboard"

  Scenario: Non-admin is denied access to admin interface
    Given I am logged in as "jane@example.com" with password "secret123"
    When I visit the admin dashboard page
    Then I should be redirected to the home page
    And I should see "Access denied. Admins only."

  Scenario: Admin creates a shelter staff user and assigns them to a shelter
    Given I am logged in as "jsan97@tamu.edu" with password "jsan97password"
    When I visit the new admin user page
    And I fill in "Name" with "Marcus Staff"
    And I fill in "Email" with "marcus@shelter.org"
    And I fill in "Password" with "password123"
    And I fill in "Password Confirmation" with "password123"
    And I select "Shelter Staff" from "Role"
    And I select "City Animal Shelter" from "Assigned Shelter"
    And I press "Create User"
    Then I should see "User created successfully."
    And the user "marcus@shelter.org" should have the role "shelter_staff" and shelter "City Animal Shelter"
