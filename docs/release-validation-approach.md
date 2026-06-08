# How I Approach Release Validation

*Note: this describes a process drafted from the product context in this repo
(web, mobile web, iOS, Android, subscriptions, payments, account/team
management). I've sketched it the way I'd run it based on that context —
correct or sharpen any step that doesn't match how you'd actually describe it.*

Release validation isn't "run the regression suite and look at the dashboard."
It's a judgment exercise: deciding, with incomplete information and a deadline,
whether *this specific build* is safe enough to put in front of customers — and
being able to explain that decision afterward. Here's the sequence I use to get
there.

## 1. Understand customer impact

Before looking at a single test result, I ask: *who touches this, and what
happens to them if it's broken?* A bug in an internal admin tool and a bug in
the checkout flow are not the same release risk, even if they're the same size
in the diff. This framing decides how much scrutiny everything downstream gets.

## 2. Identify the highest-risk areas

Not every area of the product carries equal weight in a given release. I look
at what actually changed — which product areas (auth, billing, uploads, team
permissions, mobile-specific flows) were touched, how sensitive those areas
are, and whether they have a history of fragility. This is the same thinking
that's now codified in [Smart Test Picker](../case-studies/release-validation.md)
and the [Release Risk Agent](../case-studies/release-risk-agent.md) — I built
those tools because I was already doing this manually and wanted it to scale.

## 3. Define smoke coverage

Smoke isn't "run a small subset of tests" — it's "what's the minimum set of
checks that, if they pass, tells me the build isn't fundamentally broken?" I
define that set deliberately for each release based on what changed, rather
than running a static list that may no longer match the risk profile.

## 4. Define the exploratory testing scope

Automated coverage tells you what's *known* to work. Exploratory testing is
where I go looking for what nobody thought to write a test for — edge cases in
account state transitions, cross-platform inconsistencies (web vs. mobile web
vs. native), interactions between features that were built independently. I
scope this deliberately around the riskiest areas identified in step 2, rather
than testing broadly and shallowly.

## 5. Review automation results — and read *why*, not just pass/fail

A green suite doesn't automatically mean "ship it," and a red suite doesn't
automatically mean "block it." I read failures individually: is this a real
regression, a known flake, an environment issue, or a test that's testing the
wrong thing now that the product has moved on? This is exactly the manual
process the [Failure Triage Agent](../case-studies/ai-assisted-qa.md) is meant
to accelerate — not replace the judgment, but remove the 45 minutes of
log-reading that judgment requires.

## 6. Review known defects and open issues

Before signing off, I check what's already known to be broken — open defects in
the areas this release touches, anything still being investigated, anything
that shipped recently and might still be settling. A release isn't validated in
isolation; it's validated in the context of what's already in production.

## 7. Assess release readiness — and be willing to say "not yet"

This is where everything from steps 1–6 comes together into a recommendation.
Sometimes that recommendation is "ship it." Sometimes it's "ship it, but flag
these three things to support." Sometimes it's "hold — here's specifically what
needs to happen first." The hardest part of this step isn't the analysis, it's
being willing to be the person who says "not yet" when there's pressure to ship.

## 8. Communicate the risk — clearly, and to the right people

A release decision that lives only in my head is a release decision nobody else
can act on. I write it down: what I checked, what I found, what I'm confident
about, what I'm not, and what I'd watch for after launch. That's what makes the
sign-off something the team can trust *and* learn from — whether the release
goes smoothly or something slips through.

---

This sequence is also the thinking behind the [Release Readiness Score](../metrics/release-readiness-score.md)
— I built that scoring system to make steps 2, 5, and 6 faster and more
consistent, not to replace steps 1, 7, and 8, which are where human judgment
actually lives.
