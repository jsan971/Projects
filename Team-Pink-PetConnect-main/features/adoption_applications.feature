Feature: Adoption Applications
  As an adopter
  I want to submit and track adoption applications
  So that I can request pets and monitor my applications

  Background:
    Given an available pet named "Buddy" exists
    And an adopter account exists
    And I am logged in as the test adopter

  Scenario: Successfully submit an adoption application
    When I visit the details page for "Buddy"
    And I click "Apply to Adopt"
    And I complete the adoption application form
    Then my application for "Buddy" should be submitted

  Scenario: Reject an application with missing required information
    When I open the application form for "Buddy"
    And I submit an application without required information
    Then the adoption application should not be saved

  Scenario: Reject an application for an unavailable pet
    Given "Buddy" is no longer available
    When I submit an application for "Buddy"
    Then the adoption application should not be saved

  Scenario: View my submitted applications
    Given I have submitted an application for "Buddy"
    When I visit my applications page
    Then I should see "Buddy"
    And I should see "Submitted"

  Scenario: View my application's current status
    Given I have submitted an application for "Buddy"
    When I open my application for "Buddy"
    Then I should see "Buddy"
    And I should see "Submitted"

  Scenario: Prevent access to another adopter's application
    Given another adopter has submitted an application for "Buddy"
    When I try to view the other adopter's application
    Then access to the application should be denied