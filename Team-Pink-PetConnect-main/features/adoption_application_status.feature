Feature: Update Adoption Application Status
  Shelter employees can update application status but regular users cannot

  Background:
    Given an adoption application exists for "Test Pet" with status "Submitted"

  Scenario: Employee rejects an application
    Given I am signed in as an employee
    When I update the application's status to "Denied"
    Then the application's status should be "Denied"

  Scenario: Employee accepts an application
    Given I am signed in as an employee
    When I update the application's status to "Approved"
    Then the application's status should be "Approved"

  Scenario: Employee submits an unsupported status
    Given I am signed in as an employee
    When I update the application's status to "not-a-status"
    Then the application's status should be "Under Review"
    And I should see "Unable to update application"

  Scenario: Regular users cannot update an application
    Given I am signed in as a regular user
    When I update the application's status to "Denied"
    Then I should be told that I am not authorized
    And the application's status should be "Submitted"

  Scenario: Employee views applications from their shelter without a status filter
    Given I am signed in as an employee
    And another application for this shelter has pet "Accepted Pet" with status "Approved"
    And an application for another shelter has pet "Outside Pet" with status "Approved"
    When I visit the adoption applications page
    Then I should see "Test Pet"
    And I should see "Accepted Pet"
    And I should not see "Outside Pet"

  Scenario: Employee filters applications by status within their shelter
    Given I am signed in as an employee
    And another application for this shelter has pet "Accepted Pet" with status "Approved"
    And an application for another shelter has pet "Outside Pet" with status "Approved"
    When I filter the adoption applications by status "Approved"
    Then I should see "Accepted Pet"
    And I should not see "Test Pet"
    And I should not see "Outside Pet"

  Scenario: Staff without an assigned shelter cannot view applications
    Given I am signed in as a shelter staff without an assigned shelter
    When I visit the adoption applications page
    Then I should see "You are not authorized to access this page"
    And I should be told that I am not authorized
