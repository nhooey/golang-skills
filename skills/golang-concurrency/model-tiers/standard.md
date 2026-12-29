<!-- tier: standard -->

# Go concurrency

Structured goroutine ownership, explicit cancellation causes, bounded concurrency, and race-free synchronization in Go.

## Goroutine lifecycles and structured fan-out

- **Own every goroutine exit:** Keep library APIs synchronous, give every goroutine a cancellation path, and wait for exit before returning.
- **Bounded `errgroup`:** Use `errgroup.WithContext` + `SetLimit`, read `context.Cause(gctx)` in workers, and never reuse `gctx` after `g.Wait()`.
- **Use `wg.Go(fn)` (Go 1.25+):** Replace manual `wg.Add(1)` / `defer wg.Done()` pairs with `sync.WaitGroup.Go`.

## Context propagation and cancellation

- **Cancellation causes and `AfterFunc`:** Propagate causes with `WithCancelCause` / `context.Cause`, and replace cleanup goroutines with `stop := context.AfterFunc(ctx, fn); defer stop()`.
- **Context placement and keys:** Pass `ctx` first, `defer cancel()` immediately, and use unexported struct keys only for request-scoped metadata.

## Channels, mutexes, and data races

- **Channels vs. mutexes:** Guard state with unexported zero-value mutexes; size channels 0 or 1, close only from the sender, and select on `<-ctx.Done()`.

## Linter-enforced invariants

- **Never break the context chain:** Derive child contexts from the incoming `ctx` instead of calling `context.Background()` inside request-scoped functions (use `context.WithoutCancel(ctx)` when intentionally detaching).
- **Do not reassign `ctx = context.WithValue(ctx, ...)` inside loops:** Allocate per-iteration derived contexts in a local variable so the parent chain does not grow unboundedly.

## Related skills

- `golang-hygiene`: pure core boundaries, interfaces, error wrapping, and zero values.
- `golang-testing`: deterministic concurrency testing with `testing/synctest` and `-race`.
- `golang-http-services`: graceful HTTP shutdown, request context propagation, and client timeouts.
- `golang-performance`: mutex/block profiling with `pprof` and contention analysis.
