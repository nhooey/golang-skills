<!-- tier: standard -->

# Go hygiene

Idiomatic Go design grounded in a pure core over explicit values, narrow consumer-side interfaces, inspectable errors, and modern standard-library helpers.

## Package design and boundaries

- **Pure core, thin shell:** Keep domain logic pure over values; isolate I/O behind small edge interfaces.
- **Consumer-side interfaces:** Define small interfaces in the consuming package, return concrete structs, and verify with `var _ I = (*T)(nil)`.
- **No `init()` or mutable globals:** Wire dependencies explicitly in constructors instead of package-level mutable state.
- **Data over control flow:** Replace 3+ similar branches or parallel slices with a map or struct table.
- **Zero values and boundary copies:** Clone slices and maps (`slices.Clone`, `maps.Clone`) at boundaries, prefer `var s []T`, and avoid embedding types that leak methods.
- **No stutter or grab-bag packages:** Use singular package nouns (no `util`/`common`), uniform initialisms (`userID`), and non-stuttering names (`config.Load`).

## Errors as values

- **Inspectable error wrapping:** Wrap with `%w` (or `%v` to hide internal types), keep messages lowercase without punctuation, and match chains with `errors.Is` or `errors.AsType` (`errors.As` pre-Go 1.26).
- **Handle once, no runtime panic:** Return or handle an error once (never both), combine deferred close errors with `errors.Join`, and never `panic` on runtime input.

## Modern standard library and data

- **Modern Go stdlib:** Use `slices`, `maps`, `cmp.Or`, `strings.Cut*`, `iter.Seq`, and JSON `omitzero` (Go 1.24+); drop legacy `v := v` loop copies.

## Linter-enforced invariants

- **Never return `nil` when `err != nil`:** If an error is intentionally ignored after recovery, document why explicitly instead of masking it.
- **Avoid returning `(nil, nil)`:** Return a sentinel error such as `ErrNotFound` or a `(T, bool)` signature so callers do not dereference nil results.
- **Keep enum `switch` statements exhaustive:** Handle every defined enum constant or provide an explicit `default` error branch.

## Related skills

- `golang-concurrency`: goroutine lifecycles, `context.Context`, `errgroup`, channels, and mutexes.
- `golang-testing`: table-driven tests, `testing/synctest`, fuzzing, and benchmarks.
- `golang-http-services`: `net/http` servers/clients, `log/slog`, `database/sql`, and `os.Root`.
- `golang-performance`: `pprof`, `benchstat`, escape analysis, and allocation tuning.
- `golang-tooling`: `go.mod`, `golangci-lint` v2, `govulncheck`, and Nix `buildGoModule`.
