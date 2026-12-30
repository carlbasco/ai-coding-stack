# ai-coding-stack

A lean, agent-agnostic collection of AI coding skills, `AGENTS.md` templates, and a curated skill catalog for **Gemini/Antigravity**, **Claude Code**, **Cursor**, and **Codex**.

---

## About

Curates 13 high-signal skills (4 custom + 7 from `backnotprop/pstack` + 2 from `mattpocock/skills`) built for modern frontier coding models. It skips meta-orchestrators, textbook prompt bloat, and broken upstream dependencies.

- **Tooling over prose:** Enforces mechanical rules in `tsconfig.json` and official ESLint via `/setup-guardrails` instead of repeating them in prompts.
- **Out of your way by default:** All 13 skills are installed as manual-only (`disable-model-invocation: true`, or `agents/openai.yaml` on Codex), so heavy workflows don't misfire on casual prompts. Antigravity's docs do not list this setting, so skills may still start on their own there.
- **Lean per-repo templates:** Ready-to-use ~15-line `AGENTS.md` and `COMMUNICATION_STYLE.md` templates under `templates/`—no skill routing tables.
- **Script-free setup:** See [INSTALL.md](./INSTALL.md) for agent/manual install rules.

---

## Skill Catalog (13 Skills)

### Custom Skills (4)

| Skill | Purpose |
| :--- | :--- |
| `setup-guardrails` | Manual-only interactive setup that audits `tsconfig.json` and official ESLint configs against version-aware checklists (`typescript.md`, `angular.md`), letting you pick rules as `error` or `warn`. |
| `clarify` | Pre-execution alignment skill with 3 lenses (Align, Sharpen, Reframe) to eliminate ambiguity before editing code. |
| `skill-help` | Shows a clean table of all installed skills (stack and third-party) and recommends a skill if you pass a task. |
| `audit-architecture` | Self-contained, non-destructive `git log` hotspot survey for shallow modules, leaky seams, and deepening refactors—outputs Markdown in chat by default, or an optional Markdown file / Tailwind + Mermaid HTML report (replaces `mattpocock/improve-codebase-architecture` with zero upstream dependencies). |

### From `backnotprop/pstack` (7)

Source: `https://github.com/backnotprop/pstack.git` (path: `skills/<name>`)

| Skill | Type | Purpose |
| :--- | :--- | :--- |
| `how` | Standalone | Explores a codebase/subsystem to explain *how* it works structurally. |
| `why` | Standalone | Traces git commits and PR history behind *why* code exists. |
| `teach` | Compound (`how`, `why`, `unslop`) | Step-by-step walkthrough and tutoring on an existing codebase. |
| `tdd` | Standalone | Pragmatic red-green-refactor test loop (skips brittle E2E mock churn). |
| `unslop` | Standalone *(dep)* | Strips AI clichés, filler wording, and robotic prose. |
| `technical-writing` | Compound (`unslop`) | High-standard documentation, READMEs, and technical writing. |
| `bro` | Standalone | Restates the agent's previous explanation in plain, everyday human language with zero jargon. |

<details>
<summary>What was intentionally replaced or dropped from <code>pstack</code></summary>

- `in-your-own-words`, `sharpen`, `reframe` → consolidated into `clarify`
- `typescript-best-practices` & `no-comments` → replaced by deterministic `setup-guardrails` + 3-line `## Coding Guardrails` in `AGENTS.md`
- `poteto-mode`, `poteto-help`, `setup-pstack`, and all `principle-*` skills → skipped (no heavy orchestration)
- `automate-me`, `statechart`, `figure-it-out`, `arena`, `interrogate`, `architect` → dropped (broken/dangling dependencies on dropped `poteto-mode` / `pstack-models` / `create-skill` / `show-me-your-work` / `arena`, or niche TLA+/Lean 4 tooling)
- `blast-radius`, `show-me-your-work`, `reflect`, `swarm`, `ketchup*`, `no-prose`, `correct`, `benchmark-checklist`, `*verification-skill` → skipped

</details>

### From `mattpocock/skills` (2)

Source: `https://github.com/mattpocock/skills.git`

| Skill | Path | Purpose |
| :--- | :--- | :--- |
| `diagnosing-bugs` | `skills/engineering/diagnosing-bugs` | Strict 6-phase bug & performance regression loop (forbids guessing until a red→green repro command exists). Use for hard, flaky, or non-obvious bugs. |
| `handoff` | `skills/productivity/handoff` | Compacts the current session into a portable Markdown handoff brief so a fresh agent session can pick up cleanly. |

---

## Templates

- `templates/AGENTS.example.md` — Lean, language-agnostic `AGENTS.md` template (project context + 3 coding guardrails).
- `templates/COMMUNICATION_STYLE.md` — Optional personal chat-tone rules for your agent's global user rules (e.g., `~/.gemini/config/GEMINI.md`, `~/.claude/CLAUDE.md`).
