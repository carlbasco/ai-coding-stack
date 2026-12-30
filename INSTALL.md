# Installing `ai-coding-stack`

Install the 13 skills listed in [README.md](./README.md) into your coding agent's skills directory (Claude Code, Cursor, Gemini/Antigravity, or Codex):

1. **Confirm target & scope:** If the user did not specify the target agent(s) or scope (global vs. per-project), confirm both before making changes. If the user asks for a subset of skills, include any compound dependencies listed in [README.md](./README.md) (e.g., `teach` requires `how`, `why`, `unslop`; `technical-writing` requires `unslop`).
2. **Check collisions up front:** Before copying anything, check whether `<target>/<name>` already exists as any entry (directory, file, or symlink, including broken symlinks) for every skill to be installed. If any exist, **stop and ask the user once** (listing all collisions) whether to **overwrite** (remove the existing target first), **back up** (move it to `~/.ai-coding-stack-backups/<YYYYMMDD-HHMMSS>/<name>` so backups never pollute a tracked project repo), or **skip** it. Never overwrite silently.
3. **Copy skills:**
   - **Custom skills (4):** Copy each `skills/<name>/` directory from this repo.
   - **Upstream skills (9):** Shallow-clone each upstream repo's latest default branch into a temp directory, copy only the listed skill path(s) from [README.md](./README.md), then delete the temp directory.
4. **Set manual-only for the target agent:** Some upstream skills (such as `diagnosing-bugs`) omit manual-only flags, and Codex uses a separate config file. Apply only what the target agent uses, and leave all other skill instructions untouched, except for the edits in step 5:
   - **Claude Code, Cursor, Gemini/Antigravity:** Set `disable-model-invocation: true` in each installed `SKILL.md` YAML frontmatter (updating an existing key or adding frontmatter if absent). Do not create `agents/openai.yaml`. Antigravity's docs do not list this field, so if Antigravity is a target, tell the user that skills may still start on their own there.
   - **Codex:** Ensure each installed skill has `agents/openai.yaml` containing:
     ```yaml
     policy:
       allow_implicit_invocation: false
     ```
     (create the file if missing, or add/update the `policy` block if it already exists).
   - **Shared directory** (e.g. `.agents/skills` used by both Codex and another agent): Apply both formats above.
5. **Fix skills that call other skills:** Agents can refuse to launch a manual-only skill from inside another skill. For each installed copy below (if included), add the matching line directly below the top-level heading:
   - **`teach`** (below `# Teach`): `Whenever this skill says to run or use how, why, or unslop, read ../how/SKILL.md, ../why/SKILL.md, or ../unslop/SKILL.md (relative to this skill's directory) and follow it. Do not launch it as a skill.`
   - **`technical-writing`** (below `# Technical writing`): `Whenever this skill says to apply unslop, read ../unslop/SKILL.md (relative to this skill's directory) and follow it. Do not launch it as a skill.`
6. **Templates (optional):** Files in `templates/` (`AGENTS.example.md`, `COMMUNICATION_STYLE.md`) are optional—only copy or adapt them if the user asks.
