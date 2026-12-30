---
name: skill-help
description: >-
  Only run when explicitly asked to show installed skills or recommend which
  skill fits a given task.
disable-model-invocation: true
---

# Skill Help

Display a quick, scannable reference of the skills available to the user without modifying any files.

## Step 1: Discover Available Skills
1. Scan installed skill directories dynamically (do not hardcode skill names):
   - Global: `~/.gemini/config/skills/*/SKILL.md`, `~/.gemini/skills/*/SKILL.md`, `~/.agents/skills/*/SKILL.md`, `~/.codex/skills/*/SKILL.md`, `~/.claude/skills/*/SKILL.md`, `~/.cursor/skills/*/SKILL.md`
   - Workspace: `.gemini/skills/*/SKILL.md`, `.agents/skills/*/SKILL.md`, `.claude/skills/*/SKILL.md`, `.cursor/skills/*/SKILL.md`
2. Prefer the current agent's skill directories if multiple agents are present; deduplicate by skill `name` (in Claude Code, global overrides workspace; for other agents, list both locations if you are not sure which one wins). For each discovered skill (excluding `skill-help` itself), read only its YAML frontmatter (`name`, `description`, and `disable-model-invocation`), `agents/openai.yaml` if present, plus any `references/**/*.md` filenames (e.g., `setup-guardrails/references/...`).
3. If a skill has `disable-model-invocation: true` in its frontmatter (or `allow_implicit_invocation: false` in `agents/openai.yaml`), mark its `Mode` as `manual`; otherwise mark it as `auto`.

## Step 2: Render the Reference Table
Output a concise Markdown summary:

1. Show a clean table of all discovered skills (`Skill` | `Mode` | `What It Does`), grouped by **Setup & Architecture**, **Exploration & Writing**, **Workflows**, and **Other** (if needed). Mention any discovered `references/**/*.md` checklists briefly in `What It Does`.
2. Show a compact footer line noting how to invoke `manual` skills (`/<skill-name>`, or `$<skill-name>` in Codex).

## Step 3: Optional Task Recommendation
If the user included a task or question alongside `/skill-help` (e.g., *"/skill-help I have a flaky race condition"*), highlight the **1–2 best matching skills** from the table at the top with the exact command (`/<skill-name>`, or `$<skill-name>` in Codex) to invoke them.
