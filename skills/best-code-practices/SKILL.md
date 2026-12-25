---
name: best-code-practices
description: >-
  Universal, non-lintable software design and code quality practices (boundary
  parsing, state modeling, nullability, API clarity, and comment hygiene), with
  per-language idioms in references/<language>.md.
---

# Universal Code Practices

Apply these design principles whenever writing or refactoring non-trivial code. These focus on judgment calls that linters cannot enforce.

> **Language Idioms Rule:** Always read the matching language file in `references/` if one exists for the language you are editing (e.g., `references/typescript.md`). When a universal principle conflicts with strong language idioms (such as Go's `(T, error)` and zero-values, or Rust's compiler-enforced `Option`/`Result`), **follow the language's idioms**.

## Core Principles

1. **Parse at boundaries, trust the core**
   - Validate and parse untrusted external input (HTTP, CLI, env, files, third-party APIs) once at the system edge into trusted internal types/structures.
   - Inside core logic, trust internal types instead of repeating defensive checks.

2. **Make illegal states unrepresentable**
   - Model mutually exclusive states as distinct variants instead of a single object with bags of optional flags/fields.

3. **Push nullability to the perimeter**
   - Resolve `null`/`undefined`/`None`/`nil` once at the edge so core helpers operate on clean, non-null values.

4. **No magic sentinel values**
   - Do not overload `-1`, `0`, or `""` to mean "not found", "unset", or "unlimited." Use an explicit absent/variant representation.

5. **Avoid ambiguous repeated parameters**
   - When a function takes multiple adjacent parameters of the same primitive type (e.g., `resize(800, 600, true, false)`), prefer an options object, struct, or named arguments.

6. **Single source of truth**
   - Derive types, schemas, and constant unions from one canonical definition instead of maintaining duplicate lists that drift.

7. **Don't couple coincidentally similar models**
   - Keep distinct domain boundaries separate (e.g., public API DTOs vs. database rows) even if their fields look identical today.

8. **Simplest complete design**
   - Prefer the simplest type/structure where all operations remain total and clear. Do not add extra abstractions, wrappers, or type gymnastics unless the simpler shape causes real unsafety or friction.

9. **Comment hygiene (preventative)**
   - Do **not** write comments that restate what the code or types already say.
   - Only write comments for non-obvious **why**, invariants, subtle workarounds, or explicit constraints (e.g., linter/compiler suppressions).
