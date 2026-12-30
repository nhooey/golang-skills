---
applies_to:
  - '**/*.go'
description: Load when building Go HTTP servers, clients, handlers, slog logging, or SQL/filesystem boundaries; not for profiling.
name: golang-http-services
tags:
  - golang
  - http
  - logging
  - security
---

# Go HTTP services and I/O boundaries

Hardened `net/http` servers and clients, structured `log/slog` observability, parameterized `database/sql`, and `os.Root` filesystem jailing.

## HTTP servers and graceful shutdown

- **Always configure explicit `http.Server` timeouts:** Construct an `&http.Server{}` with `ReadHeaderTimeout`, `ReadTimeout`, `WriteTimeout`, and `IdleTimeout` instead of calling package-level `http.ListenAndServe` (which leaves connections unbounded against Slowloris attacks).
  Use `http.NewServeMux()` with Go 1.22+ method and wildcard patterns (`"GET /items/{id}"`, `r.PathValue("id")`) before adding a third-party router.
- **Bound request bodies and drain on shutdown:** Wrap `r.Body` with `http.MaxBytesReader(w, r.Body, limit)` before decoding untrusted payloads to prevent memory exhaustion.
  Trap `SIGINT` and `SIGTERM` via `signal.NotifyContext`, treat `errors.Is(err, http.ErrServerClosed)` as clean stop, and drain in-flight requests with `srv.Shutdown(shutdownCtx)` under a bounded deadline.

## HTTP clients and structured logging

- **Configure dedicated `http.Client` instances and drain bodies:** Never use `http.DefaultClient` (zero timeout) in services; reuse a configured `*http.Client` with explicit `Timeout` or transport timeouts, build requests with `http.NewRequestWithContext`, and `defer resp.Body.Close()` after draining unread bytes (`io.Copy(io.Discard, io.LimitReader(resp.Body, ...))`) so HTTP/1.1 keep-alive connections return to the pool.
- **Structured `log/slog`:** Inject `*slog.Logger`, use `*Context` methods with typed attributes, and keep secrets out of logs.

## Filesystem and SQL security boundaries

- **Jail untrusted file paths with `os.OpenRoot` / `os.Root` (Go 1.24+):** Scope user-supplied relative paths through an `*os.Root` instead of manual `filepath.Clean` + `strings.HasPrefix` checks so `..` segments and symlinks cannot escape the directory tree.
- **Parameterize every SQL query and check `rows.Err()`:** Always pass dynamic values via driver placeholders (`$1`, `?`) using `*Context` methods (`QueryContext`, `ExecContext`), never string formatting.
  Always `defer rows.Close()` immediately after checking the query error and check `rows.Err()` after the `rows.Next()` loop finishes.

## Linter-enforced invariants

- **Close every `http.Response.Body`:** Always close response bodies to prevent file-descriptor and connection leaks.
- **Close `sql.Rows` and `sql.Stmt` handles:** Defer closing query and statement handles to avoid connection pool exhaustion.
- **Check `rows.Err()` after iteration:** Inspect `rows.Err()` after `rows.Next()` loops so mid-stream scan or network failures are not swallowed.
- **Guard security boundaries statically:** Avoid weak crypto primitives, hardcoded secrets, unvalidated file/exec inputs, and missing TLS or HTTP timeouts.

## Related skills

- `golang-hygiene`: pure core separation, error wrapping, and consumer-side interfaces around I/O shells.
- `golang-concurrency`: context cancellation causes, `errgroup`, and goroutine exit ownership.
- `golang-testing`: testing HTTP handlers with `httptest` and narrow storage fakes.
- `golang-tooling`: `govulncheck` call-graph scanning and `golangci-lint` v2 configuration.
