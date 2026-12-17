Feature: Favorites from the adopter dashboard
  As a logged in adopter
  I want to open my favorites from the dashboard
  So that I can view pets I have saved

  Scenario: Open favorites from the dashboard
    Given I am signed in as an adopter
    When I visit the dashboard page
    And I click "View favorite pets"
    Then I should see "Your Favorite Pets"
    And I should see "Favorites"

  Scenario: No saved pets
    Given I am signed in as an adopter
    When I visit the dashboard page
    And I click "View favorite pets"
    Then I should see "You haven't favorited any pets yet. Start browsing and add your favorites!"
    And I should see the link "Browse Pets"
    