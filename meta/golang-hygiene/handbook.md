# Go hygiene

Idiomatic Go design grounded in a pure core over explicit values, narrow consumer-side interfaces, inspectable errors, and modern standard-library helpers.

## Package design and boundaries

- **Pure core, thin shell:** Keep domain logic in pure functions taking and returning values, and push filesystem, network, clock, and environment I/O to edge adapters behind small consumer-defined interfaces.
  Accept injected dependencies as parameters or struct fields rather than reading globals.
- **Define interfaces at the consumer:** Declare small 1-3 method interfaces in the package that consumes them and return concrete struct types from constructors.
  Verify concrete compliance with `var _ Interface = (*Impl)(nil)` when a type must satisfy an external contract.
- **Avoid `init()` and mutable package globals:** Prefer explicit constructors and dependency wiring in `main` so startup order, error handling, and parallel tests stay deterministic.
  Reserve `init()` strictly for side-effect-free registration required by standard APIs such as SQL drivers.
- **Data over control flow:** Replace three or more repeated predicate branches or parallel slices with a lookup map or struct slice table.
- **Zero values and boundary copies:** Make structs usable at their zero value when practical, declare empty slices with `var s []T` instead of `[]T{}`, and clone incoming or outgoing slices and maps (`slices.Clone`, `maps.Clone`) at ownership boundaries so callers cannot mutate internal state.
  Avoid pointers to interfaces and avoid embedding types in public structs when doing so leaks unintended methods.
- **Avoid package-name stutter and grab-bag packages:** Name packages with short singular nouns (never `util`, `common`, or `helpers`), keep initialisms uniform (`userID`, `HTTPClient`), and omit the package name from exported symbols (`config.Load`, not `config.LoadConfig`).

## Errors as values

- **Wrap with `%w` and inspect via `errors.Is` / `errors.AsType`:** Add concise lowercase context without trailing punctuation (`fmt.Errorf("load config %s: %w", path, err)`), and use `%v` instead of `%w` when deliberately hiding an internal dependency error at an API boundary.
  Inspect error chains with `errors.Is` and `errors.AsType[*MyError](err)` (Go 1.26+; fall back to `errors.As` on older `go.mod` toolchains) instead of `==` or type assertions.
- **Handle errors once and never panic on runtime input:** Either return an error to the caller or log and handle it at the boundary—never log and return the same error; reserve `panic` for truly unreachable programmer invariants and use `errors.Join` when combining cleanup failures.
- **Guard clauses and explicit `err != nil` checks:** Check returned `error` values with `if err != nil` and use early returns to keep the happy path unindented.

## Modern standard library and data

- **Prefer Go 1.21-1.26 stdlib idioms:** Use `slices`, `maps`, `cmp.Or`, `min`/`max`, `clear`, `strings.Cut`/`CutPrefix`/`CutSuffix`, `iter.Seq` / `iter.Seq2` (`strings.SplitSeq`, `strings.Lines`), `omitzero` JSON struct tags for zero-value structs such as `time.Time`, and `any` instead of `interface{}`.
  Drop legacy Go <1.22 loop-variable shadow copies (`v := v`).
- **Baseline `gofmt` and Go 1.22 loop scoping:** Format Go code with `gofmt` using tabs and rely on per-iteration loop variable scoping introduced in Go 1.22.

## Linter-enforced invariants

- **`golang.errcheck`** (`golangci-lint`)
  - **Check every returned error and type assertion:** Handle or explicitly document failures instead of discarding them silently.
- **`golang.errorlint`** (`golangci-lint`)
  - **Wrap and match errors consistently:** Use `%w` in `fmt.Errorf` and inspect chains with `errors.Is`/`errors.As` instead of `==` or type assertions.
- **`golang.nilerr`** (`golangci-lint`)
  - **Never return `nil` when `err != nil`:** If an error is intentionally ignored after recovery, document why explicitly instead of masking it.
- **`golang.nilnil`** (`golangci-lint`)
  - **Avoid returning `(nil, nil)`:** Return a sentinel error such as `ErrNotFound` or a `(T, bool)` signature so callers do not dereference nil results.
- **`golang.exhaustive`** (`golangci-lint`)
  - **Keep enum `switch` statements exhaustive:** Handle every defined enum constant or provide an explicit `default` error branch.
- **`golang.modernize`** (`golangci-lint`)
  - **Use modern stdlib helpers:** Prefer `slices`, `maps`, `min`/`max`, `any`, and `strings.Cut` over hand-rolled loops.
- **`golang.copyloopvar`** (`golangci-lint`)
  - **Drop redundant loop copies:** Omit `v := v` loop-variable shadows on Go 1.22+.
- **`golang.intrange`** (`golangci-lint`)
  - **Use integer range loops:** Prefer `for i := range n` over three-clause integer loops on Go 1.22+.
- **`golang.revive`** (`golangci-lint`)
  - **Follow idiomatic naming and control flow:** Keep receiver types consistent, avoid stutter, and simplify control flow.
- **`golang.gocritic`** (`golangci-lint`)
  - **Avoid common Go footguns:** Guard against append-to-different-slice aliasing and suspicious boolean logic.

## Related skills

- `golang-concurrency`: goroutine lifecycles, `context.Context`, `errgroup`, channels, and mutexes.
- `golang-testing`: table-driven tests, `testing/synctest`, fuzzing, and benchmarks.
- `golang-http-services`: `net/http` servers/clients, `log/slog`, `database/sql`, and `os.Root`.
- `golang-performance`: `pprof`, `benchstat`, escape analysis, and allocation tuning.
- `golang-tooling`: `go.mod`, `golangci-lint` v2, `govulncheck`, and Nix `buildGoModule`.
