# Project Context

- **Stack:** TypeScript, Node.js
- **Package Manager:** `pnpm`
- **Commands:**
  - Dev: `pnpm dev`
  - Test: `pnpm test`
  - Typecheck: `pnpm typecheck`
  - Lint: `pnpm lint`
  - Build: `pnpm build`

## Communication Style

- Use plain, direct language. No AI clichés or filler ("delve", "robust", "comprehensive", "it's worth noting"), no sycophancy ("Great question!"), and no unnecessary jargon.
- Lead with the answer; skip preamble and redundant recaps.
- Explain concepts simply unless technical precision is needed.

## Skills

Only load a skill's `SKILL.md` when triggered below (or when a model-invocable debugging skill matches). All other installed skills are manual-only: invoke via `/<skill-name>` (`$<skill-name>` in Codex) or run `/stack-help` to list them.

- **Auto-Match:**
  - Writing or refactoring TypeScript code: `best-code-practices` (+ `references/typescript.md`)
