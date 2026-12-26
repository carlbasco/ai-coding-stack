---
name: stack-help
description: >-
  Only run when explicitly asked to show installed ai-coding-stack skills,
  active repo shortcuts, or recommend which skill fits a given task.
disable-model-invocation: true
---

# Stack Help

Display a quick, scannable reference of the skills available to the user without modifying any files.

## Step 1: Discover Available Skills
1. Read `AGENTS.md` in the current repository (if present) to see which skills and `references/` overlays (`languages/*.md`, `frameworks/*.md`) are wired for this repo (plus any custom shortcuts).
2. Scan installed skill directories dynamically (do not hardcode skill names):
   - Global: `~/.gemini/config/skills/*/SKILL.md`, `~/.agents/skills/*/SKILL.md`, `~/.claude/skills/*/SKILL.md`, `~/.cursor/skills/*/SKILL.md`
   - Workspace: `.agents/skills/*/SKILL.md`, `.claude/skills/*/SKILL.md`, `.cursor/skills/*/SKILL.md`
3. For each discovered skill (excluding `stack-help` itself), read only its YAML frontmatter (`name`, `description`, and `disable-model-invocation`), plus any `references/**/*.md` filenames (e.g., `setup-guardrails/references/languages/*.md`, `references/frameworks/*.md`).
4. If a skills directory contains `.ai-coding-stack.json` (written by the installer), use it to mark which skills belong to ai-coding-stack, their `source` (`ai-coding-stack`, `pstack`, `mattpocock`), and pinned `ref` (short 7-char SHA). Treat every other skill as **Other Installed Skills**. If a skill has `disable-model-invocation: true` in its frontmatter (or `allow_implicit_invocation: false` in `agents/openai.yaml`), note it as `manual` (requires `/<skill-name>` in Claude Code/Cursor or `$<skill-name>` in Codex; shortcuts also work in Antigravity).

## Step 2: Render the Reference Table
Output a concise Markdown summary:

1. Show the repo's active **Auto-Match** entries from `AGENTS.md` (if `AGENTS.md` exists), or mention that `/init-agent-md` can generate a lean `AGENTS.md` for this repo.
2. Show a clean table of all discovered `ai-coding-stack` skills (`Skill` | `Mode` | `Source` | `What It Does`), grouped by **Custom / Setup**, **Exploration & Writing**, and **Workflows**, where `Mode` is `auto` or `manual`.
3. Show a compact footer line listing the pinned refs from `.ai-coding-stack.json` (if present) and noting how to invoke `manual` skills (`/<skill-name>`, or `$<skill-name>` in Codex).
4. If other non-stack skills are installed globally or in the workspace, list them briefly under **Other Installed Skills**.

## Step 3: Optional Task Recommendation
If the user included a task or question alongside `/stack-help` (e.g., *"/stack-help I have a flaky race condition"*), highlight the **1–2 best matching skills** from the table at the top with the exact `/<skill-name>` command to invoke them.
