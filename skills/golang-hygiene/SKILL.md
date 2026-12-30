---
applies_to:
  - '**/*.go'
description: Load when writing or reviewing Go packages, errors, interfaces, or types; not for concurrency or tests.
name: golang-hygiene
tags:
  - golang
  - style
  - architecture
  - errors
---

# Go hygiene

Idiomatic Go design grounded in a pure core over explicit values, narrow consumer-side interfaces, inspectable errors, and modern standard-library helpers.

## Package design and boundaries

- **Pure core, thin shell:** Keep domain logic in pure functions taking and returning values, and push filesystem, network, clock, and environment I/O to edge adapters behind small consumer-defined interfaces.
  Accept injected dependencies as parameters or struct fields rather than reading globals.
- **Consumer-side interfaces:** Define small interfaces in the consuming package, return concrete structs, and verify with `var _ I = (*T)(nil)`.
- **No `init()` or mutable globals:** Wire dependencies explicitly in constructors instead of package-level mutable state.
- **Data over control flow:** Replace 3+ similar branches or parallel slices with a map or struct table.
- **Zero values and boundary copies:** Make structs usable at their zero value when practical, declare empty slices with `var s []T` instead of `[]T{}`, and clone incoming or outgoing slices and maps (`slices.Clone`, `maps.Clone`) at ownership boundaries so callers cannot mutate internal state.
  Avoid pointers to interfaces and avoid embedding types in public structs when doing so leaks unintended methods.
- **No stutter or grab-bag packages:** Use singular package nouns (no `util`/`common`), uniform initialisms (`userID`), and non-stuttering names (`config.Load`).

## Errors as values

- **Wrap with `%w` and inspect via `errors.Is` / `errors.AsType`:** Add concise lowercase context without trailing punctuation (`fmt.Errorf("load config %s: %w", path, err)`), and use `%v` instead of `%w` when deliberately hiding an internal dependency error at an API boundary.
  Inspect error chains with `errors.Is` and `errors.AsType[*MyError](err)` (Go 1.26+; fall back to `errors.As` on older `go.mod` toolchains) instead of `==` or type assertions.
- **Handle once, no runtime panic:** Return or handle an error once (never both), combine deferred close errors with `errors.Join`, and never `panic` on runtime input.

## Modern standard library and data

- **Prefer Go 1.21-1.26 stdlib idioms:** Use `slices`, `maps`, `cmp.Or`, `min`/`max`, `clear`, `strings.Cut`/`CutPrefix`/`CutSuffix`, `iter.Seq` / `iter.Seq2` (`strings.SplitSeq`, `strings.Lines`), `omitzero` JSON struct tags for zero-value structs such as `time.Time`, and `any` instead of `interface{}`.
  Drop legacy Go <1.22 loop-variable shadow copies (`v := v`).

## Linter-enforced invariants

- **Check every returned error and type assertion:** Handle or explicitly document failures instead of discarding them silently.
- **Wrap and match errors consistently:** Use `%w` in `fmt.Errorf` and inspect chains with `errors.Is`/`errors.As` instead of `==` or type assertions.
- **Never return `nil` when `err != nil`:** If an error is intentionally ignored after recovery, document why explicitly instead of masking it.
- **Avoid returning `(nil, nil)`:** Return a sentinel error such as `ErrNotFound` or a `(T, bool)` signature so callers do not dereference nil results.
- **Keep enum `switch` statements exhaustive:** Handle every defined enum constant or provide an explicit `default` error branch.
- **Use modern stdlib helpers:** Prefer `slices`, `maps`, `min`/`max`, `any`, and `strings.Cut` over hand-rolled loops.
- **Drop redundant loop copies:** Omit `v := v` loop-variable shadows on Go 1.22+.
- **Use integer range loops:** Prefer `for i := range n` over three-clause integer loops on Go 1.22+.
- **Follow idiomatic naming and control flow:** Keep receiver types consistent, avoid stutter, and simplify control flow.
- **Avoid common Go footguns:** Guard against append-to-different-slice aliasing and suspicious boolean logic.

## Related skills

- `golang-concurrency`: goroutine lifecycles, `context.Context`, `errgroup`, channels, and mutexes.
- `golang-testing`: table-driven tests, `testing/synctest`, fuzzing, and benchmarks.
- `golang-http-services`: `net/http` servers/clients, `log/slog`, `database/sql`, and `os.Root`.
- `golang-performance`: `pprof`, `benchstat`, escape analysis, and allocation tuning.
- `golang-tooling`: `go.mod`, `golangci-lint` v2, `govulncheck`, and Nix `buildGoModule`.
