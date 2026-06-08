# Test Strategy Design

**"I wrote tests" is a junior-level sentence. "I decided what should and
shouldn't be tested — and why" is the senior one.** Anyone can add a spec to a
suite. Deciding *where the suite's effort should go*, and being able to defend
that allocation when someone asks "why don't we test X more," is a different
skill — and it's the one that actually determines whether a test suite is worth
its runtime cost.

*The frameworks below describe how I think about strategy design — drafted from
the product context in this repo (multi-platform, multi-tier SaaS product) and
worth correcting toward the specifics of how you'd actually frame your own
strategy decisions.*

## Smoke strategy: "what tells us the build isn't fundamentally broken?"

Smoke isn't a fixed list — it's an answer to a question that changes release to
release: *given what changed this time, what's the minimum set of checks that,
if green, means we can proceed to deeper validation with confidence?* That
usually means: can a user sign in, can they reach the core workflow, does the
thing that just changed actually load. Treating smoke as "the same 20 tests
every time" is how teams end up with a green smoke suite and a broken release.

## Regression strategy: weighted by blast radius, not by suite age

Not every regression risk is equal, and not every area deserves the same
ongoing investment. I weight regression coverage by **how often an area
changes, how sensitive it is (auth and billing get more than settings copy),
and how often it's broken before** — which is the same three-signal thinking
that became the domain-mapping core of [Smart Test Picker](../case-studies/release-validation.md).
A regression suite that grows by accretion (every bug gets a test, forever)
eventually becomes too slow to run and too stale to trust; a regression suite
that's *curated* by risk stays both fast and credible.

## Mobile strategy: platform parity is the actual risk, not platform coverage

The naive version of "mobile strategy" is "make sure we have iOS and Android
tests." The real risk is usually in the *seams* — where web, mobile web, and
native diverge in behavior because they were built by different people at
different times against the same backend. My mobile strategy weights
specifically toward the flows where that divergence is most likely and most
costly: account/session state, payment and upgrade flows, and anything
involving platform-specific UI patterns that are easy to get subtly wrong.

## Risk-based strategy: the thread that ties it together

Underneath all three of the above is the same question: **where is the cost of
a missed bug highest, and where is the likelihood of one highest?** Multiply
those two, and that's where testing effort — automated, exploratory, and
manual — should concentrate. This is the exact reasoning that's now encoded in
the [Release Risk Agent](../case-studies/release-risk-agent.md)'s signal
weighting (critical files, coverage delta, flake history, defect history) — I
built that tool because I wanted the "where should we focus" calculation to be
explainable and repeatable, not something that lived only in one person's head.

## Why this is the senior-level skill

Anyone can run a test. Knowing *which* tests to run, *when*, and *why not the
others* — and being able to explain that allocation to an engineering lead who's
asking "can we cut CI time" or a PM who's asking "are we covered for this
launch" — is what separates someone who executes a strategy from someone who
designs one. That's the level I aim to operate at.
