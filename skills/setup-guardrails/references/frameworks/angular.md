# Angular Guardrails (`setup-guardrails`)

Apply alongside `../languages/typescript.md`. Official `tsconfig.json` (`angularCompilerOptions`), official `angular-eslint`, and built-in ESLint rules only. No third-party plugins.

## `tsconfig.json` (`angularCompilerOptions`)

| Flag | Min Angular | Suggested | What It Prevents |
| :--- | :---: | :---: | :--- |
| `strictTemplates` | v14+ | On | Untyped template bindings, missing `@for` `track` clauses |
| `strictInjectionParameters` | v14+ | On | Untyped or unresolvable DI parameters |
| `strictInputAccessModifiers` | v14+ | On | Template binding to `private`/`protected` inputs |
| `strictStandalone` | v19+ | Optional | Disallows `standalone: false` / legacy `NgModules` |

## Official ESLint — TypeScript (`**/*.ts`)

| Rule | Min `angular-eslint` | Suggested | Scope / Config Notes | What It Prevents |
| :--- | :---: | :---: | :--- | :--- |
| `@angular-eslint/no-empty-lifecycle-method` | v14+ | `error` | `**/*.ts` | Boilerplate empty `ngOnInit()` |
| `@angular-eslint/prefer-on-push-component-change-detection` | v14+ | `error` (new) / `warn` (legacy) | `**/*.ts` | Default change detection overhead |
| `no-restricted-imports` (`UntypedForm*`) | v14+ | `error` | `**/*.ts` — ban `UntypedFormGroup`, `UntypedFormControl`, `UntypedFormBuilder`, `UntypedFormArray` from `@angular/forms` | Untyped reactive forms |
| `no-restricted-imports` (`HttpClient`) | v14+ | `error` | `**/*.component.ts` — ban `HttpClient` from `@angular/common/http` *(repeat the base `**/*.ts` `UntypedForm*` paths in this block—ESLint replaces rather than merges `no-restricted-imports` across blocks)* | Leaking HTTP calls into UI components |
| `no-restricted-syntax` (`detectChanges`) | v14+ | `warn` | `**/*.ts` (excluding `**/*.spec.ts`, `**/*.test.ts`) — selector `CallExpression[callee.property.name='detectChanges']` | Manual change-detection hacks |
| `@angular-eslint/prefer-standalone` | v18.2+ | `error` (v19+) / `warn` (v18.2+) | `**/*.ts` | Legacy `NgModule` sprawl |
| `@angular-eslint/prefer-inject` | v19.6+ | `warn` | `**/*.ts` | Verbose constructor DI |
| `@angular-eslint/prefer-signals` | v19+ | `warn` | `**/*.ts` | Legacy `@Input()`, `@ViewChild()`, `@ContentChild()` |

## Official ESLint — Templates (`**/*.html`)

| Rule | Min `angular-eslint` | Suggested | What It Prevents |
| :--- | :---: | :---: | :--- |
| `@angular-eslint/template/prefer-self-closing-tags` | v16.2+ | `warn` | Verbose empty component tags |
| `@angular-eslint/template/prefer-control-flow` | v17+ | `error` | Legacy `*ngIf` / `*ngFor` / `*ngSwitch` |

*(Do not enable `@angular-eslint/template/no-call-expression` on Signal codebases: the template parser lacks TypeScript type info and flags signal reads like `user()` unless a naming prefix/suffix is enforced. Rely on `angular-idioms` to avoid impure method calls in templates.)*
