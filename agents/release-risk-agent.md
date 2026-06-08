# Release Risk Agent

**Status:** Built and working — see [Release-Risk-Agent](https://github.com/daviti/release-risk-agent)
**Case study:** [Release Risk Agent](../case-studies/release-risk-agent.md)

## What it's for

"Are we safe to ship this?" usually gets answered by gut feeling — a senior
engineer eyeballs the diff and makes a call that doesn't transfer to anyone else
and can't be reviewed later. This agent replaces that gut feeling with a
reproducible, explainable score.

## Input

- Git diff (or changed-file list) for the release/PR
- Coverage reports — before and after (Istanbul/JSON format)
- Test failure / flake history
- Defect history (past P0/P1 records by area or file)

## How it scores

A **deterministic engine** computes a baseline from four weighted signals:

| Signal | What it measures |
|---|---|
| Critical files touched | Pattern matches against auth, billing, RBAC, DB, API, config paths |
| Coverage delta | Did overall or area-specific coverage move, and which direction |
| Historical flakiness | Failure-rate history of the areas this diff touches |
| Defect history | Past P0/P1 defects recorded against the same files/areas |
| Change size | Lines changed, file count, spread across domains |

Then a **Claude Haiku agent** — using a real multi-turn tool-use loop, not a
single prompt — independently inspects the same signals, reasons across them,
and produces its own score plus a plain-English explanation. **The final score
averages the AI's judgment with the deterministic baseline**, specifically so a
single hallucinated verdict (in either direction) can't dominate the result.

## Output

- A 0–100 risk score with a confidence percentage
- A three-tier action: **PROCEED** / **REVIEW** / **BLOCK**
- A per-signal breakdown showing exactly where the points came from
- Specific spec recommendations tagged required / suggested / optional
- Exit codes (0/1/2) that map directly onto the three-tier action — built to
  gate a GitHub Actions job with no glue code

## Why this design

- **Averaging, not delegating.** The single highest-leverage decision in this
  agent's design: never let the AI's score be the final word, and never let the
  deterministic baseline ignore real-world signal either. This is the
  difference between a tool teams trust and a tool they route around.
- **Per-signal breakdown over a bare number.** "64/100" is a guess dressed up
  as data. "64/100 — +23 critical files (auth, billing), +12 coverage drop,
  +12 historical flakiness" is something a reviewer can argue with, which is
  what makes them willing to act on it.
- **Specific recommendations beat generic advice.** "Run `e2e/authentication/
  smoke.spec.ts`" gets actioned. "Consider testing risky areas more" gets
  ignored — it's the same failure mode that makes generic lint warnings
  invisible after a while.
- **No hard AI dependency.** The scorer runs and produces a usable result with
  zero API key. AI is additive — it makes the explanation richer, not the score
  possible.

## Where it fits in the system

This is the release-level rollup of everything else in this portfolio: it
consumes the *kind* of signal the [Failure Analysis Agent](failure-analysis-agent.md)
produces (release-risk classification per failure) and the *targeting* signal
the [Smart Test Selection Agent](smart-test-selection-agent.md) produces
(which domains are at risk), and turns it into the one number a release manager
actually needs before cutting a branch.
