---
name: angular-idioms
description: >-
  Version-aware Angular idioms (v14–v20+) and high-signal guardrails against
  common AI Angular mistakes (Signals/RxJS boundaries, subscription cleanup,
  template performance, and change-detection hacks).
---

# Angular Idioms

Apply when writing or refactoring Angular code.

> **Version Rule:** Always check `@angular/core` in `package.json` before choosing APIs, and never emit primitives newer than the project's Angular version.

## High-Signal Rules

- **Signals vs. RxJS boundary:** Use Signals (when available) for synchronous/UI state and RxJS for async coordination, cancellation, debouncing, and event streams. Bridge with `toSignal()` instead of copying values into fields inside `.subscribe()`. **Never derive state inside `effect()`**—use `computed()` and reserve `effect()` strictly for external side effects. Always update signal arrays/objects immutably (`.update(xs => [...xs, x])`).
- **Subscription cleanup:** Place `takeUntilDestroyed()` (v16+) or `takeUntil(this.destroy$)` (v14–15) **last** in `.pipe()` (after `switchMap`/`shareReplay`).
- **Mutations vs. reads:** Use `exhaustMap` (or `concatMap`) for form submits and mutations—don't default to `switchMap`, which cancels in-flight writes.
- **No fake enterprise layers:** Don't create 1-to-1 `Facade` + `Repository` + `Store` layers for simple CRUD, and don't add NgRx for local UI state. Scope state to the lowest lifetime that needs it (component → route-scoped service → root service).
- **Thin templates:** Never call impure component methods in templates (`{{ getTotal() }}`); derive values in `computed()` signals or pure pipes.
- **No `setTimeout` / `detectChanges()` hacks:** Never paper over `ExpressionChangedAfterItHasBeenCheckedError` or DOM timing bugs with `setTimeout(..., 0)` or manual `ChangeDetectorRef.detectChanges()`. Fix the underlying state flow.

## Version-Specific Idioms

| Angular Version | Idioms to Use |
| :--- | :--- |
| **v14 – v15** | Typed Reactive Forms, `inject()`, functional route guards (`CanActivateFn` / `CanMatchFn`), standalone components (stable in v15), and `takeUntil(this.destroy$)` + `ngOnDestroy` for manual subscriptions. |
| **v16** | `takeUntilDestroyed()` (`@angular/core/rxjs-interop`), `withComponentInputBinding()` for route params, `afterNextRender()` / `afterRender()`, and `toSignal()` to bridge Observables into templates. |
| **v17 – v18** | Built-in control flow (`@if`, `@for`, `@switch`), `@defer` for heavy below-the-fold widgets, signal `input()` / `output()` / `model()` / `viewChild()` / `contentChild()`, and `computed()` for derived state. |
| **v19 – v20+** | Standalone by default (omit redundant `standalone: true`), `linkedSignal()` for local state that resets when a source changes, `resource()` / `rxResource()` / `httpResource()` (v19.2+, experimental) for declarative async loading, `afterEveryRender()` (v20+), and zoneless-ready `OnPush` + Signals everywhere. Expose `asReadonly()` on service-owned signals. |
