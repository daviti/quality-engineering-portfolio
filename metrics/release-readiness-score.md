# Release Readiness Score

A single number, 0–100, that answers "how risky is this release?" — built and
running in [Release Risk Agent](https://github.com/daviti/release-risk-agent).
This doc explains the *thinking* behind the score; see the
[case study](../case-studies/release-risk-agent.md) for the working tool.

## The core idea

Most teams answer "are we safe to ship" with a feeling. Feelings don't
transfer between people, don't show their work, and can't be reviewed after an
incident to ask "why did we think this was fine?" A score makes the reasoning
explicit, comparable across releases, and auditable later.

## What goes into the score

| Signal | What it captures | Why it matters |
|---|---|---|
| **Critical files touched** | Pattern matches against auth, billing, RBAC, database, API, and config paths | Not all code is equal — a typo in a footer link and a typo in a payment handler are not the same risk |
| **Coverage delta** | Did test coverage move, and in which direction, on the changed areas | A drop in coverage on the exact code being changed is a much stronger signal than overall project coverage |
| **Historical flakiness** | Failure-rate history of the specific areas this diff touches | An area with a 15% flake rate makes "tests are green" mean less than it would elsewhere |
| **Defect history** | Past P0/P1 defects recorded against the same files or areas | The single best predictor of "will this area cause problems again" is "has it before" |
| **Change size & spread** | Lines changed, file count, number of domains touched | A 500-line change across five domains is categorically different from a 20-line change in one |

## How the pieces combine

A **deterministic baseline** computes a score from the weighted signals above —
this is the part that runs with zero dependencies and zero API key, so the
score always exists even without AI. A **Claude Haiku agent** then
independently inspects the same signals through real tool calls, reasons across
them, and produces its own score plus a plain-English explanation.

**The two scores are averaged** — deliberately. This is the single most
important design decision in the whole system: it means neither a
deterministic blind spot ("the rules didn't anticipate this kind of change")
nor an AI hallucination ("the model became overconfident about a pattern that
isn't really there") can unilaterally decide the verdict.

## What comes out

- A score (0–100) and a confidence percentage
- A three-tier action: **PROCEED** (ship it) / **REVIEW** (human eyes first) /
  **BLOCK** (do not ship)
- A per-signal breakdown showing exactly where the points came from — turning
  "64/100" into "+23 critical files (auth, billing), +12 coverage drop, +12
  historical flakiness, +14 defect history, +3 change size"
- Specific spec recommendations (required / suggested / optional), not generic
  "test more" advice
- Exit codes that map directly onto the three-tier action, so the score gates
  a CI pipeline with no glue code

## Why a breakdown matters more than the number

"64/100" on its own is just a different shape of guess. "64/100, and here's
exactly which five things added up to it" is something a release manager can
push back on, agree with, or use to decide *what to check before merging* — the
breakdown is what turns a score into a tool people actually use rather than a
gate they route around.
