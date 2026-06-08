Feature: Subscription Management
  As a subscriber
  I want to upgrade, downgrade, and cancel my plan with predictable billing behavior
  So that I'm never surprised by a charge or a loss of access

  Background:
    Given I am signed in as a registered customer
    And I am on the "Subscription" page in account settings

  @smoke @critical
  Scenario: Upgrading from a free plan to a paid plan
    Given I am currently on the "Free" plan
    When I select the "Pro" plan
    And I complete payment with a valid payment method
    Then my account should immediately reflect "Pro" plan benefits
    And I should receive a receipt for the prorated charge
    And my next billing date should be set to one billing cycle from today

  @critical
  Scenario: Downgrading takes effect at the end of the current billing cycle
    Given I am currently on the "Pro" plan with 10 days remaining in my billing cycle
    When I select the "Free" plan as a downgrade
    Then I should see a notice that "Pro" benefits remain active until the cycle ends
    And my plan should automatically change to "Free" on the next billing date
    And I should not be charged again for the "Pro" plan

  @critical
  Scenario: Cancelling a subscription preserves access through the paid period
    Given I am currently on the "Pro" plan and have 10 days remaining in my billing cycle
    When I cancel my subscription
    Then I should see a confirmation that cancellation takes effect at the end of the cycle
    And I should retain "Pro" plan access for the remaining 10 days
    And I should not be billed again after the current cycle ends

  @regression
  Scenario Outline: Plan changes are billed with the correct proration
    Given I am currently on the "<current_plan>" plan with "<days_remaining>" days remaining in my cycle
    When I switch to the "<new_plan>" plan
    Then I should be charged a prorated amount of "<expected_charge>"
    And the proration calculation should be itemized in my billing history

    Examples:
      | current_plan | days_remaining | new_plan    | expected_charge |
      | Free         | 0              | Pro         | $0.00 (full cycle charged at next billing date) |
      | Pro          | 15             | Enterprise  | prorated difference for remaining 15 days        |

  @regression
  Scenario: Failed renewal payment triggers a grace period, not immediate loss of access
    Given my subscription is due to renew today
    And my payment method on file will be declined
    When the renewal payment is attempted
    Then I should be notified that the renewal payment failed
    And I should retain access during a grace period
    And I should be prompted to update my payment method before the grace period ends

  @regression
  Scenario: Reactivating a cancelled subscription before it lapses
    Given I cancelled my "Pro" subscription and I am still within the paid period
    When I choose to reactivate my subscription
    Then my plan should continue uninterrupted on "Pro"
    And future billing should resume on the original billing date
    And no duplicate charge should be issued for the current cycle
