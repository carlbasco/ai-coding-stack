# ai-coding-stack

A lean, agent-agnostic collection of AI coding skills, `AGENTS.md` templates, and a cross-platform installer for **Antigravity**, **Claude Code**, **Cursor**, and **Codex**.

---

## About

Curates 13 high-signal skills (5 custom + 6 from `backnotprop/pstack` + 2 from `mattpocock/skills`) built for modern frontier coding models. It skips meta-orchestrators, textbook prompt bloat, and broken upstream dependencies.

- **Tooling over prose:** Enforces mechanical rules in `tsconfig.json` and official ESLint via `/setup-guardrails` instead of repeating them in prompts.
- **Out of your way by default:** 12 of 13 skills are manual-only (`disable-model-invocation: true`), and `diagnosing-bugs` is throttled in `AGENTS.md` to hard/flaky bugs.
- **Lean per-repo context:** `/init-agent-md` generates a ~17-line `AGENTS.md` with exact repo commands and 4 coding guardrails—no skill routing tables.
- **Pinned & reversible installs:** Fetches upstream skills verbatim at pinned commit SHAs in `stack.conf`, backs up existing unowned skills, and tracks ownership in `.ai-coding-stack.json`.

---

## Skill Catalog (13 Skills)

### Custom Skills (5)

| Skill | Purpose |
| :--- | :--- |
| `init-agent-md` | Scans a repo's stack and exact commands to generate/update a lean ~17-line `AGENTS.md` (and optional `CLAUDE.md`). |
| `setup-guardrails` | Manual-only interactive setup that audits `tsconfig.json` and official ESLint configs against version-aware checklists (`typescript.md`, `angular.md`), letting you pick rules as `error` or `warn`. |
| `clarify` | Consolidates `in-your-own-words`, `sharpen`, and `reframe` into one 3-lens pre-execution alignment skill. |
| `skill-help` | Shows a clean table of all installed skills (stack and third-party) and recommends a skill if you pass a task. |
| `audit-architecture` | Self-contained, non-destructive `git log` hotspot survey for shallow modules, leaky seams, and deepening refactors—outputs Markdown in chat by default, or an optional Markdown file / Tailwind + Mermaid HTML report (replaces `mattpocock/improve-codebase-architecture` with zero upstream dependencies). |

### From `backnotprop/pstack` (6)

| Skill | Type | Purpose |
| :--- | :--- | :--- |
| `how` | Standalone | Explores a codebase/subsystem to explain *how* it works structurally. |
| `why` | Standalone | Traces git commits and PR history behind *why* code exists. |
| `teach` | Compound (`how`, `why`, `unslop`) | Step-by-step walkthrough and tutoring on an existing codebase. |
| `tdd` | Standalone | Pragmatic red-green-refactor test loop (skips brittle E2E mock churn). |
| `unslop` | Standalone *(dep)* | Strips AI clichés, filler wording, and robotic prose. |
| `technical-writing` | Compound (`unslop`) | High-standard documentation, READMEs, and technical writing. |

<details>
<summary>What was intentionally replaced or dropped from <code>pstack</code></summary>

- `in-your-own-words`, `sharpen`, `reframe` → consolidated into `clarify`
- `typescript-best-practices` & `no-comments` → replaced by deterministic `setup-guardrails` + 4-line `## Coding Guardrails` in `AGENTS.md`
- `poteto-mode`, `poteto-help`, `setup-pstack`, and all `principle-*` skills → skipped (no heavy orchestration)
- `automate-me`, `statechart`, `figure-it-out`, `arena`, `interrogate`, `architect` → dropped (broken/dangling dependencies on dropped `poteto-mode` / `pstack-models` / `create-skill` / `show-me-your-work` / `arena`, or niche TLA+/Lean 4 tooling)
- `blast-radius`, `show-me-your-work`, `reflect`, `swarm`, `bro`, `ketchup*`, `no-prose`, `correct`, `benchmark-checklist`, `*verification-skill` → skipped

</details>

### From `mattpocock/skills` (2)

| Skill | Purpose |
| :--- | :--- |
| `diagnosing-bugs` | Strict 6-phase bug & performance regression loop (forbids guessing until a red→green repro command exists). Use for hard, flaky, or non-obvious bugs. |
| `handoff` | Compacts the current session into a portable Markdown handoff brief so a fresh agent session can pick up cleanly. |

