# Angular Guardrails (`setup-guardrails`)

Apply alongside `../languages/typescript.md`. Official `tsconfig.json` (`angularCompilerOptions`), official `angular-eslint`, and built-in ESLint rules only. No third-party plugins.

## `tsconfig.json` (`angularCompilerOptions`)

| Flag | Min Angular | Suggested | What It Prevents |
| :--- | :---: | :---: | :--- |
| `strictTemplates` | v14+ | On (already the default in v22+) | Untyped template bindings, invalid types in template expressions (including `@for` `track` expressions) |
| `strictInjectionParameters` | v14+ | On | Untyped or unresolvable DI parameters |
| `strictInputAccessModifiers` | v14+ | On | Template binding to `private`/`protected` inputs |
| `strictStandalone` | v19+ | Optional | Components, directives, and pipes that are not standalone (`standalone: false`) |

## Official ESLint — TypeScript (`**/*.ts`)

| Rule | Min `angular-eslint` | Suggested | Scope / Config Notes | What It Prevents |
| :--- | :---: | :---: | :--- | :--- |
| `@angular-eslint/no-empty-lifecycle-method` | v14+ | `error` | `**/*.ts` | Boilerplate empty `ngOnInit()` |
| `@angular-eslint/prefer-on-push-component-change-detection` | v14+ | `error` (new) / `warn` (legacy) | `**/*.ts`. In v22+, OnPush is the default and the rule only reports components that opt out of it | Default change detection overhead |
| `no-restricted-imports` (`UntypedForm*`) | Angular v14+ | `error` | `**/*.ts` — ban `UntypedFormGroup`, `UntypedFormControl`, `UntypedFormBuilder`, `UntypedFormArray` from `@angular/forms` | Untyped reactive forms |
| `no-restricted-imports` (`HttpClient`) | Angular v14+ | `error` | `**/*.component.ts` — ban `HttpClient` from `@angular/common/http` *(repeat the base `**/*.ts` `UntypedForm*` paths in this block—ESLint replaces rather than merges `no-restricted-imports` across blocks)* | Leaking HTTP calls into UI components |
| `no-restricted-syntax` (`detectChanges`) | Angular v14+ | `warn` | `**/*.ts` (excluding `**/*.spec.ts`, `**/*.test.ts`) — selector `CallExpression[callee.property.name='detectChanges']` | Manual change-detection hacks |
| `@angular-eslint/prefer-standalone` | v17.3+ | `error` (v19+) / `warn` (v17.3+) | `**/*.ts` | Legacy `NgModule` sprawl |
| `@angular-eslint/prefer-inject` | v19.6+ | `warn` | `**/*.ts` | Verbose constructor DI |
| `@angular-eslint/prefer-signals` | v19+ | `warn` | `**/*.ts` | Legacy `@Input()`, `@ViewChild()`, `@ContentChild()` |

## Official ESLint — Templates (`**/*.html`)

| Rule | Min `angular-eslint` | Suggested | What It Prevents |
| :--- | :---: | :---: | :--- |
| `@angular-eslint/template/prefer-self-closing-tags` | v16.2+ | `warn` | Verbose empty component tags *(exclude `**/index.html` or scope to `**/*.component.html`—`<app-root />` is invalid HTML5 in `index.html`)* |
| `@angular-eslint/template/prefer-control-flow` | v17.1+ | `error` | Legacy `*ngIf` / `*ngFor` / `*ngSwitch` |

*(Do not enable `@angular-eslint/template/no-call-expression` on Signal codebases: the template parser lacks TypeScript type info and flags signal reads like `user()` unless a naming prefix/suffix is enforced. Catch impure template method calls in code review instead.)*
