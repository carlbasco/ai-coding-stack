---
name: setup-guardrails
description: >-
  Only run when explicitly asked to audit or configure strict compiler flags
  (tsconfig.json) and official ESLint rules for the current repository, letting
  the user pick which rules to include as error or warn.
disable-model-invocation: true
---

# Setup Compiler & Lint Guardrails

Interactively audit and append official compiler and lint guardrails for this repository. Do **not** modify any config file until Step 4 is confirmed by the user.

## Step 1: Detect Stack, Versions & Existing Config
Inspect the repository root (and workspace config if monorepo):
1. Read `package.json` to detect installed versions of `typescript`, `@angular/core`, `eslint`, `typescript-eslint` (or `@typescript-eslint/eslint-plugin`), and `angular-eslint` (or `@angular-eslint/*`).
2. Read existing compiler and lint configs:
   - `tsconfig.json` (and `tsconfig.app.json` / `tsconfig.base.json` if present)
   - `eslint.config.mjs` / `eslint.config.js` / `eslint.config.ts` (flat config) or `.eslintrc.*` (legacy)
3. Note whether ESLint (`eslint`, `typescript-eslint` / `@typescript-eslint/eslint-plugin`, `angular-eslint` / `@angular-eslint/*`) is installed, whether it uses flat config or legacy config, and whether type-checked linting (`parserOptions.projectService` or `parserOptions.project`) is enabled. If ESLint (or the relevant official ESLint plugin) is not installed, skip the ESLint section in Steps 2–4 and audit `tsconfig.json` only.

## Step 2: Load Matching Reference Checklists
Load only the files under this skill's `references/` directory that match this repository's detected stack:
- `references/languages/<lang>.md` (e.g., `references/languages/typescript.md`)
- `references/frameworks/<framework>.md` (e.g., `references/frameworks/angular.md`)

If no matching reference files exist for the detected stack, tell the user which languages/frameworks currently have checklists under this skill's `references/` directory and stop without modifying any files.

Filter the combined checklists:
- **Exclude** any flag or rule requiring a newer compiler, framework, or ESLint plugin version (`typescript`, `@angular/core`, `typescript-eslint` / `@typescript-eslint/eslint-plugin`, `angular-eslint` / `@angular-eslint/*`) than what is installed in `package.json`.
- **Exclude** flags and rules that are already configured at the same or stricter level (note them briefly as already active).
- **Stick to official tooling only** (`tsconfig.json`, built-in ESLint, `typescript-eslint`, `angular-eslint`). Do not recommend or install third-party lint plugins.
- If a rule requires type-checked linting (`projectService: true` or `parserOptions.project`) and the repo doesn't have it enabled yet, mark it clearly so the user knows.

## Step 3: Present Selectable Checklist
Show a concise preview grouped into two sections:
1. **`tsconfig.json` Compiler Flags** (On / Skip) — flag name, what it prevents, and whether it's recommended on or optional for legacy repos.
2. **Official ESLint Rules** (`error` / `warn` / Skip) — rule name, target file glob (`.ts`, `*.component.ts`, `.html`), suggested severity (`error` or `warn`), and what it prevents.

Ask the user:
- Which flags/rules to include or skip
- Any `error` ↔ `warn` severity overrides

## Step 4: Merge Cleanly (Idempotent)
After confirmation:
- **Merge, never overwrite:** Preserve all existing compiler options, plugins, ignores, and custom rules in `tsconfig.json` and the ESLint config.
- Match the repository's existing config style (flat config vs. legacy `.eslintrc.*`, formatting, quotes, trailing commas).
- If `no-restricted-imports` or `no-restricted-syntax` already exists in a block, append new entries instead of replacing existing ones. When a narrower glob (e.g. `**/*.component.ts`) also defines either rule, **repeat** the broader `**/*.ts` entries inside that narrower block (ESLint replaces rather than merges rule options across overlapping blocks).
- **Type-checked linting:** If the user selects type-checked rules and it is not yet enabled, configure `languageOptions.parserOptions.projectService: true` (flat config + `typescript-eslint` v8+) or `parserOptions.project` (legacy `.eslintrc.*` / older `typescript-eslint`), scoped strictly to `**/*.ts` / `**/*.tsx` so JS config files do not error.
- **Multi-tsconfig Angular workspaces:** Put `angularCompilerOptions` in the Angular project's `tsconfig.json` (not a shared monorepo `tsconfig.base.json`) and verify `tsconfig.app.json` does not override the chosen flags.

## Step 5: Optional Verification
Offer to run the repository's typecheck and lint commands (e.g., `tsc --noEmit`, `ng lint`, or `npm run lint`) so the user can see any newly surfaced errors or warnings immediately. For Angular, use `ng build` as the typecheck: plain `tsc` does not check templates, and a root `tsconfig.json` with `"files": []` makes `tsc --noEmit` pass without checking any app code.
