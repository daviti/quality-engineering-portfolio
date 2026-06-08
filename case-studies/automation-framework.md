# Building a Cross-Platform Automation Framework

## Problem

Web QA at scale tends to fragment into duplicated effort: page objects rewritten
per suite, environment config scattered across `.env` files and CI secrets,
selectors that break the moment the UI ships a redesign, and test runs that take
so long engineers stop trusting (or running) them locally. I needed a framework
that could run the same suite against staging or production, locally or on a
device farm, across browsers and viewport sizes — without engineers needing to
know which runner they were touching that day.

## Solution

I built and maintained two complementary automation stacks that share the same
underlying conventions — Page Object Models, environment-driven configuration,
and a single source of truth for test accounts and credentials:

- **[PlaywrightTest](https://github.com/davidortiz/PlaywrightTest)** — a
  TypeScript + Playwright suite with fixtures that wire page objects and
  credentials together, separate smoke / E2E / forgot-password suites, and
  config that switches cleanly between local runs (Chromium / Firefox / WebKit /
  mobile emulation) and BrowserStack's remote grid.
- **[WdioSampleTest](https://github.com/daviti/WdioSampleTest)** — a
  WebdriverIO + Appium + Puppeteer framework covering both web and native mobile,
  with suite-level commands (`smoketest`, `endtoendtest`) that run identically
  whether the target is local, BrowserStack web, or BrowserStack App.

Both frameworks follow the same design rules: credentials live in `.env`
(git-ignored, replaced by GitHub Secrets in CI), suites are tagged so a single
flag picks smoke vs. full E2E vs. platform-specific runs, and Page Object Models
isolate selectors from test logic so a UI change means editing one file, not
twenty specs.

## Technologies

Playwright, WebdriverIO, Appium, Puppeteer, TypeScript, BrowserStack
(device farm + remote grid), GitHub Actions, GitHub Secrets, testmail.app
(disposable inboxes for forgot-password E2E flows), Husky + lint-staged + Prettier.

## Impact

- One suite, multiple targets: the same specs run locally, on CI, and against
  BrowserStack's real-device grid by changing a single environment variable —
  no fork-and-maintain-twice problem.
- Suite segmentation (smoke vs. E2E vs. platform-specific) let engineers run a
  5-minute smoke pass before pushing instead of waiting on the full suite.
- Centralizing credentials and account tiers (Free / Pro / Enterprise) in one
  config layer eliminated the "whose test account is this and why is it locked"
  class of flaky-test report.

## Lessons Learned

- **Convention beats configuration when the team is small.** The biggest
  maintenance win wasn't a clever abstraction — it was making every suite look
  the same, so anyone could read any spec and know where the selectors,
  credentials, and fixtures lived.
- **Cross-browser parity is a tax you pay once or many times.** Catching
  WebKit/Safari quirks in the framework layer (shadow-DOM helpers, wait
  utilities) meant individual specs never had to special-case a browser.
- **The framework is only as trustworthy as its flakiest suite.** A single
  consistently-flaky spec erodes trust in the whole run faster than ten missing
  tests do — which is part of what motivated the risk-based test selection work
  in [Smart Test Picker](release-validation.md).
