# Failure Analysis Agent

**Status:** Built and working — see [AI Failure Triage Agent](https://github.com/daviti/AI-Failure-Triage-Agent)
**Case study:** [AI-Assisted QA Workflows](../case-studies/ai-assisted-qa.md)

## What it's for

CI failure triage is the same manual loop, every time: open the job, read
thousands of lines of logs, work out what broke and why, decide who owns it and
whether it blocks the release, then explain it to the team. That loop costs an
engineer 30–90 minutes per incident — and at any real scale (hundreds of CI jobs
a day, even at a modest failure rate) it adds up to tens of engineer-hours a week
spent *before* anyone fixes anything.

## Input

- A CI failure log (raw text, piped or file-based)
- Optionally: a failure screenshot (for UI-automation failures where the log
  alone doesn't show what was on screen)
- Optionally: context — test name, PR number/description, recent related changes

## Output

A structured report containing:

| Field | Purpose |
|---|---|
| Failure summary | One sentence: what broke |
| Root cause | Analysis that quotes the exact log lines / stack trace it's based on |
| Category | One of 8 fixed categories — environment, flaky_test, assertion_failure, compilation_error, dependency, timeout, infrastructure, unknown |
| Severity | critical / high / medium / low |
| Affected component | The module, service, or screen |
| Flaky detection | Is this non-deterministic, or does it reproduce reliably |
| Suggested actions | Prioritized, concrete next steps |
| Predicted owner | Team or person most likely responsible |
| Similar patterns | Known failure signatures this resembles |
| Release risk | blocker / high / medium / low |
| Confidence score | 0–100%, so reviewers know how much to trust the verdict |

Available as a formatted CLI report (for humans) or JSON (for pipeline
consumption — e.g. auto-posting a PR comment or feeding the
[Release Risk Agent](release-risk-agent.md)).

## Why this design

- **Quoting the log line is non-negotiable.** An explanation a reviewer can't
  verify in five seconds is an explanation they'll either blindly trust or
  ignore — both are bad outcomes for a tool meant to save time, not create risk.
- **Fixed categories over free-form description.** Eight categories make output
  scannable, comparable across incidents over time, and useful as a dataset —
  e.g. "we've had 14 `flaky_test` triages in the auth suite this month" is an
  actionable signal a free-text summary can't produce.
- **Confidence is part of the answer, not a footnote.** "91% confident, root
  cause at line 142" gives a reviewer something to evaluate. A bare verdict
  doesn't.
- **Vision support closes a real blind spot.** Mobile/UI automation failures
  often can't be explained by the log alone — the agent needs to see what the
  screen actually looked like at the moment of failure.

## Where it fits in the system

This agent is the fast path between "something broke" and "a human knows what
to do about it." It's designed to feed both directions: backward into release
risk scoring (a spike in critical-category failures should raise a release's
risk score), and forward into ownership routing (predicted owner → auto-assign).
