# Managing Quality Across Multiple Product Areas

*Drafted from the product surface visible across this repo and my work — web,
mobile web, iOS, Android, teams/permissions, subscriptions, payments, and core
product workflows. Adjust the specifics to match your own scope.*

## The shape of the problem

Most QA advice assumes you own one surface — "the web app" or "the mobile app."
In practice, a real product is a constellation of surfaces that all have to be
*individually* correct and *collectively* consistent: a web app, a mobile-web
version of it, native iOS and Android apps, an account/billing system that
spans all of them, and a team/permissions layer that changes what every other
surface looks like depending on who's logged in and what plan they're on.

The hard part isn't testing any one of those well — teams generally know how to
do that. The hard part is **owning quality for the whole constellation**, where
the riskiest bugs live in the gaps: a permissions change that's correct on web
but missed on mobile, a subscription state that displays differently across
platforms, an account flow that behaves differently for Free vs. Pro vs.
Enterprise in ways nobody specifically tested for.

## How I approached it

- **Built a mental model of the whole surface, not just my usual corner of it.**
  I made a point of understanding how account tiers, permissions, and
  subscription state flowed *through* every platform — not just how each
  platform worked in isolation — because that's where the actual risk
  concentrated.
- **Treated cross-platform consistency as its own test target.** Instead of
  "does iOS work" and "does Android work" as separate questions, I asked "do
  iOS and Android (and web, and mobile web) agree about what should happen
  here" — which surfaces an entirely different category of bug.
- **Prioritized based on where complexity and customer impact intersected.**
  Account tiers × platforms × permission levels is a combinatorial space no
  team can fully cover — so I focused validation where the combinations were
  both likely (common upgrade paths, common team configurations) and costly
  (billing, access control) rather than spreading effort evenly and thin.
- **Made that prioritization visible**, so engineering and product knew not just
  *what* had been validated but *why* — and could weigh in if they thought the
  risk model was missing something.

## Why this is harder than it sounds — and why it matters

Owning quality across multiple product areas means you're often the only person
whose job is to see the *whole* picture — every individual contributor
naturally specializes in their corner, and that's correct and necessary. But
someone has to be the person asking "does this team-permissions change behave
the same way on the platform nobody on this team personally uses every day?"
That's not a testing skill in the traditional sense — it's a systems-thinking
and communication skill, applied to quality. It's also exactly the instinct
that led me to formalize risk-based thinking into tools like
[Smart Test Picker](../case-studies/release-validation.md) and the
[Release Risk Agent](../case-studies/release-risk-agent.md): the goal was to
take the "where's the real risk in this combinatorial space" judgment I was
making by hand and make it explicit, consistent, and shareable with the rest of
the team.
