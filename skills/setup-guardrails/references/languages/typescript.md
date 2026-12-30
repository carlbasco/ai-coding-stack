# TypeScript Guardrails (`setup-guardrails`)

Official `tsconfig.json` compiler flags and official ESLint (`typescript-eslint` + built-in ESLint) rules only. No third-party plugins.

## `tsconfig.json` (`compilerOptions`)

| Flag | Min TS | Suggested | What It Prevents |
| :--- | :---: | :---: | :--- |
| `strict` | All | On | `any` leaks, unchecked `null`/`undefined`, unsafe bindings |
| `noUncheckedIndexedAccess` | 4.1+ | On (new) / Optional (legacy) | Assuming `arr[0]` or `record[key]` is defined |
| `noImplicitOverride` | 4.3+ | On | Accidental base-class method overrides |
| `noFallthroughCasesInSwitch` | All | On | Missing `break`/`return` in `switch` |
| `noImplicitReturns` | All | On | Missing `return` on one branch of a value-returning function |
| `verbatimModuleSyntax` | 5.0+ | Optional | Ambiguous type vs. value imports |
| `exactOptionalPropertyTypes` | 4.4+ | Optional | Confusing missing keys with `{ key: undefined }` |

## Official ESLint (`**/*.ts` / `**/*.tsx`)

| Rule | Type-Checked? | Suggested | Config Notes | What It Prevents |
| :--- | :---: | :---: | :--- | :--- |
| `@typescript-eslint/no-explicit-any` | No | `error` | — | Falling back to `any` |
| `@typescript-eslint/no-non-null-assertion` | No | `error` | — | Lazy `!` instead of proper narrowing |
| `@typescript-eslint/consistent-type-assertions` | No | `error` | `{ assertionStyle: 'as', objectLiteralTypeAssertions: 'never' }` | `{ ... } as Type` object-literal casts |
| `@typescript-eslint/no-unused-vars` | No | `error` | `'no-unused-vars': 'off'`; `{ argsIgnorePattern: '^_', varsIgnorePattern: '^_' }` | Dead variables/imports left behind by edits |
| `eqeqeq` | No | `error` | `'always'` | Loose `==` / `!=` coercion bugs |
| `@typescript-eslint/no-floating-promises` | Yes | `error` | — | Unawaited async calls failing silently |
| `@typescript-eslint/no-misused-promises` | Yes | `error` | — | Passing `async` callbacks where `void` is expected |
| `@typescript-eslint/switch-exhaustiveness-check` | Yes | `error` | — | Missing union variants in `switch` |
| `@typescript-eslint/no-unsafe-assignment` | Yes | `warn` | — | `any` silently spreading via assignment |
| `@typescript-eslint/no-unsafe-member-access` | Yes | `warn` | — | `any` silently spreading via property access |
| `@typescript-eslint/no-unsafe-return` | Yes | `warn` | — | `any` silently leaking out of functions |
| `@typescript-eslint/no-unsafe-call` | Yes | `warn` | — | Calling `any`-typed values |
| `@typescript-eslint/no-unnecessary-condition` | Yes | `warn` | — | Redundant null checks & dead branches |
| `@typescript-eslint/prefer-nullish-coalescing` | Yes | `warn` | — | `\|\|` clobbering `0`, `""`, or `false` |
| `@typescript-eslint/consistent-type-imports` | No | `warn` | Angular with constructor injection: skip, or do not autofix. It can turn an injected class into a type-only import, which breaks injection. | Runtime imports for type-only symbols |
| `@typescript-eslint/no-deprecated` | Yes | `warn` | `typescript-eslint` v8.3+ | AI emitting deprecated APIs from older training data |
