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
- Read only its YAML frontmatter (`name`, `description`, and `disable-model-invocation`).
- If the skill has a `references/` folder (e.g., `best-code-practices/references/*.md`), list available language/topic reference filenames so matching ones can be wired for this repo.

## Step 3: Filter & Build Lean Routing Proposal
1. **Filter by repo relevance:** Exclude skills or language references that do not apply to this repository (e.g., only wire `best-code-practices/references/typescript.md` if the repo uses TypeScript). Briefly list excluded items so the user can override.
2. **Keep `AGENTS.md` lean (no manual-only table):**
   - **Auto-Match:** List only skills without `disable-model-invocation: true` that should apply passively (by default, `best-code-practices` + matching `references/<lang>.md`).
   - **Manual-Only:** Do **not** dump a full table of manual-only skills into `AGENTS.md` (it burns tokens on every turn, and `/stack-help` lists them on demand). Point to `/<skill-name>` (`$<skill-name>` in Codex) and `/stack-help` in one line. Only add a short custom shortcut if the user explicitly asks for one.
3. **Keep pointers lightweight:** Only put skill names, reference paths (if applicable), and 1-line triggers in `AGENTS.md`. Never copy a skill's body into `AGENTS.md`.

## Step 4: Check IDE Built-in Overlaps (Generic Multi-IDE Support)
Identify which AI IDE(s) the user uses in this repo (e.g., Antigravity, Claude Code, Cursor, Codex). For any discovered skill that overlaps with a built-in command or skill in that IDE (e.g., `grill-me` vs. `/grill-me`, or similar built-ins), present a brief side-by-side comparison (what the IDE built-in does vs. what the installed skill does and how they differ) and ask the user whether to use the **IDE built-in only**, the **installed skill only**, or **both**.

## Step 5: Confirm with the User
Present a concise preview showing:
- Detected project stack & commands
- Proposed **Auto-Match** entries (including any matched `best-code-practices/references/<lang>.md`)
- Any excluded language references or IDE built-in overlap choices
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

## Communication Style

- Use plain, direct language. No AI clichés or filler ("delve", "robust", "comprehensive", "it's worth noting"), no sycophancy ("Great question!"), and no unnecessary jargon.
- Lead with the answer; skip preamble and redundant recaps.
- Explain concepts simply unless technical precision is needed.

## Skills

Only load a skill's `SKILL.md` when triggered below (or when a model-invocable debugging skill matches). All other installed skills are manual-only: invoke via `/<skill-name>` (`$<skill-name>` in Codex) or run `/stack-help` to list them.

- **Auto-Match:**
  - Writing or refactoring <language> code: `best-code-practices` (+ `references/<lang>.md`)
```
