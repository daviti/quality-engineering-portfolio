# How I Think About Quality Metrics

Coverage percentage is the metric every team tracks and the one I trust least on
its own — it tells you how much code *executes* during a test run, not whether
the test would catch a real regression, how long the run takes, or whether
anyone trusts the result enough to act on it. The metrics below are the ones
that, in my experience, actually predict whether a release will go well.

## The metrics that matter

**1. Release validation time**
How long does it take from "code is ready" to "we know it's safe to ship"? This
is the metric [Smart Test Picker](../case-studies/release-validation.md) was
built to move — from a ~3-hour full-suite queue to ~20–30 minutes for a typical
PR, by running what the diff actually put at risk instead of everything, every
time.

**2. Mean time to triage (MTTT)**
When a test fails, how long until someone knows *what* broke, *why*, and
*whether it blocks the release*? This was running 30–90 minutes per incident
before [AI Failure Triage Agent](../case-studies/ai-assisted-qa.md) — multiplied
by every CI failure, every day. MTTT is a better leading indicator of team
velocity than almost anything else, because it's the metric that determines how
much of an engineer's day gets eaten by other people's broken builds.

**3. Escaped-defect rate by area**
Not "how many bugs," but "which product areas keep producing bugs that make it
to production despite test coverage existing." This is exactly the signal the
[Release Risk Agent](../case-studies/release-risk-agent.md) folds into its
scoring — a file with a P1 defect history six months ago is still more
dangerous to touch today than one with a clean record.

**4. Flake rate by suite / area**
A test that fails 15% of the time for reasons unrelated to the code under test
isn't adding confidence — it's *spending* trust every time someone has to
decide "is this real or is this just flaky again." Tracking flake rate by area
(not just suite-wide) is what lets a risk model treat "auth tests are flaky" as
a real signal instead of background noise.

**5. CI runtime distribution, not CI runtime average**
The average hides the problem. What matters is: how often does CI take so long
that engineers stop waiting for it? That's the number that tells you whether
your test suite is actually gating releases or just running in the background
while people merge anyway.

## Why these, and not others

Every metric here answers a version of the same question: *does this number
change what someone does next?* "92% coverage" doesn't change anyone's
behavior. "This release scores 64/100 and auth has a 15% flake rate" does —
it tells a specific person to look at a specific thing before they ship.

See [Release Readiness Score](release-readiness-score.md) for how these signals
combine into a single number a release manager can act on.
