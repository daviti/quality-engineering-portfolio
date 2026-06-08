# Customer-Focused Bug Investigation

*This is written around the methodology I use, rather than specific incidents —
defect details are often confidential to the company and customers involved.
The approach below is the part that transfers between products and teams.*

## The mindset

A bug report is rarely the actual problem — it's a symptom, described from
whatever angle the reporter happened to see it from. "The upgrade button
doesn't work" might mean the button is genuinely broken, or that it worked but
the confirmation never arrived, or that it worked *and* the confirmation
arrived, but the user's plan didn't actually change because of a billing-system
edge case three steps downstream. Treating the report as the literal spec for
what to fix is how teams ship fixes that don't fix anything.

So the first question I ask isn't "how do I reproduce this" — it's **"what was
the customer actually trying to do, and at what point did their expectation and
reality diverge?"** That framing is what turns a bug investigation from "find
the broken line of code" into "understand the whole path the customer was on,"
which is usually where the real fix — and the related bugs nobody reported yet
— are found.

## How I investigate

1. **Reconstruct the customer's journey, not just the failure state.**
   What plan were they on, what were they trying to do, what had they done
   right before this happened? Account state and sequence matter — the same
   button can behave differently depending on tier, history, and timing.

2. **Look one layer past the symptom.** If a charge didn't go through, I don't
   stop at "the charge failed" — I check whether the *attempt* to charge
   happened, whether the account state reflects a partial transition, and
   whether the customer is now stuck in a state the UI doesn't have language
   for. That's usually where the actual customer pain is.

3. **Check whether this is isolated or systemic.** Is this one customer's
   unusual account history colliding with an edge case, or is this the first
   report of something that's quietly affecting a whole cohort (e.g. everyone
   who upgraded during a specific window, or everyone on a specific platform +
   tier combination)?

4. **Validate the fix against the original journey, not just the original
   report.** A fix that makes the literal repro steps pass but doesn't restore
   the customer to a sane account state isn't done — it's just quieter.

## Why this matters

This is the difference between "advocating for the customer" as a value
statement and actually doing it: it means treating the report as a clue rather
than a spec, being willing to spend extra time understanding *why* something
happened (not just confirming *that* it happened), and pushing a fix back if it
resolves the symptom without resolving the underlying account-state problem the
customer is actually stuck in.

It's also exactly the instinct that drove me to build the
[AI Failure Triage Agent](../case-studies/ai-assisted-qa.md) — the same
"don't stop at the surface symptom, trace it back to root cause" discipline,
just applied to CI failures instead of customer reports, and accelerated so an
engineer doesn't have to spend 45 minutes doing by hand what a structured first
pass can surface in seconds.
