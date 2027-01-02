# Citations — Go HTTP services and I/O boundaries

Load when building Go HTTP servers, clients, handlers, slog logging, or SQL/filesystem boundaries; not for profiling.

## Summary

| Category | Bucket | Count |
| --- | --- | ---: |
| Origin | [Cited engineering advice](#cited-engineering-advice) (`cited`) | 9 |
| Origin | [Personal preferences](#personal-preferences) (`original`) | 4 |
| Origin | [Uncited rules](#uncited-rules) (`uncited`) | 2 |
| Drift | Fresh (`fresh`) | 9 |
| Drift | Ambient update (`ambient_update`) | 0 |
| Drift | Context drift (`context_drift`) | 0 |
| Drift | Quote drift (`quote_drift`) | 0 |
| Drift | Unanchored (`unanchored`) | 6 |
| Enforcement (`norma`) | Blocking (`blocking`) | 0 |
| Enforcement (`norma`) | Advisory (`advisory`) | 6 |
| Enforcement (`norma`) | Prompt-only (`prompt_only`) | 9 |
| Total | All items | 15 |

## Cited engineering advice

### `http-server-timeouts`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go HTTP services and I/O boundaries / HTTP servers and graceful shutdown / `list-http-server` | — |

- **Always configure explicit `http.Server` timeouts:** Construct an `&http.Server{}` with `ReadHeaderTimeout`, `ReadTimeout`, `WriteTimeout`, and `IdleTimeout` instead of calling package-level `http.ListenAndServe` (which leaves connections unbounded against Slowloris attacks).

- [Go standard library net/http package documentation](https://pkg.go.dev/net/http) — The Go Authors (`go-http-pkg`, `go-http-pkg.html`, CSS `#excerpt`)

  > MaxBytesReader prevents clients from accidentally or maliciously

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> rejected alternative)</summary>

- **Rejected alternative:** Package-level http.ListenAndServe with default zero timeouts (`w-go-http-pkg`) — Default zero timeouts expose services to Slowloris header stalls and file-descriptor exhaustion.

</details>

### `max-bytes-and-shutdown`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go HTTP services and I/O boundaries / HTTP servers and graceful shutdown / `list-http-server` | — |

- **Bound request bodies and drain on shutdown:** Wrap `r.Body` with `http.MaxBytesReader(w, r.Body, limit)` before decoding untrusted payloads to prevent memory exhaustion.

- [Go standard library net/http package documentation](https://pkg.go.dev/net/http) — The Go Authors (`go-http-pkg`, `go-http-pkg.html`, CSS `#excerpt`)

  > MaxBytesReader prevents clients from accidentally or maliciously

### `http-client-hygiene`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `advisory` (`golang.bodyclose`; `deterministic`; `golangci-lint`; `check_fragments`) | Go HTTP services and I/O boundaries / HTTP clients and structured logging / `list-http-client-and-slog` | — |

- **Configure dedicated `http.Client` instances and drain bodies:** Never use `http.DefaultClient` (zero timeout) in services; reuse a configured `*http.Client` with explicit `Timeout` or transport timeouts, build requests with `http.NewRequestWithContext`, and `defer resp.Body.Close()` after draining unread bytes (`io.Copy(io.Discard, io.LimitReader(resp.Body, ...))`) so HTTP/1.1 keep-alive connections return to the pool.

- [Go standard library net/http package documentation](https://pkg.go.dev/net/http) — The Go Authors (`go-http-pkg`, `go-http-pkg.html`, CSS `#excerpt`)

  > MaxBytesReader prevents clients from accidentally or maliciously

### `structured-slog`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go HTTP services and I/O boundaries / HTTP clients and structured logging / `list-http-client-and-slog` | — |

- **Emit structured `log/slog` attributes:** Use `log/slog` with explicit handlers (`slog.NewJSONHandler` in services), pass request context via `InfoContext`/`ErrorContext`, prefer typed attributes (`slog.String`, `slog.Int`, `slog.Any`) on hot paths, and never log credentials, tokens, or raw secrets.

- [Go standard library log/slog package documentation](https://pkg.go.dev/log/slog) — The Go Authors (`go-slog-pkg`, `go-slog-pkg.html`, CSS `#excerpt`)

  > Package slog provides structured logging

### `os-root-filesystem-jail`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go HTTP services and I/O boundaries / Filesystem and SQL security boundaries / `list-security-boundaries` | — |

- **Jail untrusted file paths with `os.OpenRoot` / `os.Root` (Go 1.24+):** Scope user-supplied relative paths through an `*os.Root` instead of manual `filepath.Clean` + `strings.HasPrefix` checks so `..` segments and symlinks cannot escape the directory tree.

- [Go 1.24 Release Notes](https://go.dev/doc/go1.24) — The Go Authors, 2025 (`go-124-notes`, `go-124-notes.html`, CSS `#excerpt`)

  > The new os.Root type provides the ability to perform filesystem

### `parameterized-sql-and-rows`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `advisory` (`golang.rowserrcheck`, `golang.sqlclosecheck`; `deterministic`; `golangci-lint`; `check_fragments`) | Go HTTP services and I/O boundaries / Filesystem and SQL security boundaries / `list-security-boundaries` | — |

- **Parameterize every SQL query and check `rows.Err()`:** Always pass dynamic values via driver placeholders (`$1`, `?`) using `*Context` methods (`QueryContext`, `ExecContext`), never string formatting.

- [Go standard library database/sql package documentation](https://pkg.go.dev/database/sql) — The Go Authors (`go-sql-pkg`, `go-sql-pkg.html`, CSS `#excerpt`)

  > Err returns the error, if any, that was encountered while running the query.

### `lint-bodyclose`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `advisory` (`golang.bodyclose`; `deterministic`; `golangci-lint`; `check_fragments`) | Go HTTP services and I/O boundaries / Linter-enforced invariants / `list-linters` | — |

- **`golang.bodyclose`** (`golangci-lint`)

- [Go standard library net/http package documentation](https://pkg.go.dev/net/http) — The Go Authors (`go-http-pkg`, `go-http-pkg.html`, CSS `#excerpt`)

  > MaxBytesReader prevents clients from accidentally or maliciously

<details>
<summary><b>Derivation chain</b> (<code>1</code> step)</summary>

- Step 1: `lint-bodyclose` -> `http-client-hygiene` (`node`)

</details>

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint bodyclose.

</details>

### `lint-sqlclosecheck`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `advisory` (`golang.rowserrcheck`, `golang.sqlclosecheck`; `deterministic`; `golangci-lint`; `check_fragments`) | Go HTTP services and I/O boundaries / Linter-enforced invariants / `list-linters` | — |

- **`golang.sqlclosecheck`** (`golangci-lint`)

- [Go standard library database/sql package documentation](https://pkg.go.dev/database/sql) — The Go Authors (`go-sql-pkg`, `go-sql-pkg.html`, CSS `#excerpt`)

  > Err returns the error, if any, that was encountered while running the query.

<details>
<summary><b>Derivation chain</b> (<code>1</code> step)</summary>

- Step 1: `lint-sqlclosecheck` -> `parameterized-sql-and-rows` (`node`)

</details>

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint sqlclosecheck.

</details>

### `lint-rowserrcheck`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `advisory` (`golang.rowserrcheck`, `golang.sqlclosecheck`; `deterministic`; `golangci-lint`; `check_fragments`) | Go HTTP services and I/O boundaries / Linter-enforced invariants / `list-linters` | — |

- **`golang.rowserrcheck`** (`golangci-lint`)

- [Go standard library database/sql package documentation](https://pkg.go.dev/database/sql) — The Go Authors (`go-sql-pkg`, `go-sql-pkg.html`, CSS `#excerpt`)

  > Err returns the error, if any, that was encountered while running the query.

<details>
<summary><b>Derivation chain</b> (<code>1</code> step)</summary>

- Step 1: `lint-rowserrcheck` -> `parameterized-sql-and-rows` (`node`)

</details>

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint rowserrcheck.

</details>

## Personal preferences

### `absorbed-http-headers-before-write`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go HTTP services and I/O boundaries / HTTP servers and graceful shutdown / `list-http-server` | — |

- **Baseline HTTP header order:** Set HTTP response headers on `w.Header()` before calling `w.WriteHeader` or `w.Write`.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Basic net/http header ordering is absorbed by frontier models.

</details>

### `rejected-default-http-listen`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` (`rejected`) | `unanchored` | `prompt_only` | Go HTTP services and I/O boundaries / HTTP servers and graceful shutdown / `list-http-server` | — |

Start production HTTP servers with `http.ListenAndServe(":8080", nil)` using `http.DefaultServeMux`.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Rejected because DefaultServeMux is mutable global state (potentially exposing imported pprof routes) and ListenAndServe sets zero timeouts.

</details>

### `rejected-sql-sprintf`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` (`rejected`) | `unanchored` | `prompt_only` | Go HTTP services and I/O boundaries / Filesystem and SQL security boundaries / `list-security-boundaries` | — |

Interpolate user-supplied inputs into SQL statements with `fmt.Sprintf`.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Rejected because string interpolation into SQL queries introduces SQL injection vulnerabilities.

</details>

### `related-skills-list`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go HTTP services and I/O boundaries / Related skills / `list-related` | — |

- `golang-hygiene`: pure core separation, error wrapping, and consumer-side interfaces around I/O shells.

## Uncited rules

### Go HTTP services and I/O boundaries (`sec-root`)

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `prompt_only` | Go HTTP services and I/O boundaries | — |

Hardened `net/http` servers and clients, structured `log/slog` observability, parameterized `database/sql`, and `os.Root` filesystem jailing.

### `lint-gosec`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `advisory` (`golang.gosec`; `deterministic`; `golangci-lint`; `check_fragments`) | Go HTTP services and I/O boundaries / Linter-enforced invariants / `list-linters` | — |

- **`golang.gosec`** (`golangci-lint`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint gosec.

</details>
