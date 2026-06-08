# Reducing Release Validation Time

## Problem

The default answer to "are we safe to ship" was "run everything" — every PR
triggered 200+ tests and sat in a roughly 3-hour CI queue. That's not actually
safe, it's just slow: engineers wait, context-switch to other work, lose the
thread, and under deadline pressure start merging before CI finishes anyway.
Meanwhile the suite kept growing, the queue kept getting longer, and nobody could
answer a simpler question first — *does this specific change even touch the areas
those 200 tests cover?*

## Solution

I built **[Smart Test Picker](https://github.com/daviti/smart-test-picker)**, a
CLI + GitHub Actions tool that ties test selection to *what actually changed*
instead of running the same fixed suite on every PR:

- A **deterministic engine** maps changed files to 13 product domains
  (Authentication, Billing, Permissions, Uploads, etc.), each with a risk weight,
  and selects the smoke + E2E specs that cover the triggered domains.
- An **AI fallback** (Claude Haiku) suggests a domain for any file that matches no
  existing rule, so coverage doesn't silently degrade as the codebase evolves.
- A **blast-radius safety net**: if a PR touches five or more domains, the tool
  stops trying to be clever and runs the full smoke suite — fewer tests is never
  the fallback, more tests is.
- A **`--since` flag** that aggregates test-selection data across a time window
  (e.g. `7d`, `2w`) to score how much risk has accumulated before cutting a
  release branch — turning "should we release now?" into a number instead of a
  guess.
- The **nightly run still executes the full suite**, so nothing is permanently
  skipped — the targeted run is a fast first signal, not a replacement for
  complete coverage.

## Technologies

TypeScript, Node.js, Claude Haiku (Anthropic API), GitHub Actions (matrix
parallelism across 3 workflows), git diff parsing, React (interactive web demo).

## Impact

- **Targeted runs**: a 2-file auth change selected 2 specs and finished in
  ~21 minutes versus an ~80-minute full run — a 74% reduction.
- **Blast-radius runs**: a 6-file, 5-domain change still finished in ~32 minutes
  (smoke only) versus ~80 minutes — 61% faster, while remaining conservative.
- **Net effect across normal PRs**: 10–30 tests selected instead of 200+, taking
  the typical CI wait from ~3 hours down to roughly 20–30 minutes — without
  reducing what eventually gets covered, since the nightly run still exercises
  everything.
- Gave release managers a **quantified accumulation signal** (`--since`) instead
  of "it feels like a lot changed this week."

## Lessons Learned

- **The fallback design matters more than the happy path.** A smart test
  selector that occasionally runs *too few* tests is worse than no selector at
  all — so every uncertain case (low confidence, wide blast radius, unmapped
  files) is designed to run *more*, never fewer.
- **Determinism first, AI second.** The rule-based engine works with zero API
  key and zero network dependency; AI only fills gaps the rules don't cover.
  That ordering is what makes the tool trustworthy enough to gate CI on.
- **A runtime number is more persuasive than an architecture diagram.** "21
  minutes instead of 80" convinced engineers to trust the tool faster than any
  explanation of how the domain mapping worked.