---

## How to Use

**Prerequisites:** `git` >= 2.25 (required for sparse-checkout unless using `--custom-only`) and `bash` (macOS/Linux) or PowerShell 5.1+/7+ (Windows).

### 1. Install Globally

**macOS / Linux (`install.sh`):**
```bash
# Preview without writing anything
./install.sh --dry-run

# Install for your target agent (antigravity, claude, cursor, or codex)
./install.sh --target antigravity
```
*(Pass `--custom-only` to install only custom skills, `--include-optional` to install target agent overlaps, or `--prune` / `--prune=delete` to back up or delete previously installed skills removed from `stack.conf`.)*

**Windows PowerShell (`install.ps1`):**
```powershell
# Preview without writing anything
.\install.ps1 -DryRun

# Install for your target agent (antigravity, claude, cursor, or codex)
.\install.ps1 -Target antigravity
```
*(Pass `-CustomOnly` to install only custom skills, `-IncludeOptional` to install target agent overlaps, or `-Prune` / `-PruneDelete` to back up or delete previously installed skills removed from `stack.conf`. If PowerShell blocks local scripts, run with `powershell -ExecutionPolicy Bypass -File .\install.ps1 -Target antigravity`.)*

**What the installer does:**
- Fetches `pstack` and `mattpocock/skills` verbatim at the **pinned commits** in `stack.conf`, never at `HEAD`, keeping upstream invocation defaults intact.
- Automatically skips any `overlap|...` rule in `stack.conf` that has an exact built-in equivalent in the selected `--target` agent (none configured by default, so `--include-optional` / `-IncludeOptional` is a no-op until you add one).
- Moves any existing same-named skill **not** installed by `ai-coding-stack` to `<agent dir>/.ai-coding-stack-backups/<timestamp>/<skill>` instead of deleting it.
- Warns on previously stack-owned skills removed from `stack.conf` and leaves them untouched by default—re-run with `--prune` (`-Prune`) to back them up or `--prune=delete` (`-PruneDelete`) to delete them.
- Writes `<skills dir>/.ai-coding-stack.json` to track ownership, source, and pinned ref for clean upgrades and `/skill-help`.

**Uninstall / Restore:** Remove the skill folders listed in `<skills dir>/.ai-coding-stack.json` along with the manifest itself. To restore any backed-up skill, move it back from `<agent dir>/.ai-coding-stack-backups/<timestamp>/` into `<skills dir>/`.

### 2. Initialize a Repository (`/init-agent-md`)
```text
/init-agent-md
```
Generates or updates a ~17-line `AGENTS.md` (and optional 1-line `CLAUDE.md` containing `@AGENTS.md`) with:
- **`# Project Context`:** Detected stack, package manager, and exact dev/test/typecheck/lint/build commands read from repo config files.
- **`## Coding Guardrails`:** 4 short lines—keep designs simple/proportional, avoid obvious comments, stop stacking patches after 2–3 failed fixes, and throttle `diagnosing-bugs` to hard/flaky bugs.
- **Idempotent updates:** Preserves any custom project notes/rules already in `AGENTS.md`, updating only `# Project Context` and `## Coding Guardrails` on re-runs.

### 3. Optional: Personal Communication Style
Personal chat-tone rules live in `templates/COMMUNICATION_STYLE.md` instead of shared repo `AGENTS.md` files. Copy it into your coding agent's global user rules (e.g., `~/.gemini/GEMINI.md`, `~/.claude/CLAUDE.md`) or a specific project folder whenever you want it applied.

### 4. Day-to-Day Usage
- Run `/skill-help` anytime to see installed skills (or `/skill-help <task>` for a recommendation).
- Run `/setup-guardrails` once per TypeScript/Angular repo to configure `tsconfig.json` and official ESLint.
- Invoke workflows manually via `/<skill-name>` (`$<skill-name>` in Codex); `diagnosing-bugs` stays throttled to hard/flaky bugs.

### 5. Extending & Updating
- **Add a guardrail checklist:** Drop a `<name>.md` file into `skills/setup-guardrails/references/languages/` or `skills/setup-guardrails/references/frameworks/` covering official compiler/lint tooling for that stack.
- **Update upstream skills:** Review the upstream diff since the pinned ref, bump the commit SHA in `stack.conf` (shared by `install.sh` and `install.ps1`), and re-run the installer.
