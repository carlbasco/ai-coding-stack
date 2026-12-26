# ai-coding-stack

A curated, IDE-agnostic, **unhobbled** collection of AI coding agent skills, `AGENTS.md` templates, and a one-command installer—designed to work cleanly across **Antigravity**, **Claude Code**, **Cursor**, and **Codex**.

---

## Background & Philosophy

Large all-in-one skill bundles (like full `pstack` or `mattpocock/skills`) often ship 40–60+ skills, heavy orchestrators, overlapping duplicates, and dozens of textbook rule files built for older models. Modern frontier models already handle standard coding practices natively—over-scaffolding them adds token noise and encourages over-engineering.

`ai-coding-stack` takes a leaner, modular approach:
- **Deterministic tooling over prompt prose:** Pushes mechanical compiler/lint rules into `tsconfig.json` and official ESLint via `/setup-guardrails`, instead of repeating them in system prompts.
- **No heavy orchestrators or textbook bloat:** Skips all-or-nothing meta-routers (like `poteto-mode`), `principle-*` bundles, and generic language rulebooks. Keeps only 3 high-signal anti-bloat lines in `AGENTS.md` plus version-aware `angular-idioms` for Angular repos.
- **Zero broken dependencies:** Only cherry-picks upstream skills from `backnotprop/pstack` and `mattpocock/skills` whose dependencies are fully satisfied.
- **Global skills, per-repo routing:** Install your skills once globally via `./install.sh`, then run `/init-agent-md` per repository to generate a lean, tailored `AGENTS.md` (with optional `CLAUDE.md` `@AGENTS.md` pointer).
- **Minimal auto-match, predictable invocation:** Upstream skills are installed verbatim (zero frontmatter patching). `angular-idioms` auto-matches only on Angular repos, `diagnosing-bugs` stays scoped in `AGENTS.md` to hard/flaky bugs, and every other skill keeps `disable-model-invocation: true` so heavy workflows never misfire on casual questions.
- **Pinned, unpatched, reversible installs:** Upstream skills are fetched verbatim at reviewed commit SHAs, and any same-named skill you already had is backed up rather than deleted.

---

## Repository Structure

```text
ai-coding-stack/
├── README.md
├── stack.conf                        # Single source of truth for skills, pinned SHAs, and overlaps
├── install.sh                        # macOS/Linux installer (--target, --dry-run, --custom-only, --include-optional, --prune)
├── install.ps1                       # Windows PowerShell installer (-Target, -DryRun, -CustomOnly, -IncludeOptional, -Prune, -PruneDelete)
├── tests/
│   └── test_install.sh               # Offline smoke tests for install.sh (backups, symlinks, manifest)
├── skills/
│   ├── init-agent-md/
│   │   └── SKILL.md                  # Per-repo AGENTS.md generator
│   ├── setup-guardrails/
│   │   ├── SKILL.md                  # Interactive tsconfig.json & official ESLint setup
│   │   └── references/
│   │       ├── languages/
│   │       │   └── typescript.md     # Official tsconfig + typescript-eslint rules
│   │       └── frameworks/
│   │           └── angular.md        # Version-aware angularCompilerOptions + angular-eslint rules
│   ├── angular-idioms/
│   │   └── SKILL.md                  # Version-aware Angular (v14–v20+) idioms & anti-hack guardrails
│   ├── clarify/
│   │   └── SKILL.md                  # Pre-execution Align / Sharpen / Reframe
│   ├── stack-help/
│   │   └── SKILL.md                  # Lists installed skills & repo shortcuts
│   └── audit-architecture/
│       └── SKILL.md                  # Non-destructive hotspot & deep-module survey
└── templates/
    ├── AGENTS.example.md             # Example generated AGENTS.md (Angular/TypeScript repo)
    ├── CLAUDE.example.md             # Optional 1-line Claude Code pointer (@AGENTS.md)
    └── COMMUNICATION_STYLE.md        # Optional personal chat-tone rules (global or per-folder)
```

---

## Skill Catalog (14 Skills Total)

### 1. Custom Skills (6 — Included in this repo)

