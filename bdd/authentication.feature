Feature: Authentication
  As a user of the platform
  I want to securely sign in, sign out, and recover access to my account
  So that my data stays protected and I'm never permanently locked out

  Background:
    Given the application is available in the "staging" environment
    And I am on the sign-in page

  @smoke @critical
  Scenario: Successful sign-in with valid credentials
    When I enter a valid email and password
    And I submit the sign-in form
    Then I should be redirected to my dashboard
    And I should see my account name in the navigation bar

  @critical
  Scenario: Sign-in is rejected with an incorrect password
    When I enter a valid email and an incorrect password
    And I submit the sign-in form
    Then I should see an error message stating the credentials are invalid
    And I should remain on the sign-in page
    And no session token should be issued

  @critical
  Scenario Outline: Account lockout after repeated failed attempts
    When I attempt to sign in with an incorrect password "<attempts>" times
    Then I should see a message warning that my account will be temporarily locked
    And after the final attempt my account should be locked for "<lockout_minutes>" minutes

    Examples:
      | attempts | lockout_minutes |
      | 5        | 15              |

  @smoke
  Scenario: Sign-out ends the active session
    Given I am signed in as a registered user
    When I select "Sign out" from the account menu
    Then I should be returned to the sign-in page
    And revisiting the dashboard URL directly should redirect me back to sign-in

  @regression
  Scenario: Password reset request issues a reset email
    Given I am on the "Forgot password" page
    When I submit my registered email address
    Then I should see a confirmation that a reset link has been sent
    And a password-reset email should arrive at that address within 2 minutes
    And the reset link should expire after 30 minutes

  @regression
  Scenario: Single sign-on (SSO) sign-in completes the OAuth handshake
    Given my organization has SSO enabled
    When I choose "Sign in with SSO"
    And I complete authentication with the identity provider
    Then I should be redirected back to the application already signed in
    And my session should reflect the role assigned by the identity provider

  @regression @session
  Scenario: Session expires after the configured period of inactivity
    Given I am signed in and the session timeout is configured to 30 minutes
    When I remain inactive for longer than the session timeout
    And I then attempt to perform an authenticated action
    Then I should be signed out automatically
    And I should be prompted to sign in again before continuing
