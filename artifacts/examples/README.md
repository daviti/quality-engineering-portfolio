# Examples

Concrete, runnable artifacts that back up the claims made in the case studies —
sample inputs/outputs from the working tools, not illustrative mockups.

## Planned examples

- **Smart Test Picker** — sample `CHANGED_FILES` inputs and the resulting test
  plans for a TARGETED run vs. a BLAST-RADIUS fallback (mirrors the examples in
  the [release-validation case study](../../case-studies/release-validation.md))
- **Release Risk Agent** — `examples/sample.diff` plus the resulting JSON/Markdown
  risk report (`64/100`, signal breakdown, recommended specs), pulled from the
  agent's own example set
- **AI Failure Triage Agent** — a sample CI log and its corresponding structured
  triage report (CLI and JSON formats)
- **AI Test Generator** — a sample auth-area diff
  (`examples/sample-diff-auth.txt`) and the resulting prioritized test case
  recommendations with Playwright skeletons

These will link to or mirror the `examples/` directories already present in
each tool's repo, so they stay in sync with the working code rather than
drifting into stale illustrations.
