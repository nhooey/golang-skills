# Go testing

Deterministic Go tests using table-driven subtests, modern `testing` lifecycle hooks, `testing/synctest`, native fuzzing, and `b.Loop()` benchmarks.

## Test design and lifecycle helpers

- **Test pure core directly and fake narrow edges:** Pass values directly into core functions without temp files or mocks, and test I/O shells against small in-memory fakes of consumer-defined interfaces rather than code-generated call-order mocks.
  Prefer external test packages (`package foo_test`) when verifying public API contracts.
- **Use modern `testing.T` lifecycle primitives:** Call `t.Context()` (Go 1.24+) instead of `context.WithCancel(context.Background())`, `t.TempDir()` for scratch files, `t.Setenv()` / `t.Chdir()` for scoped overrides (incompatible with `t.Parallel()`), `t.Cleanup()` for teardown, and `t.ArtifactDir()` (Go 1.26+, persisted via `go test -artifacts`) for diagnostic dumps.
  Mark every helper with `t.Helper()` so failure line numbers point to the caller.
- **Write diagnostic `got`/`want` messages and verify isolation:** Format assertions as `got %v, want %v` (naming the inputs) and reserve `t.Fatal` for preconditions that make continuing nonsensical, using `t.Error` to report independent assertions.
  Verify suites with `go test -race -shuffle=on -count=1 ./...` to catch data races, hidden test-order coupling, and cached false greens.
- **Baseline table-driven subtests:** Group multiple input/output cases into a slice of anonymous structs and execute each case via `t.Run(tc.name, func(t *testing.T) { ... })`.

## Concurrency tests, fuzzing, and benchmarks

- **Test concurrent timers and channels inside `synctest.Test` (Go 1.25+):** Run time-dependent concurrent code inside `synctest.Test(t, func(t *testing.T) { ... })` so virtual time advances instantaneously when all bubble goroutines are durably blocked, and call `synctest.Wait()` to synchronize assertions with zero wall-clock `time.Sleep`.
  Avoid real network sockets or external files inside a bubble because OS I/O is not durably blocked.
- **Assert invariants in `testing.F` fuzz targets:** Seed realistic edge cases with `f.Add(...)` and check general invariants (round-trip equality, no panics, bounded output, error consistency) rather than hardcoded examples.
  Keep fuzz callbacks stateless and fast so `go test -fuzz=FuzzName -fuzztime=30s` explores deep inputs cleanly.
- **Use `for b.Loop()` in benchmarks (Go 1.24+):** Prefer `for b.Loop()` over `for range b.N` because setup and teardown outside the loop are excluded automatically and the compiler preserves loop calls without manual package-level sink variables.

## Linter-enforced invariants

- **`golang.thelper`** (`golangci-lint`)
  - Call `t.Helper()` at the start of every test helper function taking `*testing.T`, `*testing.B`, or `*testing.F`.
- **`golang.tparallel`** (`golangci-lint`)
  - **Match `t.Parallel()` consistently across parent and subtests:** Calling `t.Parallel()` on only one level causes subtle setup/teardown ordering bugs.
- **`golang.usetesting`** (`golangci-lint`)
  - Use `t.Context()`, `t.TempDir()`, `t.Setenv()`, and `t.Chdir()` instead of process-global `os.*` or `context.Background()` calls in tests.

## Related skills

- `golang-hygiene`: pure core boundaries and consumer-side interfaces that make code testable without mocks.
- `golang-concurrency`: goroutine lifecycles, `errgroup`, and cancellation causes tested under `-race` and `synctest`.
- `golang-performance`: analyzing benchmark runs with `benchstat` and profiling allocations with `pprof`.
- `golang-tooling`: configuring `golangci-lint` v2 and running checks in Nix derivations.
- Smaller-model tiers: [model-tiers/standard.md](model-tiers/standard.md) and [model-tiers/compact.md](model-tiers/compact.md).
