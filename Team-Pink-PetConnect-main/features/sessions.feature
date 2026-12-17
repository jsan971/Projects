Feature: Login
  Visitors receive an error when their credentials are invalid

  Scenario: Email is not registered
    When I attempt to log in with "missing-user@test.com" and "password123"
    And I should see the login error

  Scenario: Password is incorrect
    Given a login account exists
    When I attempt to log in with "login-user@test.com" and "wrong-password"
    And I should see the login error
