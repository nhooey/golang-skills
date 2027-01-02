# Citations — Go performance and profiling

Load when profiling Go latency, allocations, escape analysis, GC pressure, or pprof/benchstat results; not for feature work.

## Summary

| Category | Bucket | Count |
| --- | --- | ---: |
| Origin | [Cited engineering advice](#cited-engineering-advice) (`cited`) | 6 |
| Origin | [Personal preferences](#personal-preferences) (`original`) | 3 |
| Origin | [Uncited rules](#uncited-rules) (`uncited`) | 2 |
| Drift | Fresh (`fresh`) | 3 |
| Drift | Ambient update (`ambient_update`) | 0 |
| Drift | Context drift (`context_drift`) | 0 |
| Drift | Quote drift (`quote_drift`) | 0 |
| Drift | Unanchored (`unanchored`) | 8 |
| Enforcement (`norma`) | Blocking (`blocking`) | 0 |
| Enforcement (`norma`) | Advisory (`advisory`) | 4 |
| Enforcement (`norma`) | Prompt-only (`prompt_only`) | 7 |
| Total | All items | 11 |

## Cited engineering advice

### `benchstat-workflow`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go performance and profiling / Measure before optimizing / `list-measure` | — |

- **Validate every change with `benchstat`:** Run `go test -bench=^BenchmarkTarget$ -benchmem -count=10 ./...` before and after an optimization and compare with `benchstat old.txt new.txt`.

- [benchstat documentation](https://pkg.go.dev/golang.org/x/perf/cmd/benchstat) — The Go Authors (`go-benchstat`, `go-benchstat.html`, CSS `#excerpt`)

  > Benchstat computes statistical summaries and A/B comparisons of Go

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> rejected alternative)</summary>

- **Rejected alternative:** Micro-optimizing from a single unrepeated benchmark run or intuition (`w-go-benchstat`) — Single benchmark runs reflect CPU frequency scaling and noise while sacrificing code clarity.

</details>

### `pprof-and-trace`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go performance and profiling / Measure before optimizing / `list-measure` | — |

- **Pick the profile that matches the symptom:** Capture CPU time (`-cpuprofile`), allocation volume (`-memprofile`, inspecting `alloc_objects` and `alloc_space` rather than only live `inuse_space`), lock contention (`-mutexprofile`), blocking (`-blockprofile`), or execution traces (`go test -trace` / `go tool trace`) for scheduler stalls.

- [Go Diagnostics Documentation](https://go.dev/doc/diagnostics) — The Go Authors (`go-diagnostics`, `go-diagnostics.html`, CSS `#excerpt`)

  > pprof visualization tool

### `escape-analysis-and-buffers`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `advisory` (`golang.perfsprint`, `golang.prealloc`; `deterministic`; `golangci-lint`; `check_fragments`) | Go performance and profiling / Escape analysis, allocations, and GC pressure / `list-allocations-gc` | — |

- **Inspect escapes and eliminate hot-path heap churn:** Check `go build -gcflags="-m"` to see why hot-path values escape (interface boxing, returning pointers to locals, capturing mutable locals in closures).

- [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md) — Uber Technologies (`uber-go-style`)

### `gc-pressure-and-runtime`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go performance and profiling / Escape analysis, allocations, and GC pressure / `list-allocations-gc` | — |

- **Reduce pointer density and tune `GOMEMLIMIT` deliberately:** Store flat value slices (`[]Item`) instead of pointer slices (`[]*Item`) when values are small so the GC skips scanning pointer-free spans.

- [A Guide to the Go Garbage Collector](https://go.dev/doc/gc-guide) — The Go Authors (`go-gc-guide`, `go-gc-guide.html`, CSS `#excerpt`)

  > At a high level, GOGC determines the trade-off between GC CPU and memory.

- [Go 1.24 Release Notes](https://go.dev/doc/go1.24) — The Go Authors, 2025 (`go-124-notes`, `go-124-notes.html`, CSS `#excerpt`)

  > a new builtin map implementation based on

- [Go 1.26 Release Notes](https://go.dev/doc/go1.26) — The Go Authors, 2026 (`go-126-notes`, `go-126-notes.html`, CSS `#excerpt`)

  > ReadAll now allocates less intermediate memory

### `lint-prealloc`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `advisory` (`golang.perfsprint`, `golang.prealloc`; `deterministic`; `golangci-lint`; `check_fragments`) | Go performance and profiling / Linter-enforced invariants / `list-linters` | — |

- **`golang.prealloc`** (`golangci-lint`)

- [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md) — Uber Technologies (`uber-go-style`)

<details>
<summary><b>Derivation chain</b> (<code>1</code> step)</summary>

- Step 1: `lint-prealloc` -> `escape-analysis-and-buffers` (`node`)

</details>

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint prealloc.

</details>

### `lint-perfsprint`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `advisory` (`golang.perfsprint`, `golang.prealloc`; `deterministic`; `golangci-lint`; `check_fragments`) | Go performance and profiling / Linter-enforced invariants / `list-linters` | — |

- **`golang.perfsprint`** (`golangci-lint`)

- [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md) — Uber Technologies (`uber-go-style`)

<details>
<summary><b>Derivation chain</b> (<code>1</code> step)</summary>

- Step 1: `lint-perfsprint` -> `escape-analysis-and-buffers` (`node`)

</details>

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint perfsprint.

</details>

## Personal preferences

### `rejected-unmeasured-unsafe`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` (`rejected`) | `unanchored` | `prompt_only` | Go performance and profiling / Measure before optimizing / `list-measure` | — |

Introduce `unsafe.String` or `unsafe.Slice` conversions to eliminate allocations without a profile proving the copy dominates latency.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Rejected because unsafe aliasing risks memory corruption and violates immutability invariants without measured benefit.

</details>

### `absorbed-string-concat-loop`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go performance and profiling / Escape analysis, allocations, and GC pressure / `list-allocations-gc` | — |

- **Baseline string accumulation:** Avoid quadratic `s += piece` string concatenation inside loops; accumulate with `strings.Builder` or `strings.Join`.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Basic string-concatenation loop avoidance is absorbed by frontier models.

</details>

### `related-skills-list`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go performance and profiling / Related skills / `list-related` | — |

- `golang-testing`: writing `for b.Loop()` benchmarks and avoiding dead-code elimination.

## Uncited rules

### Go performance and profiling (`sec-root`)

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `prompt_only` | Go performance and profiling | — |

Measurement-driven Go optimization using `benchstat`, `pprof`, escape analysis, allocation discipline, and Go garbage collector tuning.

### `lint-makezero`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `advisory` (`golang.makezero`; `deterministic`; `golangci-lint`; `check_fragments`) | Go performance and profiling / Linter-enforced invariants / `list-linters` | — |

- **`golang.makezero`** (`golangci-lint`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint makezero.

</details>
