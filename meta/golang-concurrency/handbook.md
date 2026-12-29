# Go concurrency

Structured goroutine ownership, explicit cancellation causes, bounded concurrency, and race-free synchronization in Go.

## Goroutine lifecycles and structured fan-out

- **Never fire and forget a goroutine:** Know how and when every goroutine exits, and make callers responsible for concurrency rather than spawning hidden background goroutines inside synchronous library APIs.
  Wait for spawned goroutines to finish before returning from the owning function or closing shared resources.
- **Bound fan-out with `errgroup.WithContext` and `SetLimit`:** Use `g, gctx := errgroup.WithContext(ctx)` plus `g.SetLimit(n)` for fallible concurrent work so the first error cancels siblings and goroutine count stays bounded.
  Inspect `context.Cause(gctx)` inside workers to log or react to the triggering error instead of generic `context.Canceled`, and never reuse `gctx` after `g.Wait()` returns because `Wait` cancels it.
- **Prefer `wg.Go(fn)` for non-fallible waits (Go 1.25+):** Use `sync.WaitGroup.Go` instead of manual `wg.Add(1)` / `defer wg.Done()` pairs to eliminate counter-mismatch bugs.

## Context propagation and cancellation

- **Use `context.WithCancelCause` and `context.AfterFunc`:** Attach structured failure reasons via `context.WithCancelCause` / `WithTimeoutCause` so callers inspect `context.Cause(ctx)` instead of losing root causes.
  Use `stop := context.AfterFunc(ctx, cleanup); defer stop()` to unblock resources on cancellation instead of spawning a helper goroutine waiting on `<-ctx.Done()`.
- **Keep `context.Context` explicit and value-lean:** Pass `ctx` as the first parameter (`ctx context.Context`), always `defer cancel()` immediately after creating a cancellable context, and restrict `context.Value` to request-scoped telemetry or auth tokens keyed by unexported empty-struct types.

## Channels, mutexes, and data races

- **Choose channels for ownership transfer, mutexes for state:** Guard shared in-memory state with a zero-value `sync.Mutex` or `sync.RWMutex` (never embed a mutex in an exported struct and never copy a value containing one).
  Size channels to zero (unbuffered) or one unless a measured bound justifies more, close channels only from the single sender, and always include `<-ctx.Done()` in blocking sends and receives.
- **Baseline race detection:** Run `go test -race ./...` to catch unsynchronized concurrent reads and writes.

## Linter-enforced invariants

- **`golang.contextcheck`** (`golangci-lint`)
  - **Never break the context chain:** Derive child contexts from the incoming `ctx` instead of calling `context.Background()` inside request-scoped functions (use `context.WithoutCancel(ctx)` when intentionally detaching).
- **`golang.containedctx`** (`golangci-lint`)
  - Pass `context.Context` explicitly to methods instead of storing it in struct fields.
- **`golang.fatcontext`** (`golangci-lint`)
  - **Do not reassign `ctx = context.WithValue(ctx, ...)` inside loops:** Allocate per-iteration derived contexts in a local variable so the parent chain does not grow unboundedly.
- **`golang.noctx`** (`golangci-lint`)
  - Use context-aware constructors (`http.NewRequestWithContext`, `exec.CommandContext`, `net.Dialer.DialContext`) so I/O honors cancellation.
- **`golang.govet`** (`golangci-lint`)
  - Enable full `go vet` analyzers (including `copylocks`, `lostcancel`, and `waitgroup`) to catch synchronization bugs statically.

## Related skills

- `golang-hygiene`: pure core boundaries, interfaces, error wrapping, and zero values.
- `golang-testing`: deterministic concurrency testing with `testing/synctest` and `-race`.
- `golang-http-services`: graceful HTTP shutdown, request context propagation, and client timeouts.
- `golang-performance`: mutex/block profiling with `pprof` and contention analysis.
- Smaller-model tiers: [model-tiers/standard.md](model-tiers/standard.md) and [model-tiers/compact.md](model-tiers/compact.md).
