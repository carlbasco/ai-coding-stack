# Project Context

- **Stack:** <languages & frameworks>
- **Tooling:** <package manager / build tool>
- **Commands:**
  - Dev: `<cmd>`
  - Test: `<cmd>`
  - Lint / Check: `<cmd>`
  - Build: `<cmd>`

## Coding Guardrails

- Match existing codebase patterns; keep designs simple and don't add wrappers or layers for one-off logic.
- Don't write comments that restate what code or types already say; only comment non-obvious *why*, invariants, or explicit constraints.
- Fix root causes, don't stack patches: if a fix fails 2–3 times or needs another workaround, stop patching lines and step back to refactor.
