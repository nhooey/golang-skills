# Rationale

## Included maintainer rationale

- **`lint-bodyclose`**:
  - **maintainer:** Enforced mechanically via golangci-lint bodyclose.
- **`lint-gosec`**:
  - **maintainer:** Enforced mechanically via golangci-lint gosec.
- **`lint-rowserrcheck`**:
  - **maintainer:** Enforced mechanically via golangci-lint rowserrcheck.
- **`lint-sqlclosecheck`**:
  - **maintainer:** Enforced mechanically via golangci-lint sqlclosecheck.

## Omitted items

- **`absorbed-http-headers-before-write`** (declared `included`):
  - **classifier:** Omitted from profile "frontier" because concept is marked model_absorbed.
  - **maintainer:** Basic net/http header ordering is absorbed by frontier models.

## Rejected items

- **`rejected-default-http-listen`**:
  - **maintainer:** Rejected because DefaultServeMux is mutable global state (potentially exposing imported pprof routes) and ListenAndServe sets zero timeouts.
- **`rejected-sql-sprintf`**:
  - **maintainer:** Rejected because string interpolation into SQL queries introduces SQL injection vulnerabilities.

## Rejected alternatives

- **`http-server-timeouts` — Package-level http.ListenAndServe with default zero timeouts**
  - **witnesses:** `w-go-http-pkg`
  - **maintainer:** Default zero timeouts expose services to Slowloris header stalls and file-descriptor exhaustion.

## Profile coverage matrix

| Node | complete | legacy | small | frontier | linters |
| --- | --- | --- | --- | --- | --- |
| `sec-root` | full | full | full | full | — |
| `sec-http-server` | full | full | full | full | — |
| `list-http-server` | full | full | full | full | — |
| `http-server-timeouts` | full | full | cue | full | — |
| `max-bytes-and-shutdown` | full | full | cue | full | — |
| `absorbed-http-headers-before-write` | full | omit (absorbed) | omit (absorbed) | omit (absorbed) | — |
| `rejected-default-http-listen` | rejected | rejected | rejected | rejected | — |
| `sec-http-client-and-slog` | full | full | full | full | — |
| `list-http-client-and-slog` | full | full | full | full | — |
| `http-client-hygiene` | full | full | cue | full | — |
| `structured-slog` | full | full | cue | cue | — |
| `sec-security-boundaries` | full | full | full | full | — |
| `list-security-boundaries` | full | full | full | full | — |
| `os-root-filesystem-jail` | full | full | cue | full | — |
| `parameterized-sql-and-rows` | full | full | cue | full | — |
| `rejected-sql-sprintf` | rejected | rejected | rejected | rejected | — |
| `sec-linters` | full | full | full | full | — |
| `list-linters` | full | full | full | full | — |
| `lint-bodyclose` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-sqlclosecheck` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-rowserrcheck` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-gosec` | full | full | full | full | linter (golangci-lint) |
| `sec-related` | full | full | full | full | — |
| `list-related` | full | full | full | full | — |
| `related-skills-list` | full | full | full | full | — |
