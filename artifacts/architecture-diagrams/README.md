# Architecture Diagrams

Visual references that support the case studies — system flows, agent
pipelines, and how the pieces connect.

## Planned diagrams

- **System overview** — how Smart Test Picker, Release Risk Agent, and the
  Failure Triage Agent feed signal to each other (select → score → triage loop)
  referenced in [agents/release-risk-agent.md](../../agents/release-risk-agent.md)
- **Smart Test Picker decision flow** — domain mapping → strategy selection
  (TARGETED / BLAST-RADIUS) → fallback logic, from
  [release-validation.md](../../case-studies/release-validation.md)
- **Release Risk Agent scoring pipeline** — four signals → deterministic
  baseline + AI agent → averaged score → three-tier action, from
  [release-risk-agent.md](../../case-studies/release-risk-agent.md)
- **AI Mobile Agent loop** — inspect → interact → generate → debug, from
  [mobile-automation.md](../../case-studies/mobile-automation.md)

Diagrams will be added as PNG/SVG exports (source files kept alongside, where
applicable) as each one is finalized.
