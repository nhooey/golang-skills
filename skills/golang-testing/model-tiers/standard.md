<!-- tier: standard -->

# Go testing

Deterministic Go tests using table-driven subtests, modern `testing` lifecycle hooks, `testing/synctest`, native fuzzing, and `b.Loop()` benchmarks.

## Test design and lifecycle helpers

- **Direct core tests, narrow fakes:** Test pure logic with plain values, use small in-memory fakes at I/O edges instead of heavy mock frameworks, and use `package foo_test` for API tests.
- **Modern `testing.T` hooks:** Use `t.Context()`, `t.TempDir()`, `t.Setenv()`, `t.Chdir()`, `t.Cleanup()`, `t.ArtifactDir()`, and `t.Helper()`.
- **Clear failures and test flags:** Format `got %v, want %v`, use `t.Error` for independent checks, and run `go test -race -shuffle=on -count=1 ./...`.

## Concurrency tests, fuzzing, and benchmarks

- **Deterministic concurrency (`testing/synctest`):** Wrap timer/channel concurrency tests in `synctest.Test` with `synctest.Wait()` instead of wall-clock `time.Sleep`; keep external OS I/O outside bubbles.
- **Native fuzzing (`testing.F`):** Seed with `f.Add(...)` and verify stateless invariants (round-trip, no panic) under `go test -fuzz`.
- **Modern benchmarks:** Use `for b.Loop()` (Go 1.24+) instead of `for range b.N` and manual sink variables.

## Linter-enforced invariants

- **Match `t.Parallel()` consistently across parent and subtests:** Calling `t.Parallel()` on only one level causes subtle setup/teardown ordering bugs.

## Related skills

- `golang-hygiene`: pure core boundaries and consumer-side interfaces that make code testable without mocks.
- `golang-concurrency`: goroutine lifecycles, `errgroup`, and cancellation causes tested under `-race` and `synctest`.
- `golang-performance`: analyzing benchmark runs with `benchstat` and profiling allocations with `pprof`.
- `golang-tooling`: configuring `golangci-lint` v2 and running checks in Nix derivations.
