# Java Idioms (`best-code-practices`)

Apply alongside `../SKILL.md` when writing or refactoring `.java` files. Mechanical checks should be enforced in Checkstyle / SpotBugs / Error Prone / Sonar.

> **Version Rule:** Always check the repo's target Java LTS version (`pom.xml`, `build.gradle`, `.sdkmanrc`, or toolchain config) before choosing syntax, and never emit features newer than the project's target version.

## Universal (Java 8+)

| Practice | Rule |
| :--- | :--- |
| **Parse at boundaries** | Validate untrusted inputs once in DTO parsers, constructors, or factory methods; core domain methods trust validated value objects without re-checking. |
| **Value objects for IDs & units** | Wrap domain primitives (`UserId`, `OrderId`, `Money`) instead of passing raw `String`/`Long` everywhere, preventing accidental swaps. |
| **Immutability by default** | Prefer immutable objects (`final` classes/fields) and defensive copies over mutable POJOs and shared mutable collections. |
| **`Optional` discipline** | Use `Optional<T>` **only** as a return type—never for fields, method parameters, or collections (return an empty collection, never `Optional<List<T>>` or `null`). |
| **No `null` or magic sentinels** | Never return `null`, `-1`, or `""` to signal absence; return `Optional<T>` or an explicit result variant. |
| **Parameter objects / builders** | Replace methods with 3+ adjacent same-type parameters (e.g., `create(String, String, String, boolean)`) with a parameter object (`record` on 17+, builder or `final` class on 8/11). |
| **Separate JPA entities & DTOs** | Never expose `@Entity` classes directly in API controllers or couple domain models to persistence annotations. Map explicitly at the boundary. |
| **No 1-to-1 `*ServiceImpl` boilerplate** | Do not create an interface + single `FooServiceImpl` class unless there is a genuine polymorphic seam or multiple implementations. |
| **Honest exceptions** | Never swallow exceptions or return `null` on failure. Distinguish expected domain failures (explicit result type or domain exception) from unexpected bugs (unchecked exception). |
| **Liberal inputs, unmodifiable outputs** | Accept general collection interfaces (`Collection<T>`, `List<T>`) when reading; return unmodifiable collections so callers cannot mutate internal state. |

## Version-Specific Idioms (By LTS)

| Target LTS | Idioms to Use |
| :--- | :--- |
| **Java 8** | Use `final` classes with `private final` fields for value objects/DTOs; `Collections.unmodifiableList(new ArrayList<>(src))` for defensive copies; `Collections.emptyList()` for empty returns; `enum` or closed abstract-class/visitor hierarchies for mutually exclusive states. |
| **Java 11+** | Prefer `List.copyOf` / `Map.copyOf` / `Set.copyOf` for defensive copies and `List.of` / `Map.of` / `Set.of` for immutable literals; use `var` only when the RHS type is obvious. |
| **Java 17+** | Use `record`s (with validation in the compact constructor) for value objects, DTOs, and parameter objects; model mutually exclusive states with `sealed interface` + `record` variants, narrowed with `instanceof` pattern matching; use switch expressions where helpful. |
| **Java 21+** | Switch exhaustively over `sealed` types with pattern matching `switch` **without** a `default` branch so adding a new variant fails at compile time; use record patterns to deconstruct variants cleanly. |
