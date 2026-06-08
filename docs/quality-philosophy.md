# Quality Philosophy

**Quality is a system property, not a test-writing activity.**

A team can have a large, well-maintained test suite and still ship with low
confidence — because the suite takes three hours to run, nobody trusts the flaky
20% of it, failures take an hour each to triage, and nobody can say *how risky*
this particular release is versus last week's. Conversely, a team with fewer tests
but tight feedback loops, fast triage, and a clear signal on release risk can move
faster and break less.

That reframing — from "how many tests do we have" to "how much confidence does our
system give us, how fast, and at what cost" — is the lens behind everything in this
repo.

## What that looks like in practice

**1. Tests should run in proportion to risk, not in proportion to fear.**
Running all 200+ specs on every PR feels safe but isn't free — it costs a 3-hour
queue, and that cost gets paid by *every* engineer on *every* PR, including the ones
that only touched a CSS file. [Smart Test Picker](../case-studies/automation-framework.md)
exists because "run everything" and "run nothing" are both bad defaults; the right
default is "run what this diff actually put at risk, and run everything nightly as
a backstop."

**2. Release confidence should be a number, not a feeling.**
"I think this one's fine" doesn't scale, doesn't transfer between people, and can't
be audited after the fact. The [Release Risk Agent](../case-studies/release-risk-agent.md)
exists to turn diff size, coverage delta, flake history, and defect history into a
0–100 score with a clear recommendation — so "should we ship this" has an answer
that's consistent and explainable.

**3. AI should amplify judgment, not replace it.**
Every agent in this portfolio follows the same pattern: a deterministic engine is
the source of truth, and AI is an *additive* layer that handles the ambiguous cases
a rule set can't cover — then a human reviews the output before anything ships or
merges. That's not a hedge; it's the only version of "AI in QA" that survives
contact with a real release process. A hallucinated test recommendation is a minor
annoyance. A hallucinated "safe to ship" is an incident.

**4. The fastest fix is the one a person never has to think about.**
Most of the time spent around quality isn't writing tests — it's *triage*: reading
5,000 lines of CI logs to figure out what broke, who owns it, and whether it blocks
the release. The [AI Failure Triage Agent](../case-studies/ai-assisted-qa.md) targets
that time directly, because cutting 45 minutes of triage to 2 minutes compounds
across every failure, every day, for the life of the project.

**5. Good automation is judged by what it prevents, not what it covers.**
Coverage percentage is a vanity metric if the suite is slow, flaky, or ignored.
The [metrics](../metrics/quality-metrics.md) I track are about outcomes — release
validation time, escaped-defect rate, mean time to triage — because those are the
numbers that actually tell you whether the system is working.

None of this replaces good engineering judgment. It's meant to give that judgment
better inputs, faster — so the people making the ship/no-ship call are working from
signal instead of guesswork.