| Skill | Purpose |
| :--- | :--- |
| `init-agent-md` | Scans a repo's stack, commands, and your installed skills to generate/update a tailored `AGENTS.md` (and optional `CLAUDE.md`). |
| `setup-guardrails` | Manual-only interactive setup that audits `tsconfig.json` and official ESLint configs against version-aware checklists (`typescript.md`, `angular.md`), letting you pick rules as `error` or `warn`. |
| `angular-idioms` | Version-aware Angular idioms (`v14–v20+`) and high-signal guardrails against real AI Angular blind spots (Signals/RxJS boundaries, `takeUntilDestroyed` placement, `exhaustMap` for mutations, thin templates, no `setTimeout`/`detectChanges()` hacks). Auto-matches only on Angular repos. |
| `clarify` | Consolidates `in-your-own-words`, `sharpen`, and `reframe` into one 3-lens pre-execution alignment skill. |
| `stack-help` | Shows a clean table of all installed `ai-coding-stack` skills and active repo shortcuts (and recommends a skill if you pass a task). |
| `audit-architecture` | Self-contained, non-destructive hotspot survey for shallow modules, leaky seams, and deepening refactors (replaces `mattpocock/improve-codebase-architecture` with zero upstream dependencies). |

### 2. Curated from `backnotprop/pstack` (6 skills)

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
- `typescript-best-practices` & `no-comments` → replaced by deterministic `setup-guardrails` + 3-line `## Coding Guardrails` in `AGENTS.md`
- `poteto-mode`, `poteto-help`, `setup-pstack`, and all `principle-*` skills → skipped (no heavy orchestration)
- `automate-me`, `statechart`, `figure-it-out`, `arena`, `interrogate`, `architect` → dropped (broken/dangling dependencies on dropped `poteto-mode` / `pstack-models` / `create-skill` / `show-me-your-work` / `arena`, or niche TLA+/Lean 4 tooling)
- `blast-radius`, `show-me-your-work`, `reflect`, `swarm`, `bro`, `ketchup*`, `no-prose`, `correct`, `benchmark-checklist`, `*verification-skill` → skipped

</details>

### 3. Curated from `mattpocock/skills` (2 skills)

| Skill | Purpose |
| :--- | :--- |
| `diagnosing-bugs` | Strict 6-phase bug & performance regression loop (forbids guessing until a red→green repro command exists). Use for hard, flaky, or non-obvious bugs. |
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
*(Pass `--custom-only` to install only custom skills, `--include-optional` to install target IDE overlaps, or `--prune` / `--prune=delete` to back up or delete previously installed skills removed from `stack.conf`.)*

**Windows PowerShell (`install.ps1`):**
```powershell
# Preview without writing anything
.\install.ps1 -DryRun

# Install for your target IDE (antigravity, claude, cursor, or codex)
.\install.ps1 -Target antigravity
```
*(Pass `-CustomOnly` to install only custom skills, `-IncludeOptional` to install target IDE overlaps, or `-Prune` / `-PruneDelete` to back up or delete previously installed skills removed from `stack.conf`. If PowerShell blocks local scripts, run with `powershell -ExecutionPolicy Bypass -File .\install.ps1 -Target antigravity`.)*

**What the installer does:**
- Fetches `pstack` and `mattpocock/skills` verbatim at the **pinned commits** set in `stack.conf`, never at `HEAD`, keeping upstream invocation defaults intact.
- Automatically skips any `overlap|...` rule in `stack.conf` that has an exact built-in equivalent in the selected `--target` IDE (currently none by default, so `--include-optional` / `-IncludeOptional` is a no-op until you add an overlap such as `overlap|antigravity|grill-me|/grill-me`).
- If a skill with the same name already exists and was **not** installed by ai-coding-stack, it is moved to `<ide dir>/.ai-coding-stack-backups/<timestamp>/<skill>` instead of being deleted. (A first run over an install made by an older version of this script backs those up once.)
- If previously stack-owned skills were removed from `stack.conf`, the installer warns and leaves them untouched by default—re-run with `--prune` (`-Prune`) to move them to `.ai-coding-stack-backups/<timestamp>/` or `--prune=delete` (`-PruneDelete`) to delete them.
- Writes `<skills dir>/.ai-coding-stack.json`, a manifest of every installed skill with its source and ref. Re-runs use it to replace stack-owned skills in place, and `/stack-help` uses it to tell stack skills apart from your others.

