# Mobile Automation: From Selector-Hunting to Agentic Testing

## Problem

Native mobile automation has a brutal feedback loop: write a selector, run the
test, watch it fail, open the inspector, adjust, run again — repeat for hours.
It gets worse with modern app stacks. React Native and Jetpack Compose apps
frequently expose elements as `clickable=false` with no resource IDs, so
`By.text("Log in").click()` does nothing and gives no clue why. A full
login/logout flow could take a day to get right, and every UI refresh broke the
selectors all over again — meaning engineers spent more time *fixing* tests than
writing new ones or finding real bugs.

## Solution

I built **[AI Mobile Agent](https://github.com/daviti/AI-Mobile-Agent)**, which
flips the workflow: instead of writing a selector blind and hoping it matches,
the agent *reads the live screen* — the same way a QA engineer would — and then
acts on what it sees.

The agent runs a four-step loop:

1. **Inspect** — pulls the full accessibility tree from a real device over Appium
2. **Interact** — taps, swipes, types, and screenshots without a pre-written test
3. **Generate** — turns the live element tree + screenshot into a native test
   stub (Espresso/Kotlin or XCTest/Swift) using Claude
4. **Debug** — on failure, captures device state at the exact failure moment and
   suggests the fix

It's paired with a Playwright-based web suite (BrowserStack-ready) so the same
repo covers both the web and native layers of the product.

## Technologies

Claude (via MCP server exposing device tools), Appium, UIAutomator2, XCUITest /
WDA, Espresso (Kotlin), XCTest (Swift), Playwright, BrowserStack, TypeScript,
GitHub Actions.

## Impact

| Step | Traditional (Appium scripts) | Agentic (this approach) |
|---|---|---|
| Writing a new test step | 30–120 min of selector hunting | ~5 min (inspect → confirm → write) |
| Debugging a failing test | 20–60 min (reproduce, read logs, guess) | ~2 min (screenshot + inspect at failure point) |
| First working login/logout test | Days | ~90 min |
| Selector maintenance after a UI change | Manual re-inspection + rewrite | Re-run `inspect`, agent shows new attributes |
| Elements with `clickable=false` (RN apps) | Fails silently | Agent locates parent bounds, uses shell tap |

Confirmed end-to-end on a real device (Galaxy A53, Android 16): the
login/logout flow passes in ~38 seconds, and the agent's full pipeline runs in a
mock mode that needs no device at all — useful for demos and for engineers
without a device farm on hand.

## Lessons Learned

- **The bottleneck was never "can Appium do this" — it was "how fast can a human
  figure out what to tell Appium."** Closing that gap mattered more than any
  framework feature.
- **Black-box testing (no app source) is a feature, not a limitation.** Building
  on UIAutomator2/XCUITest instead of Espresso-with-source meant the same
  approach works on any app, including ones the QA team doesn't own the code for.
- **A 90-minute proof of concept is worth more than a polished deck.** Building
  a working login flow end-to-end — and being honest about how long it took —
  did more to convince a skeptical team that agentic testing was viable than any
  amount of explaining the theory.
