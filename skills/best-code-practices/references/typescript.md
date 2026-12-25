# TypeScript Idioms (`best-code-practices`)

Apply alongside `../SKILL.md` when writing or refactoring `.ts` / `.tsx` files. (Mechanical checks like `no-explicit-any` and `switch-exhaustiveness-check` should also be enforced in ESLint/Biome.)

| Practice | Rule |
| :--- | :--- |
| **Discriminated unions** | Tag variants with a literal discriminant (`kind` / `status`). Prefer unions of objects over objects of unions. |
| **Branded types** | Brand domain IDs/units (`string & { readonly __brand: "UserId" }`) created only via a boundary parser/guard—never via `as`. |
| **Constructive modeling** | Shape types so illegal values cannot be constructed (e.g., `[T, ...T[]]` for non-empty arrays, `{ startMs, durationMs }` for ranges). |
| **Simplest total type** | Keep `T[]` if every operation is total; upgrade to stricter types only when the loose type forces `!`, `as`, or impossible-state throws. |
| **Schemas before guards** | Parse `unknown` inputs with the repo's schema library (Zod/Valibot/ArkType) and infer types (`z.infer`) rather than hand-writing property guards. |
| **Single source of truth** | Derive literal unions from `as const` arrays/objects (`typeof ROLES[number]`) or runtime schemas—never duplicate lists. |
| **Narrowing hierarchy** | Prefer in order: discriminant `switch` → `in` → `typeof`/`instanceof` → honest type guard → `as` (last resort, only after proof). |
| **Honest type guards** | Name guards `isX`/`hasX` and verify *every* claim they assert; a partial guard is worse than `as`. |
| **`satisfies` over `as`** | Validate object shapes with `satisfies` to preserve exact literal types without widening. |
| **Exhaustiveness** | Add `const _exhaustive: never = x;` in `default` switch arms so new union variants fail at compile time. |
| **Nullability hygiene** | Do not hide `\| null` or `\| undefined` inside base type aliases (`type User = ...`). Make nullability explicit at call sites and narrow at the perimeter. |
| **Precise strings** | Prefer literal unions, template literal types (`` `/${string}` ``), or `keyof T` over raw `string`. |
| **API signatures** | Accept liberal/immutable inputs (`readonly T[]`), return strict concrete types, relate input generics to outputs (`<T, K extends keyof T>(obj: T, key: K): T[K]`), and annotate return types on exported boundaries while letting internal helpers infer. |
