# Smart Test Selection Agent

**Status:** Built and working — see [Smart Test Picker](https://github.com/daviti/smart-test-picker)
**Case study:** [Reducing Release Validation Time](../case-studies/release-validation.md)

## What it's for

Running the full suite on every PR is the default that feels safest and is
actually one of the most expensive habits a team can have: a 3-hour CI queue,
paid by every engineer, on every change — including the ones that touched a
single CSS file. This agent ties test selection to *what the diff actually put
at risk*, instead of running the same fixed set regardless of what changed.

## Input

- A git diff, or an explicit list of changed files (`CHANGED_FILES=...`)
- A diff base (`main`, `develop`, or any branch/ref)
- Optional: a time window (`--since 7d`) for aggregating risk across multiple PRs

## How it selects

1. **Domain mapping** — changed files are matched against 13 product domains
   (Authentication, Billing, Permissions, Uploads, Notifications, etc.), each
   carrying a risk weight (critical / high / medium)
2. **AI fallback** — files that match no existing rule are routed to Claude
   Haiku, which suggests a domain so coverage doesn't silently degrade as the
   codebase grows past the static rule set
3. **Strategy selection**:
   - **TARGETED** — narrow change, high confidence → run only the specs for the
     triggered domain(s)
   - **BLAST-RADIUS** — five or more domains touched → stop trying to be
     precise, run the full smoke suite (the safety net, never "run less")
4. **Nightly backstop** — regardless of what ran on the PR, the full suite runs
   nightly, so nothing is ever *permanently* skipped

## Output

- A test plan (smoke + E2E specs) with a strategy label and confidence score
- A runtime-savings comparison: full-suite estimate vs. this run vs. minutes
  saved
- JSON or Markdown output for CI consumption / PR comments
- With `--since`, an aggregated risk report across a time window — useful for
  deciding when a release branch is "too hot" to cut yet

## Why this design

- **The fallback is the feature.** Any selector that occasionally runs *too
  few* tests is worse than no selector — so every uncertain case (low
  confidence, wide blast radius, unmapped files) is designed to expand the run,
  never shrink it.
- **Determinism first, AI second.** The domain-mapping engine works with zero
  API key; AI only fills the gap where static rules can't keep up. That's what
  makes it trustworthy enough to gate CI on.
- **A runtime number sells the idea faster than an architecture diagram.**
  "21 minutes instead of 80" gets engineers to trust a new tool faster than any
  explanation of how the mapping works under the hood.
- **The nightly run is the trust mechanism.** Targeted runs only feel safe to
  rely on because everyone knows the full suite still runs every night — remove
  that, and the targeted run becomes a gamble instead of an optimization.

## Where it fits in the system

This agent answers "what should run." Combined with the
[Release Risk Agent](release-risk-agent.md) (which answers "is this safe to
ship") and the [Failure Analysis Agent](failure-analysis-agent.md) (which
answers "what just broke and why"), the three form a loop: select the right
tests → score the resulting release → triage anything that fails — each step
feeding signal to the next.
