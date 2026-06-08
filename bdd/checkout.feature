Feature: Checkout
  As a customer with items in my cart
  I want to complete a purchase quickly and with confidence
  So that I trust the platform with my payment information

  Background:
    Given I am signed in as a registered customer
    And my cart contains at least one purchasable item

  @smoke @critical
  Scenario: Successful checkout with a saved payment method
    Given I have a saved, valid payment method on file
    When I proceed to checkout
    And I confirm the order using my saved payment method
    Then I should see an order confirmation with an order number
    And I should receive an order confirmation email within 5 minutes
    And the item should no longer appear in my cart

  @critical
  Scenario: Checkout is blocked when payment is declined
    Given my payment method will be declined by the payment processor
    When I proceed to checkout
    And I confirm the order
    Then I should see a clear message that the payment was declined
    And my cart contents should remain unchanged
    And no order confirmation should be generated

  @critical
  Scenario Outline: Discount codes apply the correct adjustment at checkout
    Given my cart subtotal is "<subtotal>"
    When I apply the discount code "<code>" at checkout
    Then the order total should be reduced to "<expected_total>"
    And the applied discount should be itemized in the order summary

    Examples:
      | subtotal | code        | expected_total |
      | $100.00  | SAVE10      | $90.00         |
      | $50.00   | FREESHIP    | $50.00         |

  @regression
  Scenario: Expired discount code is rejected with an explanation
    Given my cart subtotal is "$75.00"
    When I apply the discount code "EXPIRED2025" at checkout
    Then I should see a message explaining that the code has expired
    And the order total should remain "$75.00"

  @regression
  Scenario: Adding a new payment method during checkout
    Given I have no saved payment methods on file
    When I proceed to checkout
    And I enter a valid new payment method
    And I choose to save it for future purchases
    And I confirm the order
    Then the order should complete successfully
    And the new payment method should appear in my account under saved payment methods

  @regression @inventory
  Scenario: Checkout reflects a last-minute change in item availability
    Given an item in my cart becomes out of stock after I start checkout
    When I attempt to confirm the order
    Then I should be notified that the item is no longer available
    And I should be able to remove the item and continue checkout with the remaining items
