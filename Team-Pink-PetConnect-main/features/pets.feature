Feature: Browse pets
  Visitors can browse pets without an account

  Background: 
    Given a pet named "Test Pet" is available at "Main Shelter"

  Scenario: Browse the pets page
    When I visit the pets page
    Then I should see 'Test Pet'
    And I should see 'Dog'

  Scenario: Reject unsupported image URL
    When I validate a pet with image URL 'ftp://test.com/test_pet.jpg'
    Then the image URL should be invalid

  Scenario: Accept a valid image URL
    When I validate a pet with image URL "https://test.com/pet.jpg"
    Then the image URL should be valid

  Scenario: Shelter staff creates a pet listing
    Given I am signed in as staff at "Main Shelter"
    When I open the new pet listing form
    And I enter a pet named "AnnoyingPet" with species "Dog" and status "available"
    And I submit the pet listing
    Then I should see "AnnoyingPet"
  
  Scenario: Staff sees an error when required pet name is missing
    Given I am signed in as staff at "Main Shelter"
    When I open the new pet listing form
    And I submit a pet listing without a name
    Then I should see "Name can't be blank"

  Scenario: Staff see only their shelter's pets until they turn on all shelters
    Given a pet named "Faraway Pet" is available at "Other Shelter"
    And I am signed in as staff at "Main Shelter"
    When I visit the pets page
    Then I should see "Test Pet"
    And I should not see "Faraway Pet"
    When I click the all shelters toggle
    Then I should see "Faraway Pet"
    And I should see "Test Pet"

  Scenario: Adopters do not see the all shelters toggle
    Given I am signed in as an adopter
    When I visit the pets page
    Then I should not see "All shelters"

  Scenario: Staff opens pet listings from the dashboard
    Given I am signed in as staff at "Main Shelter"
    When I click "Manage Listings"
    Then I should see "Add New Pet"

  Scenario: Staff updates pet listing
    Given I am signed in as staff at "Main Shelter"
    When I open the edit form for "Test Pet"
    And I change the pet name to "Updated Test Pet"
    And I save the pet listing
    Then I should see "Updated Test Pet"

  Scenario: Adopter receives notification when favorited pet's status changes
    Given I am signed in as an adopter
    When I favorite the pet
    And the pet status changes to 'pending'
    Then I receive an adoption status email