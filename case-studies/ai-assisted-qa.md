# AI-Assisted QA Workflows

## Problem

Two of the most time-consuming parts of QA work aren't writing tests — they're
*triage* and *coverage planning*, and both are repetitive enough to be ripe for
AI assistance:

- **Triage**: every CI failure costs an engineer 30–90 minutes of the same
  manual loop — open the job, scroll 5,000 lines of logs, figure out what broke
  and why, decide who owns it, decide if it blocks the release, then write it
  all up for the team. At 500 jobs/day with a 5% failure rate, that's 25+
  engineer-hours a week spent before anyone fixes a single bug.
- **Coverage planning**: a developer changes auth logic and isn't sure what
  tests need updating; a QA engineer spends 30–60 minutes per PR tracing what
  *should* be tested. Gaps get found in regression cycles — or in production.

## Solution

I built two agents that target these problems directly, both following the same
design principle: **a deterministic engine is the source of truth, AI is an
additive layer, and a human reviews the output before anything ships.**

**[AI Failure Triage Agent (QIA)](https://github.com/daviti/AI-Failure-Triage-Agent)**
takes a CI log (and optionally a failure screenshot) and returns, in seconds: a
one-sentence failure summary, root cause analysis quoting exact log lines,
classification into one of eight categories (flaky test, environment,
compilation error, timeout, etc.), severity, predicted owner, similar known
patterns, a release-risk verdict, and a confidence score — as a formatted CLI
report or as JSON for pipeline consumption.

**[AI Test Generator](https://github.com/daviti/AI-Test-Generator)** reads a git
diff, parses the changed files, maps them to product areas via pattern matching,
scores the PR's risk (Low/Medium/High/Critical), and emits a prioritized list of
recommended test cases (P0/P1/P2) — including ready-to-paste Playwright
skeletons. The recommendation engine is rule-based by default; AI suggestions
are an optional, clearly-separated layer on top.

## Technologies

Claude Opus (triage reasoning + vision analysis of failure screenshots), Claude
Haiku (lightweight suggestion layer), Python 3.12 + `uv`, TypeScript, git diff
parsing, JSON/Markdown report generation, CI-pipeline-friendly CLI design.

## Impact

- Triage reports that previously took **30–90 minutes of manual log-reading**
  now return a structured root cause, severity, owner, and release-risk verdict
  in seconds — with the exact log lines quoted so an engineer can verify the
  reasoning instead of trusting it blindly.
- Vision analysis closes a real gap: UI-automation failures where the log alone
  doesn't show what was on screen at the moment of the crash.
- Test-recommendation turns coverage planning from **reactive** ("we found the
  gap during regression") to **proactive** ("the PR can't merge without these
  3 P0 cases being addressed").
- Both tools emit JSON, which is what makes them pipeline-ready rather than
  "a chatbot you paste logs into" — they're designed to be a CI step, not a
  side conversation.

## Lessons Learned

- **Confidence scores are not optional.** An AI verdict without a stated
  confidence level invites engineers to either over-trust or ignore it
  entirely. Stating "91% confident, here's the log line that supports it" gives
  reviewers something to actually evaluate.
- **Showing your work beats being right.** Quoting the exact failing log line
  next to the root-cause explanation matters more than the explanation's
  polish — it's what lets a skeptical engineer verify the answer in five
  seconds instead of re-doing the analysis themselves.
- **Categorize before you diagnose.** Forcing every failure into one of eight
  fixed categories (rather than free-form description) made the output
  scannable, comparable across incidents, and useful as a long-term dataset —
  not just a one-off explanation.
