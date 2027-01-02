# Citations — Go concurrency

Load when writing Go goroutines, channels, contexts, mutexes, or errgroup workflows; not for HTTP or tests.

## Summary

| Category | Bucket | Count |
| --- | --- | ---: |
| Origin | [Cited engineering advice](#cited-engineering-advice) (`cited`) | 8 |
| Origin | [Personal preferences](#personal-preferences) (`original`) | 3 |
| Origin | [Uncited rules](#uncited-rules) (`uncited`) | 4 |
| Drift | Fresh (`fresh`) | 3 |
| Drift | Ambient update (`ambient_update`) | 0 |
| Drift | Context drift (`context_drift`) | 0 |
| Drift | Quote drift (`quote_drift`) | 0 |
| Drift | Unanchored (`unanchored`) | 12 |
| Enforcement (`norma`) | Blocking (`blocking`) | 0 |
| Enforcement (`norma`) | Advisory (`advisory`) | 7 |
| Enforcement (`norma`) | Prompt-only (`prompt_only`) | 8 |
| Total | All items | 15 |

## Cited engineering advice

### `own-goroutine-exit`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `prompt_only` | Go concurrency / Goroutine lifecycles and structured fan-out / `list-lifecycles` | — |

- **Never fire and forget a goroutine:** Know how and when every goroutine exits, and make callers responsible for concurrency rather than spawning hidden background goroutines inside synchronous library APIs.

- [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md) — Uber Technologies (`uber-go-style`)

- [Google Go Style Guide](https://google.github.io/styleguide/go/decisions) — Google (`google-go-decisions`)

### `errgroup-bounded-fanout`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go concurrency / Goroutine lifecycles and structured fan-out / `list-lifecycles` | — |

- **Bound fan-out with `errgroup.WithContext` and `SetLimit`:** Use `g, gctx := errgroup.WithContext(ctx)` plus `g.SetLimit(n)` for fallible concurrent work so the first error cancels siblings and goroutine count stays bounded.

- [golang.org/x/sync/errgroup package documentation](https://pkg.go.dev/golang.org/x/sync/errgroup) — The Go Authors (`go-errgroup-pkg`, `go-errgroup-pkg.html`, CSS `#excerpt`)

  > SetLimit limits the number of active goroutines in this group to at most n.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> rejected alternative)</summary>

- **Rejected alternative:** Unbounded go func() loop over user-controlled input slices (`w-go-errgroup-pkg`) — Unbounded fan-out causes OOM, socket exhaustion, and thundering-herd failures under load.

</details>

### `waitgroup-go`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go concurrency / Goroutine lifecycles and structured fan-out / `list-lifecycles` | — |

- **Prefer `wg.Go(fn)` for non-fallible waits (Go 1.25+):** Use `sync.WaitGroup.Go` instead of manual `wg.Add(1)` / `defer wg.Done()` pairs to eliminate counter-mismatch bugs.

- [Go 1.25 Release Notes](https://go.dev/doc/go1.25) — The Go Authors, 2025 (`go-125-notes`, `go-125-notes.html`, CSS `#excerpt`)

  > The new WaitGroup.Go method

### `context-cause-and-afterfunc`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go concurrency / Context propagation and cancellation / `list-context` | — |

- **Use `context.WithCancelCause` and `context.AfterFunc`:** Attach structured failure reasons via `context.WithCancelCause` / `WithTimeoutCause` so callers inspect `context.Cause(ctx)` instead of losing root causes.

- [Go standard library context package documentation](https://pkg.go.dev/context) — The Go Authors (`go-context-pkg`, `go-context-pkg.html`, CSS `#excerpt`)

  > The WithCancelCause function returns a CancelCauseFunc

### `context-first-arg-no-values`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `advisory` (`golang.containedctx`; `deterministic`; `golangci-lint`; `check_fragments`) | Go concurrency / Context propagation and cancellation / `list-context` | — |

- **Keep `context.Context` explicit and value-lean:** Pass `ctx` as the first parameter (`ctx context.Context`), always `defer cancel()` immediately after creating a cancellable context, and restrict `context.Value` to request-scoped telemetry or auth tokens keyed by unexported empty-struct types.

- [Google Go Style Guide](https://google.github.io/styleguide/go/decisions) — Google (`google-go-decisions`)

### `channels-vs-mutexes`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `advisory` (`golang.govet`; `deterministic`; `golangci-lint`; `check_fragments`) | Go concurrency / Channels, mutexes, and data races / `list-sync` | — |

- **Choose channels for ownership transfer, mutexes for state:** Guard shared in-memory state with a zero-value `sync.Mutex` or `sync.RWMutex` (never embed a mutex in an exported struct and never copy a value containing one).

- [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md) — Uber Technologies (`uber-go-style`)

- [Effective Go](https://go.dev/doc/effective_go) — The Go Authors (`effective-go`)

### `lint-containedctx`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `advisory` (`golang.containedctx`; `deterministic`; `golangci-lint`; `check_fragments`) | Go concurrency / Linter-enforced invariants / `list-linters` | — |

- **`golang.containedctx`** (`golangci-lint`)

- [Google Go Style Guide](https://google.github.io/styleguide/go/decisions) — Google (`google-go-decisions`)

<details>
<summary><b>Derivation chain</b> (<code>1</code> step)</summary>

- Step 1: `lint-containedctx` -> `context-first-arg-no-values` (`node`)

</details>

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint containedctx.

</details>

### `lint-govet-copylocks`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `advisory` (`golang.govet`; `deterministic`; `golangci-lint`; `check_fragments`) | Go concurrency / Linter-enforced invariants / `list-linters` | — |

- **`golang.govet`** (`golangci-lint`)

- [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md) — Uber Technologies (`uber-go-style`)

- [Effective Go](https://go.dev/doc/effective_go) — The Go Authors (`effective-go`)

<details>
<summary><b>Derivation chain</b> (<code>1</code> step)</summary>

- Step 1: `lint-govet-copylocks` -> `channels-vs-mutexes` (`node`)

</details>

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced via golangci-lint govet with enable-all minus fieldalignment.

</details>

## Personal preferences

### `rejected-unbounded-goroutines`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` (`rejected`) | `unanchored` | `prompt_only` | Go concurrency / Goroutine lifecycles and structured fan-out / `list-lifecycles` | — |

Spawn an unbounded goroutine per request item without a semaphore or cancellation check.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Rejected because unbounded goroutines exhaust memory and leak when downstream calls stall.

</details>

### `absorbed-race-detector`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go concurrency / Channels, mutexes, and data races / `list-sync` | — |

- **Baseline race detection:** Run `go test -race ./...` to catch unsynchronized concurrent reads and writes.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Basic race-detector invocation is absorbed by frontier models.

</details>

### `related-skills-list`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go concurrency / Related skills / `list-related` | — |

- `golang-hygiene`: pure core boundaries, interfaces, error wrapping, and zero values.

## Uncited rules

### Go concurrency (`sec-root`)

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `prompt_only` | Go concurrency | — |

Structured goroutine ownership, explicit cancellation causes, bounded concurrency, and race-free synchronization in Go.

### `lint-contextcheck`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `advisory` (`golang.contextcheck`; `deterministic`; `golangci-lint`; `check_fragments`) | Go concurrency / Linter-enforced invariants / `list-linters` | — |

- **`golang.contextcheck`** (`golangci-lint`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint contextcheck.

</details>

### `lint-fatcontext`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `advisory` (`golang.fatcontext`; `deterministic`; `golangci-lint`; `check_fragments`) | Go concurrency / Linter-enforced invariants / `list-linters` | — |

- **`golang.fatcontext`** (`golangci-lint`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint fatcontext.

</details>

### `lint-noctx`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `advisory` (`golang.noctx`; `deterministic`; `golangci-lint`; `check_fragments`) | Go concurrency / Linter-enforced invariants / `list-linters` | — |

- **`golang.noctx`** (`golangci-lint`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint noctx.

</details>
