# Project Context

- **Stack:** TypeScript, Angular
- **Package Manager:** `pnpm`
- **Commands:**
  - Dev: `pnpm dev`
  - Test: `pnpm test`
  - Typecheck: `pnpm typecheck`
  - Lint: `pnpm lint`
  - Build: `pnpm build`

## Coding Guardrails

- Match existing codebase patterns; keep designs as simple as complete and don't add wrappers or layers for one-off logic.
- Don't write comments that restate what code or types already say; only comment non-obvious *why*, invariants, or explicit constraints.
- Fix root causes, don't stack patches: if a fix fails 2–3 times or needs another workaround, stop patching lines and step back to refactor.

## Skills

Only load a skill's `SKILL.md` when triggered below (or `diagnosing-bugs` only for hard, flaky, or non-obvious bugs—skip it for simple fixes). All other installed skills are manual-only: invoke via `/<skill-name>` (`$<skill-name>` in Codex) or run `/stack-help` (`$stack-help` in Codex) to list them.

- **Auto-Match:**
  - Writing or refactoring Angular code: `angular-idioms`
