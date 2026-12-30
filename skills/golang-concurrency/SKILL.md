---
applies_to:
  - '**/*.go'
description: Load when writing Go goroutines, channels, contexts, mutexes, or errgroup workflows; not for HTTP or tests.
name: golang-concurrency
tags:
  - golang
  - concurrency
  - context
  - synchronization
---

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
- **Context placement and keys:** Pass `ctx` first, `defer cancel()` immediately, and use unexported struct keys only for request-scoped metadata.

## Channels, mutexes, and data races

- **Choose channels for ownership transfer, mutexes for state:** Guard shared in-memory state with a zero-value `sync.Mutex` or `sync.RWMutex` (never embed a mutex in an exported struct and never copy a value containing one).
  Size channels to zero (unbuffered) or one unless a measured bound justifies more, close channels only from the single sender, and always include `<-ctx.Done()` in blocking sends and receives.

## Linter-enforced invariants

- **Never break the context chain:** Derive child contexts from the incoming `ctx` instead of calling `context.Background()` inside request-scoped functions (use `context.WithoutCancel(ctx)` when intentionally detaching).
- **Keep `context.Context` out of structs:** Pass `ctx` explicitly to methods instead of storing it in struct fields.
- **Do not reassign `ctx = context.WithValue(ctx, ...)` inside loops:** Allocate per-iteration derived contexts in a local variable so the parent chain does not grow unboundedly.
- **Use context-aware I/O constructors:** Prefer `http.NewRequestWithContext`, `exec.CommandContext`, and `net.Dialer.DialContext` so I/O honors cancellation.
- **Keep `go vet` concurrency analyzers clean:** Never copy locks, leak cancel functions, or misuse `sync.WaitGroup`.

## Related skills

- `golang-hygiene`: pure core boundaries, interfaces, error wrapping, and zero values.
- `golang-testing`: deterministic concurrency testing with `testing/synctest` and `-race`.
- `golang-http-services`: graceful HTTP shutdown, request context propagation, and client timeouts.
- `golang-performance`: mutex/block profiling with `pprof` and contention analysis.
