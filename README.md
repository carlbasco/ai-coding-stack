# ai-coding-stack

A curated, IDE-agnostic collection of AI coding agent skills, `AGENTS.md` templates, and a one-command installer—designed to work cleanly across **Antigravity**, **Claude Code**, **Cursor**, and **Codex**.

---

## Background & Philosophy

Large all-in-one skill bundles (like full `pstack` or `mattpocock/skills`) often ship 40–60+ skills, heavy orchestrators, overlapping duplicates, and dozens of rule files that add prompt noise.

`ai-coding-stack` takes a leaner, modular approach:
- **Curated & deduplicated:** Cherry-picks only high-signal standalone and compound skills from `backnotprop/pstack` and `mattpocock/skills`, replacing overlapping or overly narrow skills with focused custom ones.
- **No heavy orchestrators:** Skips all-or-nothing meta-routers (like `poteto-mode`) and principle bundles. You stay in control.
- **Lint what's mechanical, teach what's judgment:** Leaves mechanical checks to linters/static analysis and focuses `best-code-practices` on non-lintable design decisions.
- **Global skills, per-repo routing:** Install your skills once globally via `./install.sh`, then run `/init-agent-md` per repository to generate a lean, tailored `AGENTS.md` (with optional `CLAUDE.md` `@AGENTS.md` pointer).
- **Minimal auto-match, predictable invocation:** Upstream skills are installed verbatim (zero frontmatter patching). `best-code-practices` (+ language overlays) auto-matches while coding, `diagnosing-bugs` stays model-invocable for debugging, and every other skill keeps `disable-model-invocation: true` so heavy workflows never misfire on casual questions.
- **Pinned, unpatched, reversible installs:** Upstream skills are fetched verbatim at reviewed commit SHAs, and any same-named skill you already had is backed up rather than deleted.

---

## Repository Structure

```text
ai-coding-stack/
├── README.md
├── stack.conf                        # Single source of truth for skills, pinned SHAs, and overlaps
├── install.sh                        # macOS/Linux installer (--target, --dry-run, --custom-only, --include-optional)
├── install.ps1                       # Windows PowerShell installer (-Target, -DryRun, -CustomOnly, -IncludeOptional)
├── tests/
│   └── test_install.sh               # Offline smoke tests for install.sh (backups, symlinks, manifest)
├── skills/
│   ├── init-agent-md/
│   │   └── SKILL.md                  # Per-repo AGENTS.md generator
│   ├── best-code-practices/
│   │   ├── SKILL.md                  # Universal non-lintable design & comment rules
│   │   └── references/
│   │       ├── typescript.md         # TypeScript idioms
│   │       └── java.md               # Java LTS (8 / 11 / 17 / 21+) idioms
│   ├── clarify/
│   │   └── SKILL.md                  # Pre-execution Align / Sharpen / Reframe
│   ├── stack-help/
│   │   └── SKILL.md                  # Lists installed skills & repo shortcuts
│   └── audit-architecture/
│       └── SKILL.md                  # Non-destructive hotspot & deep-module survey
└── templates/
    ├── AGENTS.example.md             # Example generated AGENTS.md (TypeScript repo)
    └── CLAUDE.example.md             # Optional 1-line Claude Code pointer (@AGENTS.md)
```

---

## Skill Catalog (19 Skills Total)

### 1. Custom Skills (5 — Included in this repo)

| Skill | Purpose |
| :--- | :--- |
| `init-agent-md` | Scans a repo's stack, commands, and your installed skills to generate/update a tailored `AGENTS.md` (and optional `CLAUDE.md`). |
| `best-code-practices` | Universal, non-lintable design principles (boundary parsing, state modeling, perimeter nullability, no sentinels, comment hygiene) + per-language overlays in `references/` (`typescript.md`, `java.md`). |
| `clarify` | Consolidates `in-your-own-words`, `sharpen`, and `reframe` into one 3-lens pre-execution alignment skill. |
| `stack-help` | Shows a clean table of all installed `ai-coding-stack` skills and active repo shortcuts (and recommends a skill if you pass a task). |
| `audit-architecture` | Self-contained, non-destructive hotspot survey for shallow modules, leaky seams, and deepening refactors (replaces `mattpocock/improve-codebase-architecture` with zero upstream dependencies). |

