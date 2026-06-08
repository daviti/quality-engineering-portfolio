# About Me

I'm David Ortiz — a Senior QA Automation Engineer based in Vancouver, WA, focused on agentic QA workflows: AI-assisted test selection, release risk analysis, and the
automation infrastructure that makes both possible.

My day-to-day has lived across the full quality stack — web automation (Playwright,
WebDriverIO), mobile automation (Appium, native iOS/Android), CI/CD pipelines
(GitHub Actions, BrowserStack device farms), and the release processes that decide
whether a build is safe to ship. That breadth is what pushed me toward the question
this portfolio is built around:

> What engineering problems can I solve by combining QA, automation, and AI —
> not just to write more tests, but to make releases faster and safer?

Over the last several months I've been building a set of working tools that answer
that question concretely:

- **[Smart Test Picker](https://github.com/daviti/smart-test-picker)** — turns "run
  all 200+ tests on every PR" into "run the 10–30 that actually matter," using
  risk-based domain mapping plus an AI fallback for anything unmapped.
- **[Release Risk Agent](https://github.com/daviti/release-risk-agent)** — scores a
  release 0–100 from git diff, coverage delta, flake history, and defect history,
  then has Claude reason across the signals to recommend proceed / review / block.
- **[AI Failure Triage Agent](https://github.com/daviti/AI-Failure-Triage-Agent)** —
  takes a CI failure log (and optionally a screenshot) and returns root cause,
  severity, owner, and release-risk classification in seconds instead of the
  30–90 minutes engineers usually spend per incident.
- **[AI Mobile Agent](https://github.com/daviti/AI-Mobile-Agent)** — an agentic
  approach to native mobile testing that reads a live device screen the way a QA
  engineer would, instead of requiring selectors to be written blind.
- **[AI Test Generator](https://github.com/daviti/AI-Test-Generator)** — reads a
  PR diff, maps it to impacted product areas, and recommends the test cases that
  should exist before the PR merges — closing coverage gaps proactively.

This repo is where I document how those pieces fit together: not as isolated demos,
but as a system for giving engineering teams confidence to ship.

**Find more:** [davidortizcaro.com](https://davidortizcaro.com) ·
[github.com/daviti](https://github.com/daviti)
