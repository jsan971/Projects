Feature: Adoption application dashboard
    Employees can review adoption applications from the dashboard

Scenario: View a pending application
    Given an adoption application exists for "Test Pet" with status "Submitted"
    And I am signed in as an employee
    When I visit the dashboard
    Then I should see "Recent Adoption Applications"
    And I should see "Pending Adoption Applications"
    And I should see "Test Pet"

Scenario: Normal users cannot access dashboard
    Given I am a user
    When I visit the dashboard
    Then I should see 'You are not authorized to access this page'

Scenario: Dashboard has no adoption applications
    Given I am an Employee
    And there are no adoption applications
    When I visit the dashboard
    Then I should be on the employee dashboard
    And I should see "No applications found"

Scenario: Visitors who are not signed in cannot access the dashboard
    When I visit the dashboard
    Then I should be on the login page
    And I should see "Please log in to access this page"
    
Scenario: Employee sees an under-review application
    Given an adoption application exists for "Review Pet" with status "Under Review"
    And I am signed in as an employee
    When I visit the dashboard
    Then I should see "Under Review Applications"
    And I should see "Review Pet"

Scenario: Employee sees acepted and rejected applicaitons
    Given an adoption application exists for "Approved Pet" with status "Approved"
    And another application for this shelter has pet "Denied Pet" with status "Denied"
    And I am signed in as an employee
    When I visit the dashboard
    Then I should see "Accepted Applications"
    And I should see "Approved Pet"
    And I should see "Rejected Applications"
    And I should see "Denied Pet"