### 2. Curated from `backnotprop/pstack` (12 skills)

| Skill | Type | Purpose |
| :--- | :--- | :--- |
| `how` | Standalone | Explores a codebase/subsystem to explain *how* it works structurally. |
| `why` | Standalone | Traces architectural history and reasoning behind *why* code exists. |
| `teach` | Compound (`how`, `why`) | Step-by-step walkthrough and tutoring on an existing codebase. |
| `arena` | Standalone *(dep)* | Spawns competing implementations, compares them, and combines the best parts. |
| `architect` | Compound (`arena`) | Maps module boundaries, data shapes, and types before coding. |
| `statechart` | Standalone | Models complex stateful flows as a formal state machine. |
| `tdd` | Standalone | Pragmatic red-green-refactor test loop (skips brittle E2E mock churn). |
| `interrogate` | Standalone | Adversarial review that tries to break a design/change with concrete proof. |
| `figure-it-out` | Standalone | Autonomous, scoped execution for ambiguous non-bug tasks. |
| `unslop` | Standalone *(dep)* | Strips AI clichés, filler wording, and robotic prose. |
| `technical-writing` | Compound (`unslop`) | High-standard documentation, READMEs, and technical writing. |
| `automate-me` | Standalone | Turns repetitive manual steps into repeatable scripts or workflows. |

<details>
<summary>What was intentionally replaced or dropped from <code>pstack</code></summary>

- `typescript-best-practices` & `no-comments` → folded into `best-code-practices` (`SKILL.md` + `references/typescript.md`)
- `in-your-own-words`, `sharpen`, `reframe` → consolidated into `clarify`
- `blast-radius` → dropped (overlap with `architect` + `interrogate`)
- `poteto-mode`, `poteto-help`, `setup-pstack`, and all `principle-*` skills → skipped (no heavy orchestration)
- `show-me-your-work`, `reflect`, `swarm`, `bro`, `ketchup*`, `no-prose`, `correct`, `benchmark-checklist`, `*verification-skill` → skipped

</details>

### 3. Curated from `mattpocock/skills` (2 skills)

| Skill | Purpose |
| :--- | :--- |
| `diagnosing-bugs` | Strict 6-phase bug & performance regression loop (forbids guessing until a red→green repro command exists). |
| `handoff` | Compacts the current session into a portable Markdown handoff brief so a fresh agent session can pick up cleanly. |

---

## How to Use

**Prerequisites:** `git` >= 2.25 (required for sparse-checkout unless using `--custom-only`) and `bash` (macOS/Linux) or PowerShell 5.1+/7+ (Windows).

### 1. Install Skills Globally

**macOS / Linux (`install.sh`):**
```bash
# Preview without writing anything
./install.sh --dry-run

# Install for your target IDE (antigravity, claude, cursor, or codex)
./install.sh --target antigravity
```
*(Pass `--custom-only` to install only the custom skills from this repo, or `--include-optional` to also install skills skipped due to target IDE built-in overlaps.)*

**Windows PowerShell (`install.ps1`):**
```powershell
# Preview without writing anything
.\install.ps1 -DryRun

# Install for your target IDE (antigravity, claude, cursor, or codex)
.\install.ps1 -Target antigravity
```
*(Pass `-CustomOnly` to install only the custom skills from this repo, or `-IncludeOptional` to also install skills skipped due to target IDE built-in overlaps. If PowerShell blocks local scripts, run with `powershell -ExecutionPolicy Bypass -File .\install.ps1 -Target antigravity`.)*

**What the installer does:**
- Fetches `pstack` and `mattpocock/skills` verbatim at the **pinned commits** set in `stack.conf`, never at `HEAD`, keeping upstream invocation defaults intact.
- Automatically skips any `overlap|...` rule in `stack.conf` that has an exact built-in equivalent in the selected `--target` IDE (currently none by default, so `--include-optional` / `-IncludeOptional` is a no-op until you add an overlap such as `overlap|antigravity|grill-me|/grill-me`).
- If a skill with the same name already exists and was **not** installed by ai-coding-stack, it is moved to `<ide dir>/.ai-coding-stack-backups/<timestamp>/<skill>` instead of being deleted. (A first run over an install made by an older version of this script backs those up once.)
- Writes `<skills dir>/.ai-coding-stack.json`, a manifest of every installed skill with its source and ref. Re-runs use it to replace stack-owned skills in place, and `/stack-help` uses it to tell stack skills apart from your others.