**Uninstall / Restore:** Remove the skill folders listed in `<skills dir>/.ai-coding-stack.json` along with the manifest itself. To restore any backed-up skill, move it back from `<ide dir>/.ai-coding-stack-backups/<timestamp>/` into `<skills dir>/`.

### 2. Initialize Any Repository with `init-agent-md`
Inside a project repository, invoke the generator skill:
```text
/init-agent-md
```
It will inspect the repo, discover your installed skills, check for direct IDE built-in overlaps (like `/grill-me`), show you a preview, and write/update `AGENTS.md` (plus an optional 1-line `CLAUDE.md` containing `@AGENTS.md`).

### 3. Optional: Personal Communication Style
Personal chat-tone rules are kept out of shared repo `AGENTS.md` files and stored in `templates/COMMUNICATION_STYLE.md`. Copy it into your IDE's global user rules (e.g., `~/.gemini/GEMINI.md`, `~/.claude/CLAUDE.md`) or into a specific project folder whenever you want it applied.

### 4. Day-to-Day Prompting
- Run `/stack-help` anytime to see your installed skills (or `/stack-help <task>` for a recommendation).
- **Deterministic checks live in tooling:** Run `/setup-guardrails` once per TypeScript/Angular repo to configure `tsconfig.json` and official ESLint.
- **Angular repos only:** `angular-idioms` auto-matches when editing Angular code.
- **All other workflows stay out of your way** until needed (`diagnosing-bugs` is scoped in `AGENTS.md` to hard/flaky bugs; everything else is manual-only via `/<skill-name>`, or `$<skill-name>` in Codex) — zero shortcut bloat in `AGENTS.md`.

### 5. Adding a New Guardrail Checklist
Drop a `<name>.md` checklist into `skills/setup-guardrails/references/languages/` or `skills/setup-guardrails/references/frameworks/` covering official compiler/lint tooling for that stack.

### 6. Updating Upstream Skills
Upstream refs are pinned on purpose: whatever is installed becomes part of every agent session's instructions.
1. Review what changed upstream since the pinned ref, e.g. `https://github.com/backnotprop/pstack/compare/<old-ref>...main`.
2. Bump the pinned commit SHA in `stack.conf` (shared by both `install.sh` and `install.ps1`).
3. Re-run the installer.

---

## How `init-agent-md` Generates `AGENTS.md`

`init-agent-md` dynamically scans installed `SKILL.md` frontmatter (and `references/**/*.md` files) rather than hardcoding skill names, keeping the generated `AGENTS.md` under ~25 lines:

### 1. Coding Guardrails & Auto-Match (In `AGENTS.md`)
- **3-line `## Coding Guardrails`:** Keep designs simple/proportional, avoid obvious comments, and stop stacking patches after 2–3 failed fixes.
- **Auto-Match (only if relevant to the repo):** Wires `angular-idioms` on Angular repos (omitted on non-Angular repos).

### 2. On-Demand Workflows (Not Duplicated in `AGENTS.md`)
Invoked via `/<skill-name>` (`$<skill-name>` in Codex) and discoverable anytime via `/stack-help` — kept out of `AGENTS.md` to save tokens on every turn. All of these ship with `disable-model-invocation: true` except `diagnosing-bugs` (scoped in `AGENTS.md` to hard/flaky bugs):
- `how`, `why`, `teach`
- `technical-writing`, `unslop`
- `clarify`
- `tdd`
- `diagnosing-bugs`
- `handoff`
- `audit-architecture`, `setup-guardrails`

### 3. IDE Built-in Overlap Check (Prompted Per Repo)
Because different AI IDEs ship different built-in commands, `init-agent-md` checks for any overlapping built-ins for your target IDE, shows a brief side-by-side comparison, and asks whether to use the **IDE built-in only**, the **installed skill only**, or **both**.

*(Skills like `handoff` are distinct from `/compact`, so they don't need an either/or prompt.)*

### 4. Repo-Aware Filtering & Idempotent Updates
- Excludes skills and references that don't apply to the current repo (e.g., omits `angular-idioms` on a non-Angular repo) and lists exclusions so you can override.
- Preserves any custom project rules already in `AGENTS.md` and only updates the `## Skills` section on re-runs.
