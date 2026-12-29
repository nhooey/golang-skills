<!-- tier: standard -->

# Go performance and profiling

Measurement-driven Go optimization using `benchstat`, `pprof`, escape analysis, allocation discipline, and Go garbage collector tuning.

## Measure before optimizing

- **Statistically validate with `benchstat`:** Compare `-benchmem -count=10` runs before and after with `benchstat`; revert changes that lack a significant win.
- **Match profile to symptom:** Use `pprof` (`alloc_objects`/`alloc_space` for GC churn, `mutex`/`block` for contention, `trace` for scheduler stalls) and bind `net/http/pprof` to loopback only.

## Escape analysis, allocations, and GC pressure

- **Control escapes and buffers:** Inspect `go build -gcflags="-m"`, use `strconv` and `strings.Builder` on hot paths, and restrict `sync.Pool` to measured high-churn buffers (reset before `Put`).
- **Lower GC scan cost and tune carefully:** Prefer pointer-free `[]T` slices, set container `GOMEMLIMIT` with headroom, and rely on modern Go 1.24-1.26 map/runtime optimizations.

## Linter-enforced invariants

- **Preallocate with zero length (`make([]T, 0, n)`), not `make([]T, n)` before `append`:** Appending to a non-zero-length slice prepends `n` zero elements and forces an immediate reallocation.

## Related skills

- `golang-testing`: writing `for b.Loop()` benchmarks and avoiding dead-code elimination.
- `golang-concurrency`: diagnosing lock contention and goroutine fan-out overhead.
- `golang-hygiene`: value semantics, boundary copies, and zero-value data design.
- `golang-tooling`: `golangci-lint` v2 performance linters and build flags.