**Uninstall / Restore:** Remove the skill folders listed in `<skills dir>/.ai-coding-stack.json` along with the manifest itself. To restore any backed-up skill, move it back from `<ide dir>/.ai-coding-stack-backups/<timestamp>/` into `<skills dir>/`.

### 2. Initialize Any Repository with `init-agent-md`
Inside a project repository, invoke the generator skill:
```text
/init-agent-md
```
It will inspect the repo, discover your installed skills, check for direct IDE built-in overlaps (like `/grill-me`), show you a preview, and write/update `AGENTS.md` (plus an optional 1-line `CLAUDE.md` containing `@AGENTS.md`).

### 3. Day-to-Day Prompting
- Run `/stack-help` anytime to see your installed skills (or `/stack-help <task>` for a recommendation).
- **Code practices apply automatically** when editing matching files (`best-code-practices` + `references/<lang>.md`).
- **Default chat tone** is kept plain and direct via the `## Communication Style` block in `AGENTS.md`.
- **All other workflows stay out of your way** until needed (`diagnosing-bugs` can also trigger on debugging prompts; everything else is manual-only via `/<skill-name>`, or `$<skill-name>` in Codex) — zero shortcut bloat in `AGENTS.md`.

### 4. Adding a New Language
Drop a short `<language>.md` file into `skills/best-code-practices/references/` covering only non-lintable idioms for that language. `init-agent-md` will automatically discover and wire it when run inside a matching repo.

### 5. Updating Upstream Skills
Upstream refs are pinned on purpose: whatever is installed becomes part of every agent session's instructions.
1. Review what changed upstream since the pinned ref, e.g. `https://github.com/backnotprop/pstack/compare/<old-ref>...main`.
2. Bump the pinned commit SHA in `stack.conf` (shared by both `install.sh` and `install.ps1`).
3. Re-run the installer.

---

## How `init-agent-md` Generates `AGENTS.md`

`init-agent-md` dynamically scans installed `SKILL.md` frontmatter (and `references/*.md` files) rather than hardcoding skill names, keeping the generated `AGENTS.md` under ~25 lines:

### 1. Auto-Match (In `AGENTS.md`)
Wired directly in `AGENTS.md` so it applies passively when writing or refactoring code:
- `best-code-practices` *(paired with matching `references/<lang>.md`, e.g., `typescript.md`, `java.md`)*

### 2. On-Demand Workflows (Not Duplicated in `AGENTS.md`)
Invoked via `/<skill-name>` (`$<skill-name>` in Codex) and discoverable anytime via `/stack-help` — kept out of `AGENTS.md` to save tokens on every turn. All of these ship with `disable-model-invocation: true` except `diagnosing-bugs`, which stays model-invocable for debugging prompts:
- `how`, `why`, `teach`
- `technical-writing`, `unslop`
- `clarify`
- `architect`, `arena`
- `tdd`, `interrogate`
- `diagnosing-bugs`
- `figure-it-out`
- `statechart`
- `handoff`
- `audit-architecture`
- `automate-me`

### 3. IDE Built-in Overlap Check (Prompted Per Repo)
Because different AI IDEs ship different built-in commands, `init-agent-md` checks for any overlapping built-ins for your target IDE, shows a brief side-by-side comparison, and asks whether to use the **IDE built-in only**, the **installed skill only**, or **both**.

*(Skills like `handoff` and `architect` are distinct from `/compact` and Plan Mode, so they don't need an either/or prompt.)*

### 4. Repo-Aware Filtering & Idempotent Updates
- Excludes language references that don't apply to the current repo (e.g., omits `references/typescript.md` on a Java repo) and lists exclusions so you can override.
- Preserves any custom project rules already in `AGENTS.md` and only updates the `## Skills` section on re-runs.
