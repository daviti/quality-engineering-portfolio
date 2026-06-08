# Release Validation Ownership

*Note: drafted from the product context visible in this repo and across my work
(web, mobile web, iOS, Android, subscriptions, payments, account/team
management) — adjust any specific to better match how you'd describe your
actual ownership.*

## Situation

Every release had to be validated across a genuinely wide surface: web app,
mobile web, native iOS, native Android, account tiers (Free / Pro / Enterprise),
subscriptions and billing, team/permission management, and core product flows.
A regression in any one of those could mean a support ticket, a churned
customer, or a broken upgrade path — and they didn't all get equal scrutiny by
default, because the team's instinct (reasonably) was to focus hardest on
whatever had changed most recently.

The risk wasn't "we don't test enough." It was "we don't always know, in the
time available before a release, where to point the testing we *do* have."

## What I did

- **Owned the release test plan** — for each release, identified what changed,
  which product areas and account tiers it touched, and scoped validation
  accordingly rather than running the same checklist every time
- **Identified high-risk areas before testing started** — using change scope,
  product sensitivity (billing and auth always got more scrutiny than UI
  copy), and history of past issues in that area
- **Executed exploratory testing** targeted at the riskiest areas — looking
  specifically for the cross-platform inconsistencies and edge-case state
  transitions that scripted tests don't catch because nobody thought to write
  them
- **Coordinated with engineering** during the validation window — surfacing
  issues early enough that they could be triaged and fixed before the release
  went out, not discovered after
- **Made the go/no-go recommendation** — and documented the reasoning behind
  it, so the decision was something the team could review and learn from
  afterward, not a one-line "looks good to me"

## Impact

- Release sign-off became a **structured judgment call with a paper trail**,
  not an informal "I think it's fine" — which made it possible for others to
  understand *why* a release was approved (or held) and to build on that
  reasoning next time
- Concentrating exploratory effort on the highest-risk areas caught issues that
  a flat, unweighted test pass would have missed — the kind of cross-platform
  or cross-tier inconsistency that only shows up when someone is specifically
  looking for it
- This experience is the direct origin of the systems I later built —
  [Smart Test Picker](../case-studies/release-validation.md) and the
  [Release Risk Agent](../case-studies/release-risk-agent.md) are both attempts
  to take the *risk-identification* part of this process — which I was doing by
  hand, release after release — and make it fast, consistent, and scalable.

## Lessons Learned

- **The judgment doesn't disappear when you add tooling — it gets encoded.**
  Every rule in Smart Test Picker's domain map and every signal in the Release
  Risk Agent's scorer started as something I was doing manually: "billing
  changes always get more scrutiny," "auth has a history of flaking." Building
  the tools didn't replace that judgment; it forced me to make it explicit
  enough to write down.
- **"Looks good to me" is a liability, not a sign-off.** The moment I started
  writing down *why* I was comfortable shipping — not just that I was — release
  retros got dramatically more useful, because we could trace back to the
  reasoning when something did slip through.
- **Cross-platform parity issues hide in the gaps between teams' ownership.**
  The bugs that were hardest to catch weren't deep in any one platform — they
  were in the seams between web, mobile web, and native, where no single
  person's mental model covered the whole picture. Owning release validation
  meant being the person who held that whole picture.
