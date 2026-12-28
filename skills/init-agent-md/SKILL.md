---
name: init-agent-md
description: >-
  Only run when explicitly asked to initialize or update AGENTS.md (and optional
  CLAUDE.md pointer) for the current repository by scanning its stack and exact
  project commands.
disable-model-invocation: true
---

# Init AGENTS.md for This Repository

Follow these steps in order. Do not write or modify any files until Step 2 is confirmed by the user.

## Step 1: Inspect the Repository
Scan the repository root (and top-level workspace config if monorepo) to detect:
- Primary languages and frameworks (e.g., TypeScript, Angular, Java, Python, Go, Rust, Next.js, Spring Boot)
- Package manager / build tool (`pnpm`, `npm`, `yarn`, `bun`, `maven`, `gradle`, `uv`, `poetry`, `cargo`, `go`, etc.)
- Exact commands for **dev**, **test**, **typecheck**, **lint**, and **build** (read from `package.json`, `pom.xml`, `build.gradle`, `Makefile`, `pyproject.toml`, etc.—never guess commands; omit any command that doesn't exist)
- Any existing `AGENTS.md` or `CLAUDE.md`

## Step 2: Preview & Confirm
Show the proposed `AGENTS.md` (keeping it under ~20 lines—do not list installed skills or copy skill bodies into `AGENTS.md`; coding agents already discover skills automatically) and ask:
- Confirm or adjust any detected stack/commands
- Whether to also create a 1-line `CLAUDE.md` pointer (`@AGENTS.md`)

## Step 3: Write or Update Idempotently
- **If `AGENTS.md` does not exist:** Write it using the template below.
- **If `AGENTS.md` already exists:** Preserve all existing custom project notes/rules; update only `# Project Context` (commands/stack) and `## Coding Guardrails` if missing or outdated.
- **If the user requested `CLAUDE.md` support:** Write `CLAUDE.md` containing only `@AGENTS.md`.

## Output Template (`AGENTS.md`)

```markdown
# Project Context

- **Stack:** <detected languages & frameworks>
- **Package Manager:** <detected tool>
- **Commands:**
  - Dev: `<cmd>`
  - Test: `<cmd>`
  - Typecheck: `<cmd>`
  - Lint: `<cmd>`
  - Build: `<cmd>`

## Coding Guardrails

- Match existing codebase patterns; keep designs simple and don't add wrappers or layers for one-off logic.
- Don't write comments that restate what code or types already say; only comment non-obvious *why*, invariants, or explicit constraints.
- Fix root causes, don't stack patches: if a fix fails 2–3 times or needs another workaround, stop patching lines and step back to refactor.
- Only use `diagnosing-bugs` for hard, flaky, or non-obvious bugs—skip it for simple fixes.
```
