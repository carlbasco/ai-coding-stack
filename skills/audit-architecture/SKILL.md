---
name: audit-architecture
description: >-
  Only run when explicitly asked to audit architecture. Performs a
  non-destructive survey of a target subsystem or recent git-churn hotspots for
  shallow modules, pass-through layers, and weak seams, then outputs a report
  (Markdown in chat by default, or optional Markdown file / Tailwind + Mermaid
  HTML report) of high-leverage deepening refactors.
disable-model-invocation: true
---

# Audit Codebase Architecture

Survey the codebase for structural decay and propose high-leverage **deepening** refactors. **Do not edit any production code** during this survey.

## Core Design Vocabulary (Inline)
- **Deep module:** Small, simple interface hiding substantial complexity (high leverage).
- **Shallow module:** Interface is nearly as complex as its implementation (pass-through wrappers, 1-to-1 `Service`/`ServiceImpl`, thin adapters that add indirection without hiding anything).
- **Seam:** A clean boundary where behavior can be changed, swapped, or tested without editing callers.
- **Locality:** Related decisions and invariants live together instead of being scattered across multiple files.

## Step 1: Scope & Codebase Survey
- If the user named a subsystem, directory, or pain point, scope the scan there.
- Otherwise, use recent `git log` churn (`git log --since="90 days ago" --name-only --pretty=format:`, falling back to the last 50 commits if empty) to locate the most actively changing hotspots, then map the module structure around them. (If the repo has no git history, survey the overall module structure directly.)

## Step 2: Identify Candidates & Apply the Deletion Test
Look for:
- Shallow pass-through layers or single-caller wrappers
- Logic scattered across multiple files that always change together (low locality)
- Leaky abstractions where callers must know internal details to use a module safely (including "compensating comments" warning callers about fragile call ordering or hidden invariants)
- Untestable tangles missing a clean seam (e.g., business logic glued directly to I/O or framework code)

Filter every candidate through the **Deletion Test**:
> *"If we delete, merge, or deepen this module, does complexity collapse behind a smaller interface—or does it just scatter across callers?"*

Drop any candidate that only moves complexity around without reducing it. Rank the top **3–5 highest-leverage** opportunities.

## Step 3: Present the Report
Choose the output format based on what the user requested:
- **Default (in chat):** Output a concise Markdown + Mermaid report directly in chat.
- **Markdown file (`md file`):** Write the Markdown + Mermaid report to a file (default: OS temp dir, e.g. `/tmp/architecture-audit-<repo>.md`, or a user-specified path) and share the path.
- **HTML report (`html`):** Write a single HTML file (Tailwind CSS and Mermaid via CDN, with clean candidate cards, recommendation badges, and before/after Mermaid diagrams) to the OS temp dir (e.g. `/tmp/architecture-audit-<repo>.html`, or a user-specified path) and share the path so the user can open it in a browser.

Include for each candidate:
1. **Title & Recommendation** (`Strong` / `Worth exploring` / `Speculative`)
2. **Hotspot Files** (exact paths)
3. **The Friction** — What makes this shallow, leaky, or hard to change/test
4. **Proposed Deepening** — Concrete interface/seam change + a short **before/after Mermaid diagram** when structural
5. **Trade-offs / Risks** — What callers or tests are affected

## Step 4: Wait for User Pick
End by asking:
*"Which candidate (if any) would you like to drill into and plan? I won't modify any code until you pick one."*

Once the user picks a candidate, surface the 2–3 key design trade-offs, boundary constraints, and test seams to align on before switching to implementation.
