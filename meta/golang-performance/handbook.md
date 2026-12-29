# Go performance and profiling

Measurement-driven Go optimization using `benchstat`, `pprof`, escape analysis, allocation discipline, and Go garbage collector tuning.

## Measure before optimizing

- **Validate every change with `benchstat`:** Run `go test -bench=^BenchmarkTarget$ -benchmem -count=10 ./...` before and after an optimization and compare with `benchstat old.txt new.txt`.
  Keep an optimization only when `ns/op`, `B/op`, or `allocs/op` shows a statistically significant win rather than noise (`~`).
- **Pick the profile that matches the symptom:** Capture CPU time (`-cpuprofile`), allocation volume (`-memprofile`, inspecting `alloc_objects` and `alloc_space` rather than only live `inuse_space`), lock contention (`-mutexprofile`), blocking (`-blockprofile`), or execution traces (`go test -trace` / `go tool trace`) for scheduler stalls.
  Never expose `net/http/pprof` on a public listener; bind debug endpoints to loopback only.

## Escape analysis, allocations, and GC pressure

- **Inspect escapes and eliminate hot-path heap churn:** Check `go build -gcflags="-m"` to see why hot-path values escape (interface boxing, returning pointers to locals, capturing mutable locals in closures).
  Prefer `strconv` over `fmt.Sprintf`, reuse buffers via `strings.Builder` or `bytes.Buffer`, and reach for `sync.Pool` only for measured high-churn allocations—always resetting pooled values before `Put` and dropping oversized buffers.
- **Reduce pointer density and tune `GOMEMLIMIT` deliberately:** Store flat value slices (`[]Item`) instead of pointer slices (`[]*Item`) when values are small so the GC skips scanning pointer-free spans.
  Set `GOMEMLIMIT` in memory-constrained containers (leaving headroom for non-heap memory) and adjust `GOGC` only with live heap/CPU telemetry; rely on Go 1.24+ Swiss Table maps and Go 1.25-1.26 small-object allocator improvements instead of hand-rolling custom hash tables.
- **Baseline string accumulation:** Avoid quadratic `s += piece` string concatenation inside loops; accumulate with `strings.Builder` or `strings.Join`.

## Linter-enforced invariants

- **`golang.prealloc`** (`golangci-lint`)
  - Preallocate slices with `make([]T, 0, len(src))` when the final capacity is known before appending in a loop.
- **`golang.perfsprint`** (`golangci-lint`)
  - Replace trivial `fmt.Sprintf` calls with faster `strconv` or `errors.New` equivalents.
- **`golang.makezero`** (`golangci-lint`)
  - **Preallocate with zero length (`make([]T, 0, n)`), not `make([]T, n)` before `append`:** Appending to a non-zero-length slice prepends `n` zero elements and forces an immediate reallocation.

## Related skills

- `golang-testing`: writing `for b.Loop()` benchmarks and avoiding dead-code elimination.
- `golang-concurrency`: diagnosing lock contention and goroutine fan-out overhead.
- `golang-hygiene`: value semantics, boundary copies, and zero-value data design.
- `golang-tooling`: `golangci-lint` v2 performance linters and build flags.
- Smaller-model tiers: [model-tiers/standard.md](model-tiers/standard.md) and [model-tiers/compact.md](model-tiers/compact.md).
