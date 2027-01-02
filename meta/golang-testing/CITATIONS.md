# Citations — Go testing

Load when writing Go unit tests, subtests, synctest, fuzz targets, or benchmarks; not for production code.

## Summary

| Category | Bucket | Count |
| --- | --- | ---: |
| Origin | [Cited engineering advice](#cited-engineering-advice) (`cited`) | 8 |
| Origin | [Personal preferences](#personal-preferences) (`original`) | 3 |
| Origin | [Uncited rules](#uncited-rules) (`uncited`) | 2 |
| Drift | Fresh (`fresh`) | 6 |
| Drift | Ambient update (`ambient_update`) | 0 |
| Drift | Context drift (`context_drift`) | 0 |
| Drift | Quote drift (`quote_drift`) | 0 |
| Drift | Unanchored (`unanchored`) | 7 |
| Enforcement (`norma`) | Blocking (`blocking`) | 0 |
| Enforcement (`norma`) | Advisory (`advisory`) | 4 |
| Enforcement (`norma`) | Prompt-only (`prompt_only`) | 9 |
| Total | All items | 13 |

## Cited engineering advice

### `test-core-and-fakes`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `prompt_only` | Go testing / Test design and lifecycle helpers / `list-structure` | — |

- **Test pure core directly and fake narrow edges:** Pass values directly into core functions without temp files or mocks, and test I/O shells against small in-memory fakes of consumer-defined interfaces rather than code-generated call-order mocks.

- [Google Go Style Guide](https://google.github.io/styleguide/go/decisions) — Google (`google-go-decisions`)

### `modern-testing-helpers`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `advisory` (`golang.thelper`, `golang.usetesting`; `deterministic`; `golangci-lint`; `check_fragments`) | Go testing / Test design and lifecycle helpers / `list-structure` | — |

- **Use modern `testing.T` lifecycle primitives:** Call `t.Context()` (Go 1.24+) instead of `context.WithCancel(context.Background())`, `t.TempDir()` for scratch files, `t.Setenv()` / `t.Chdir()` for scoped overrides (incompatible with `t.Parallel()`), `t.Cleanup()` for teardown, and `t.ArtifactDir()` (Go 1.26+, persisted via `go test -artifacts`) for diagnostic dumps.

- [Go standard library testing package documentation](https://pkg.go.dev/testing) — The Go Authors (`go-testing-pkg`, `go-testing-pkg.html`, CSS `#excerpt`)

  > Cleanup registers a function to be called when the test (or subtest)

- [Go 1.24 Release Notes](https://go.dev/doc/go1.24) — The Go Authors, 2025 (`go-124-notes`, `go-124-notes.html`, CSS `#excerpt`)

  > testing.B.Loop method

- [Go 1.26 Release Notes](https://go.dev/doc/go1.26) — The Go Authors, 2026 (`go-126-notes`, `go-126-notes.html`, CSS `#excerpt`)

  > T.ArtifactDir

### `failure-messages-and-race`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `prompt_only` | Go testing / Test design and lifecycle helpers / `list-structure` | — |

- **Write diagnostic `got`/`want` messages and verify isolation:** Format assertions as `got %v, want %v` (naming the inputs) and reserve `t.Fatal` for preconditions that make continuing nonsensical, using `t.Error` to report independent assertions.

- [Google Go Style Guide](https://google.github.io/styleguide/go/decisions) — Google (`google-go-decisions`)

### `synctest-bubbles`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go testing / Concurrency tests, fuzzing, and benchmarks / `list-concurrency-fuzz-bench` | — |

- **Test concurrent timers and channels inside `synctest.Test` (Go 1.25+):** Run time-dependent concurrent code inside `synctest.Test(t, func(t *testing.T) { ... })` so virtual time advances instantaneously when all bubble goroutines are durably blocked, and call `synctest.Wait()` to synchronize assertions with zero wall-clock `time.Sleep`.

- [Go standard library testing/synctest package documentation](https://pkg.go.dev/testing/synctest) — The Go Authors, 2025 (`go-synctest-pkg`, `go-synctest-pkg.html`, CSS `#excerpt`)

  > The Test function runs a function in an isolated "bubble".

- [Go 1.25 Release Notes](https://go.dev/doc/go1.25) — The Go Authors, 2025 (`go-125-notes`, `go-125-notes.html`, CSS `#excerpt`)

  > The new testing/synctest package

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> rejected alternative)</summary>

- **Rejected alternative:** Wall-clock time.Sleep retries in concurrent unit tests (`w-go-synctest-pkg`) — Wall-clock sleeps make CI slow and flaky under load; synctest advances fake time deterministically.

</details>

### `native-fuzz-invariants`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go testing / Concurrency tests, fuzzing, and benchmarks / `list-concurrency-fuzz-bench` | — |

- **Assert invariants in `testing.F` fuzz targets:** Seed realistic edge cases with `f.Add(...)` and check general invariants (round-trip equality, no panics, bounded output, error consistency) rather than hardcoded examples.

- [Go Fuzzing Documentation](https://go.dev/security/fuzz/) — The Go Authors (`go-fuzzing-doc`, `go-fuzzing-doc.html`, CSS `#excerpt`)

  > with fuzzing (go test -fuzz=FuzzTestName).

### `benchmark-b-loop`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go testing / Concurrency tests, fuzzing, and benchmarks / `list-concurrency-fuzz-bench` | — |

- **Use `for b.Loop()` in benchmarks (Go 1.24+):** Prefer `for b.Loop()` over `for range b.N` because setup and teardown outside the loop are excluded automatically and the compiler preserves loop calls without manual package-level sink variables.

- [Go 1.24 Release Notes](https://go.dev/doc/go1.24) — The Go Authors, 2025 (`go-124-notes`, `go-124-notes.html`, CSS `#excerpt`)

  > testing.B.Loop method

### `lint-thelper`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `advisory` (`golang.thelper`, `golang.usetesting`; `deterministic`; `golangci-lint`; `check_fragments`) | Go testing / Linter-enforced invariants / `list-linters` | — |

- **`golang.thelper`** (`golangci-lint`)

- [Go standard library testing package documentation](https://pkg.go.dev/testing) — The Go Authors (`go-testing-pkg`, `go-testing-pkg.html`, CSS `#excerpt`)

  > Cleanup registers a function to be called when the test (or subtest)

- [Go 1.24 Release Notes](https://go.dev/doc/go1.24) — The Go Authors, 2025 (`go-124-notes`, `go-124-notes.html`, CSS `#excerpt`)

  > testing.B.Loop method

- [Go 1.26 Release Notes](https://go.dev/doc/go1.26) — The Go Authors, 2026 (`go-126-notes`, `go-126-notes.html`, CSS `#excerpt`)

  > T.ArtifactDir

<details>
<summary><b>Derivation chain</b> (<code>1</code> step)</summary>

- Step 1: `lint-thelper` -> `modern-testing-helpers` (`node`)

</details>

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint thelper.

</details>

### `lint-usetesting`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `advisory` (`golang.thelper`, `golang.usetesting`; `deterministic`; `golangci-lint`; `check_fragments`) | Go testing / Linter-enforced invariants / `list-linters` | — |

- **`golang.usetesting`** (`golangci-lint`)

- [Go standard library testing package documentation](https://pkg.go.dev/testing) — The Go Authors (`go-testing-pkg`, `go-testing-pkg.html`, CSS `#excerpt`)

  > Cleanup registers a function to be called when the test (or subtest)

- [Go 1.24 Release Notes](https://go.dev/doc/go1.24) — The Go Authors, 2025 (`go-124-notes`, `go-124-notes.html`, CSS `#excerpt`)

  > testing.B.Loop method

- [Go 1.26 Release Notes](https://go.dev/doc/go1.26) — The Go Authors, 2026 (`go-126-notes`, `go-126-notes.html`, CSS `#excerpt`)

  > T.ArtifactDir

<details>
<summary><b>Derivation chain</b> (<code>1</code> step)</summary>

- Step 1: `lint-usetesting` -> `modern-testing-helpers` (`node`)

</details>

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint usetesting.

</details>

## Personal preferences

### `absorbed-table-driven-basics`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go testing / Test design and lifecycle helpers / `list-structure` | — |

- **Baseline table-driven subtests:** Group multiple input/output cases into a slice of anonymous structs and execute each case via `t.Run(tc.name, func(t *testing.T) { ... })`.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Basic table-driven test syntax is absorbed by frontier models.

</details>

### `rejected-sleep-sync`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` (`rejected`) | `unanchored` | `prompt_only` | Go testing / Concurrency tests, fuzzing, and benchmarks / `list-concurrency-fuzz-bench` | — |

Use `time.Sleep(100 * time.Millisecond)` to wait for background goroutines in unit tests.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Rejected because fixed sleeps flake on busy machines and slow down test suites; use synctest.Test or explicit channels/WaitGroups.

</details>

### `related-skills-list`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go testing / Related skills / `list-related` | — |

- `golang-hygiene`: pure core boundaries and consumer-side interfaces that make code testable without mocks.

## Uncited rules

### Go testing (`sec-root`)

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `prompt_only` | Go testing | — |

Deterministic Go tests using table-driven subtests, modern `testing` lifecycle hooks, `testing/synctest`, native fuzzing, and `b.Loop()` benchmarks.

### `lint-tparallel`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `advisory` (`golang.tparallel`; `deterministic`; `golangci-lint`; `check_fragments`) | Go testing / Linter-enforced invariants / `list-linters` | — |

- **`golang.tparallel`** (`golangci-lint`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint tparallel.

</details>
