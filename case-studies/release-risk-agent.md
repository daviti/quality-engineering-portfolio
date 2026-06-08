# Release Risk Agent

## Problem

Most teams ship without a consistent way to answer "how risky is this release?"
The honest options today are all bad:

- **Manual and subjective** — a senior engineer eyeballs the diff and makes a
  judgment call that doesn't transfer to anyone else and can't be audited later
- **All-or-nothing** — CI either runs everything (slow, expensive) or nothing
  (fast, blind)
- **Blind to history** — past defects and chronically-flaky areas in the
  *same files* are completely ignored by the diff in front of you
- **Too late** — risk gets discovered in production, not before merge

The result is the same in every flavor: teams either over-test every PR (burning
CI hours on changes that don't need it) or under-test the wrong ones (shipping
the regression that mattered).

## Solution

I built **[Release Risk Agent](https://github.com/daviti/release-risk-agent)**,
which scores a release 0–100 by combining four real signals and then having an
AI agent reason across them:

- **File sensitivity** — pattern matching against auth, billing, RBAC, database,
  API, and config paths
- **Coverage delta** — did test coverage move, and in which direction
- **Flake history** — which areas have a track record of non-deterministic
  failures
- **Defect history** — which files have shipped P0/P1 defects before

A **deterministic scorer** computes a baseline from these four signals. Then a
**Claude Haiku agent**, using five real tool calls (not a single prompt — a
multi-turn reasoning loop), inspects the same signals, cross-references them,
and produces a plain-English explanation alongside its own score. The **final
score averages the AI's judgment with the deterministic baseline** — specifically
to prevent a hallucinated block (or a hallucinated "all clear") from being the
final word. The output is a 0–100 score, a confidence percentage, a
three-tier action (PROCEED / REVIEW / BLOCK), a per-signal breakdown, and
specific spec recommendations tagged required / suggested / optional — not a
generic "run more tests."

## Technologies

TypeScript, Claude Haiku (multi-turn agent loop with tool use), git diff
parsing, coverage report diffing (Istanbul/JSON format), GitHub Actions
(exit-code-based gating: 0 / 1 / 2), React (live web demo), Markdown/JSON
report generation.

## Impact

- **A single command replaces a judgment call**: the included example — an auth
  session-expiry change plus a billing webhook-retry change, with a 5% coverage
  drop, a 15% historical flake rate in the auth area, and a past P1 defect in
  billing — produces `64/100 🟠 HIGH — REVIEW REQUIRED` with the full signal
  breakdown shown, in well under a minute.
- **CI-native by design**: exit codes map directly to PROCEED/REVIEW/BLOCK, so
  the score plugs into a GitHub Actions gate with no glue code.
- **Auditable, not a black box**: every run reports its full reasoning and tool
  call count, so a reviewer can see *why* the agent landed on its verdict — and
  challenge it if the reasoning doesn't hold up.
- **Works with zero API key**: the deterministic scorer runs standalone;
  the AI layer is additive, never a hard dependency for getting a number.

## Lessons Learned

- **Averaging beats trusting.** The decision to blend the AI's score with the
  deterministic baseline — rather than letting either one have final say — was
  the single highest-leverage design choice. It directly addresses the failure
  mode that makes engineering teams distrust "AI says ship it" tools: a
  one-off hallucination swinging the whole verdict.
- **A score without an explanation is just a different kind of guess.** The
  per-signal breakdown (`+23 critical files, +12 coverage drop, +12 flakiness…`)
  is what turns "64/100" from an opaque number into something a reviewer can
  argue with, refine, or trust.
- **Specific test recommendations land better than generic ones.** Telling a
  reviewer "run `e2e/authentication/smoke.spec.ts`" gets acted on; telling them
  "consider running more tests in risky areas" gets ignored.
