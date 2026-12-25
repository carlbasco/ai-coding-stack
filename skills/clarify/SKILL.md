---
name: clarify
description: >-
  Only run when explicitly asked to clarify, align, sharpen, or reframe a
  prompt, goal, or problem statement before starting work (e.g., when
  requirements are vague, high-stakes, or in an unfamiliar domain).
disable-model-invocation: true
---

# Clarify Before Acting

Do not write code or edit files yet. Pick only the lens(es) below that fit the
user's prompt (or the specific lens they requested), keep output concise, and
wait for confirmation before executing.

## Lens 1: Align (Default — always run unless skipped)
- Restate the user's goal, constraints, and non-goals in plain, concrete terms.
- Call out any hidden assumptions or ambiguities that would change the approach.

## Lens 2: Sharpen (Use when the prompt is rough or high-stakes)
Deepen rigor without expanding scope:
- Name what an experienced engineer would check or verify that wasn't explicitly asked.
- Point to raw primary sources (code, specs, logs) instead of assumptions.
- Define objective verification criteria (what concrete output proves it's done).

## Lens 3: Reframe (Use when the domain or terminology is unfamiliar)
Close vocabulary gaps before designing:
- Scan relevant repo context if present.
- Surface 5–8 precise industry terms, patterns, or cross-domain parallels that
  change how the problem should be solved.
- Rewrite the problem statement using that sharper terminology.

## Output
End with a tightened version of the task/prompt and ask:
*"Ready to proceed with this, or want to adjust anything?"*
