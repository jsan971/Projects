Feature: Keep shelter data limited to that shelter
  Shelter staff can change pets and applications only for their own shelter

  Scenario: Staff cannot edit a pet at another shelter
    Given a pet named "Local Dog" is available at "Main Shelter"
    And a pet named "Other Dog" is available at "Other Shelter"
    And I am signed in as staff at "Main Shelter"
    When I try to rename "Other Dog" to "Stolen Dog"
    Then access to the pet is denied
    And the pet "Other Dog" still exists

  Scenario: Staff cannot remove a pet at another shelter
    Given a pet named "Local Dog" is available at "Main Shelter"
    And a pet named "Other Dog" is available at "Other Shelter"
    And I am signed in as staff at "Main Shelter"
    When I try to remove the pet "Other Dog"
    Then access to the pet is denied
    And the pet "Other Dog" still exists

  Scenario: Staff cannot view an application for another shelter
    Given a pet named "Local Dog" is available at "Main Shelter"
    And an application for "Far Dog" at "Other Shelter" includes "secret backyard chickens"
    And I am signed in as staff at "Main Shelter"
    When I try to view the other adopter's application
    Then access to the application should be denied
    And that application status is still "Submitted"

  Scenario: Staff cannot update an application for another shelter
    Given a pet named "Local Dog" is available at "Main Shelter"
    And an application for "Far Dog" at "Other Shelter" includes "secret backyard chickens"
    And I am signed in as staff at "Main Shelter"
    When I try to change that application status to "Approved"
    Then access to the application should be denied
    And that application status is still "Submitted"
