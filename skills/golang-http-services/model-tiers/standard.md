<!-- tier: standard -->

# Go HTTP services and I/O boundaries

Hardened `net/http` servers and clients, structured `log/slog` observability, parameterized `database/sql`, and `os.Root` filesystem jailing.

## HTTP servers and graceful shutdown

- **Explicit `http.Server` timeouts and `ServeMux`:** Set `ReadHeaderTimeout`, `ReadTimeout`, `WriteTimeout`, and `IdleTimeout` on `&http.Server{}` (never bare `http.ListenAndServe`), and use stdlib `ServeMux` method/wildcard routes.
- **Body bounds and graceful shutdown:** Wrap `r.Body` in `http.MaxBytesReader`, trap signals with `signal.NotifyContext`, and drain with deadline-bound `srv.Shutdown(ctx)`.

## HTTP clients and structured logging

- **Dedicated `http.Client` and body draining:** Reuse a configured `*http.Client` with timeouts, use `http.NewRequestWithContext`, and drain + close `resp.Body`.
- **Structured `log/slog`:** Inject `*slog.Logger`, use `*Context` methods with typed attributes, and keep secrets out of logs.

## Filesystem and SQL security boundaries

- **Prevent path traversal with `os.Root` (Go 1.24+):** Open untrusted paths via `os.OpenRoot` rather than manual `filepath.Clean` prefix checks.
- **Safe `database/sql`:** Always use placeholder parameters with `*Context` methods, `defer rows.Close()`, and check `rows.Err()` after iteration.

## Linter-enforced invariants

- **Guard security boundaries statically:** Avoid weak crypto primitives, hardcoded secrets, unvalidated file/exec inputs, and missing TLS or HTTP timeouts.

## Related skills

- `golang-hygiene`: pure core separation, error wrapping, and consumer-side interfaces around I/O shells.
- `golang-concurrency`: context cancellation causes, `errgroup`, and goroutine exit ownership.
- `golang-testing`: testing HTTP handlers with `httptest` and narrow storage fakes.
- `golang-tooling`: `govulncheck` call-graph scanning and `golangci-lint` v2 configuration.
