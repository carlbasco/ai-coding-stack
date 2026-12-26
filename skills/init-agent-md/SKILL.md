---
name: init-agent-md
description: >-
  Only run when explicitly asked to initialize or update AGENTS.md (and optional
  CLAUDE.md pointer) for the current repository by scanning the project stack,
  installed skills, and target AI IDE(s).
disable-model-invocation: true
---

# Init AGENTS.md for This Repository

Follow these steps in order. Do not write or modify any files until Step 5 is confirmed by the user.

## Step 1: Inspect the Repository
Scan the repository root (and top-level workspace config if monorepo) to detect:
- Primary languages and frameworks (e.g., TypeScript, Java, Python, Go, Rust, Next.js, Spring Boot, etc.)
- Package manager / build tool (`pnpm`, `npm`, `yarn`, `bun`, `maven`, `gradle`, `uv`, `poetry`, `cargo`, `go`, etc.)
- Exact commands for **dev**, **build**, **test**, **lint**, and **typecheck** (read from `package.json`, `pom.xml`, `build.gradle`, `Makefile`, `pyproject.toml`, etc.—never guess commands)
- Any existing `AGENTS.md`, `GEMINI.md`, or `CLAUDE.md`

## Step 2: Discover Installed Skills Dynamically
Scan installed skill folders without hardcoding skill names:
- Global: `~/.gemini/config/skills/*/SKILL.md`, `~/.agents/skills/*/SKILL.md`, `~/.claude/skills/*/SKILL.md`, `~/.cursor/skills/*/SKILL.md`
- Workspace: `.agents/skills/*/SKILL.md`, `.claude/skills/*/SKILL.md`, `.cursor/skills/*/SKILL.md`

For each discovered skill (excluding `init-agent-md` and `stack-help`):
- Read only its YAML frontmatter (`name`, `description`, and `disable-model-invocation`) and, if present, `agents/openai.yaml` (`allow_implicit_invocation: false` marks a skill as manual-only in Codex).
- If the skill has a `references/` folder (e.g., `setup-guardrails/references/languages/*.md`, `setup-guardrails/references/frameworks/*.md`), list available language and framework reference filenames so matching ones can be discovered for this repo.

## Step 3: Filter & Build Lean Routing Proposal
1. **Filter by repo relevance:** Exclude skills or references that do not apply to this repository (e.g., only wire `angular-idioms` if the repo uses Angular). Briefly list excluded items so the user can override.
2. **Keep `AGENTS.md` lean (no manual-only table):**
   - **Auto-Match:** List only relevant skills without `disable-model-invocation: true` (or `allow_implicit_invocation: false` in `agents/openai.yaml`) that should apply passively (e.g., `angular-idioms` on Angular repos; omit the **Auto-Match** list if none apply to this repo). Keep `diagnosing-bugs` in the `## Skills` header sentence rather than under `Auto-Match`.
   - **Manual-Only:** Do **not** dump a full table of manual-only skills into `AGENTS.md` (it burns tokens on every turn, and `/stack-help` lists them on demand). Point to `/<skill-name>` (`$<skill-name>` in Codex) and `/stack-help` in one line. Only add a short custom shortcut if the user explicitly asks for one.
3. **Keep pointers lightweight:** Only put skill names, reference paths (if applicable), and 1-line triggers in `AGENTS.md`. Never copy a skill's body into `AGENTS.md`.
4. **Optional `setup-guardrails` cross-check:** If `setup-guardrails` is installed and has matching `references/languages/` or `references/frameworks/` files for this repo's stack, prepare to ask the user in Step 5 whether to reference those checklists during coding/review (only recommended if the repo cannot enable strict `tsconfig`/ESLint yet; skip if tooling already enforces them).

## Step 4: Check IDE Built-in Overlaps (Generic Multi-IDE Support)
Identify which AI IDE(s) the user uses in this repo (e.g., Antigravity, Claude Code, Cursor, Codex). For any discovered skill that overlaps with a built-in command or skill in that IDE (e.g., `grill-me` vs. `/grill-me`, or similar built-ins), present a brief side-by-side comparison (what the IDE built-in does vs. what the installed skill does and how they differ) and ask the user whether to use the **IDE built-in only**, the **installed skill only**, or **both**.

## Step 5: Confirm with the User
Present a concise preview showing:
- Detected project stack & commands
- Proposed **Auto-Match** entries (e.g., `angular-idioms` if this is an Angular repo, or none if no stack-specific auto-match skill applies)
- If `setup-guardrails` has matching references for this repo: whether to reference `setup-guardrails/references/...` during coding/review (yes/no — skip if `tsconfig`/ESLint already enforces them)
- Any excluded skills or IDE built-in overlap choices
- Whether to also create a `CLAUDE.md` pointer (`@AGENTS.md`)

Ask the user to confirm or request changes before writing.

## Step 6: Write or Update Idempotently
- **If `AGENTS.md` does not exist:** Write it cleanly using the template below.
- **If `AGENTS.md` already exists:** Preserve all existing project notes/rules outside the `## Skills` section; replace or append only the `## Skills` section.
- **If the user requested `CLAUDE.md` support:** Write `CLAUDE.md` containing only `@AGENTS.md` (do not duplicate content).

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

- Match existing codebase patterns; keep designs as simple as complete and don't add wrappers or layers for one-off logic.
- Don't write comments that restate what code or types already say; only comment non-obvious *why*, invariants, or explicit constraints.
- Fix root causes, don't stack patches: if a fix fails 2–3 times or needs another workaround, stop patching lines and step back to refactor.

## Skills

<!-- Pick the matching intro line:
  - Both Auto-Match and diagnosing-bugs:
    Only load a skill's `SKILL.md` when triggered below (or `diagnosing-bugs` only for hard, flaky, or non-obvious bugs—skip it for simple fixes). All other installed skills are manual-only: invoke via `/<skill-name>` (`$<skill-name>` in Codex) or run `/stack-help` (`$stack-help` in Codex) to list them.
  - Only Auto-Match (no diagnosing-bugs):
    Only load a skill's `SKILL.md` when triggered below. All other installed skills are manual-only: invoke via `/<skill-name>` (`$<skill-name>` in Codex) or run `/stack-help` (`$stack-help` in Codex) to list them.
  - Only diagnosing-bugs (no Auto-Match, e.g. non-Angular repos):
    Only load `diagnosing-bugs` for hard, flaky, or non-obvious bugs—skip it for simple fixes. All other installed skills are manual-only: invoke via `/<skill-name>` (`$<skill-name>` in Codex) or run `/stack-help` (`$stack-help` in Codex) to list them.
  - Neither Auto-Match nor diagnosing-bugs:
    All installed skills are manual-only: invoke via `/<skill-name>` (`$<skill-name>` in Codex) or run `/stack-help` (`$stack-help` in Codex) to list them.
-->

<!-- Include the Auto-Match block ONLY when a stack-specific auto-match skill applies to this repo -->
- **Auto-Match:**
  - Writing or refactoring Angular code: `angular-idioms`<!-- if opted in during Step 5: ; also follow `setup-guardrails/references/languages/<lang>.md`, `setup-guardrails/references/frameworks/<framework>.md` -->
```
