# Citations — Go hygiene

Load when writing or reviewing Go packages, errors, interfaces, or types; not for concurrency or tests.

## Summary

| Category | Bucket | Count |
| --- | --- | ---: |
| Origin | [Cited engineering advice](#cited-engineering-advice) (`cited`) | 9 |
| Origin | [Personal preferences](#personal-preferences) (`original`) | 7 |
| Origin | [Uncited rules](#uncited-rules) (`uncited`) | 9 |
| Drift | Fresh (`fresh`) | 2 |
| Drift | Ambient update (`ambient_update`) | 0 |
| Drift | Context drift (`context_drift`) | 0 |
| Drift | Quote drift (`quote_drift`) | 0 |
| Drift | Unanchored (`unanchored`) | 23 |
| Enforcement (`norma`) | Blocking (`blocking`) | 0 |
| Enforcement (`norma`) | Advisory (`advisory`) | 12 |
| Enforcement (`norma`) | Prompt-only (`prompt_only`) | 13 |
| Total | All items | 25 |

## Cited engineering advice

### `consumer-side-interfaces`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `prompt_only` | Go hygiene / Package design and boundaries / `list-architecture` | — |

- **Define interfaces at the consumer:** Declare small 1-3 method interfaces in the package that consumes them and return concrete struct types from constructors.

- [Go Code Review Comments](https://go.dev/wiki/CodeReviewComments) — The Go Authors (`go-code-review-comments`)

- [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md) — Uber Technologies (`uber-go-style`)

### `avoid-init-and-globals`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `prompt_only` | Go hygiene / Package design and boundaries / `list-architecture` | — |

- **Avoid `init()` and mutable package globals:** Prefer explicit constructors and dependency wiring in `main` so startup order, error handling, and parallel tests stay deterministic.

- [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md) — Uber Technologies (`uber-go-style`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> rejected alternative)</summary>

- **Rejected alternative:** Package-level singleton clients initialized in init() (`w-uber-go-style`) — Hidden initialization couples tests, hides startup errors, and prevents parallel isolation.

</details>

### `zero-value-and-boundary-copies`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `prompt_only` | Go hygiene / Package design and boundaries / `list-architecture` | — |

- **Zero values and boundary copies:** Make structs usable at their zero value when practical, declare empty slices with `var s []T` instead of `[]T{}`, and clone incoming or outgoing slices and maps (`slices.Clone`, `maps.Clone`) at ownership boundaries so callers cannot mutate internal state.

- [Effective Go](https://go.dev/doc/effective_go) — The Go Authors (`effective-go`)

- [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md) — Uber Technologies (`uber-go-style`)

### `package-naming-and-stutter`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `prompt_only` | Go hygiene / Package design and boundaries / `list-architecture` | — |

- **Avoid package-name stutter and grab-bag packages:** Name packages with short singular nouns (never `util`, `common`, or `helpers`), keep initialisms uniform (`userID`, `HTTPClient`), and omit the package name from exported symbols (`config.Load`, not `config.LoadConfig`).

- [Google Go Style Guide](https://google.github.io/styleguide/go/decisions) — Google (`google-go-decisions`)

### `wrap-and-inspect-errors`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `advisory` (`golang.errorlint`; `deterministic`; `golangci-lint`; `check_fragments`) | Go hygiene / Errors as values / `list-errors` | — |

- **Wrap with `%w` and inspect via `errors.Is` / `errors.AsType`:** Add concise lowercase context without trailing punctuation (`fmt.Errorf("load config %s: %w", path, err)`), and use `%v` instead of `%w` when deliberately hiding an internal dependency error at an API boundary.

- [Google Go Style Guide](https://google.github.io/styleguide/go/best-practices) — Google (`google-go-best-practices`)

- [Go 1.26 Release Notes](https://go.dev/doc/go1.26) — The Go Authors, 2026 (`go-126-notes`, `go-126-notes.html`, CSS `#excerpt`)

  > AsType

### `handle-errors-once-no-panic`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `prompt_only` | Go hygiene / Errors as values / `list-errors` | — |

- **Handle errors once and never panic on runtime input:** Either return an error to the caller or log and handle it at the boundary—never log and return the same error; reserve `panic` for truly unreachable programmer invariants and use `errors.Join` when combining cleanup failures.

- [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md) — Uber Technologies (`uber-go-style`)

- [Go Code Review Comments](https://go.dev/wiki/CodeReviewComments) — The Go Authors (`go-code-review-comments`)

### `modern-stdlib-helpers`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `advisory` (`golang.modernize`; `deterministic`; `golangci-lint`; `check_fragments`) | Go hygiene / Modern standard library and data / `list-modern-stdlib` | — |

- **Prefer Go 1.21-1.26 stdlib idioms:** Use `slices`, `maps`, `cmp.Or`, `min`/`max`, `clear`, `strings.Cut`/`CutPrefix`/`CutSuffix`, `iter.Seq` / `iter.Seq2` (`strings.SplitSeq`, `strings.Lines`), `omitzero` JSON struct tags for zero-value structs such as `time.Time`, and `any` instead of `interface{}`.

- [Go 1.24 Release Notes](https://go.dev/doc/go1.24) — The Go Authors, 2025 (`go-124-notes`, `go-124-notes.html`, CSS `#excerpt`)

  > a struct field with the new omitzero option

### `lint-errorlint`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `unanchored` | `advisory` (`golang.errorlint`; `deterministic`; `golangci-lint`; `check_fragments`) | Go hygiene / Linter-enforced invariants / `list-linters` | — |

- **`golang.errorlint`** (`golangci-lint`)

- [Google Go Style Guide](https://google.github.io/styleguide/go/best-practices) — Google (`google-go-best-practices`)

- [Go 1.26 Release Notes](https://go.dev/doc/go1.26) — The Go Authors, 2026 (`go-126-notes`, `go-126-notes.html`, CSS `#excerpt`)

  > AsType

<details>
<summary><b>Derivation chain</b> (<code>1</code> step)</summary>

- Step 1: `lint-errorlint` -> `wrap-and-inspect-errors` (`node`)

</details>

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint errorlint.

</details>

### `lint-modernize`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `advisory` (`golang.modernize`; `deterministic`; `golangci-lint`; `check_fragments`) | Go hygiene / Linter-enforced invariants / `list-linters` | — |

- **`golang.modernize`** (`golangci-lint`)

- [Go 1.24 Release Notes](https://go.dev/doc/go1.24) — The Go Authors, 2025 (`go-124-notes`, `go-124-notes.html`, CSS `#excerpt`)

  > a struct field with the new omitzero option

<details>
<summary><b>Derivation chain</b> (<code>1</code> step)</summary>

- Step 1: `lint-modernize` -> `modern-stdlib-helpers` (`node`)

</details>

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint modernize.

</details>

## Personal preferences

### `pure-core-thin-shell`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go hygiene / Package design and boundaries / `list-architecture` | — |

- **Pure core, thin shell:** Keep domain logic in pure functions taking and returning values, and push filesystem, network, clock, and environment I/O to edge adapters behind small consumer-defined interfaces.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Keeps unit tests fast and deterministic without mocks or global overrides.

</details>

### `table-driven-dispatch`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go hygiene / Package design and boundaries / `list-architecture` | — |

- **Data over control flow:** Replace three or more repeated predicate branches or parallel slices with a lookup map or struct slice table.

### `rejected-init-io`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` (`rejected`) | `unanchored` | `prompt_only` | Go hygiene / Package design and boundaries / `list-architecture` | — |

Load configuration files or open network connections inside package `init()` functions.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Rejected because init() cannot return errors and executes implicitly during import, breaking tests and CLI help paths.

</details>

### `absorbed-basic-err-check`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go hygiene / Errors as values / `list-errors` | — |

- **Guard clauses and explicit `err != nil` checks:** Check returned `error` values with `if err != nil` and use early returns to keep the happy path unindented.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Standard Go guard-clause idiom absorbed by frontier models.

</details>

### `rejected-string-error-matching`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` (`rejected`) | `unanchored` | `prompt_only` | Go hygiene / Errors as values / `list-errors` | — |

Match expected errors by checking `strings.Contains(err.Error(), ...)` in production code.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Rejected because error text is unstable; callers must match sentinel errors or typed errors via errors.Is and errors.As/AsType.

</details>

### `absorbed-gofmt-and-loopvar`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go hygiene / Modern standard library and data / `list-modern-stdlib` | — |

- **Baseline `gofmt` and Go 1.22 loop scoping:** Format Go code with `gofmt` using tabs and rely on per-iteration loop variable scoping introduced in Go 1.22.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Absorbed baseline formatting and Go 1.22 loop semantics.

</details>

### `related-skills-list`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go hygiene / Related skills / `list-related` | — |

- `golang-concurrency`: goroutine lifecycles, `context.Context`, `errgroup`, channels, and mutexes.

## Uncited rules

### Go hygiene (`sec-root`)

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `prompt_only` | Go hygiene | — |

Idiomatic Go design grounded in a pure core over explicit values, narrow consumer-side interfaces, inspectable errors, and modern standard-library helpers.

### `lint-errcheck`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `advisory` (`golang.errcheck`; `deterministic`; `golangci-lint`; `check_fragments`) | Go hygiene / Linter-enforced invariants / `list-linters` | — |

- **`golang.errcheck`** (`golangci-lint`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint errcheck with check-type-assertions and check-blank.

</details>

### `lint-nilerr`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `advisory` (`golang.nilerr`; `deterministic`; `golangci-lint`; `check_fragments`) | Go hygiene / Linter-enforced invariants / `list-linters` | — |

- **`golang.nilerr`** (`golangci-lint`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced via golangci-lint nilerr.

</details>

### `lint-nilnil`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `advisory` (`golang.nilnil`; `deterministic`; `golangci-lint`; `check_fragments`) | Go hygiene / Linter-enforced invariants / `list-linters` | — |

- **`golang.nilnil`** (`golangci-lint`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced via golangci-lint nilnil.

</details>

### `lint-exhaustive`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `advisory` (`golang.exhaustive`; `deterministic`; `golangci-lint`; `check_fragments`) | Go hygiene / Linter-enforced invariants / `list-linters` | — |

- **`golang.exhaustive`** (`golangci-lint`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced via golangci-lint exhaustive with default-signifies-exhaustive.

</details>

### `lint-copyloopvar`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `advisory` (`golang.copyloopvar`; `deterministic`; `golangci-lint`; `check_fragments`) | Go hygiene / Linter-enforced invariants / `list-linters` | — |

- **`golang.copyloopvar`** (`golangci-lint`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint copyloopvar.

</details>

### `lint-intrange`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `advisory` (`golang.intrange`; `deterministic`; `golangci-lint`; `check_fragments`) | Go hygiene / Linter-enforced invariants / `list-linters` | — |

- **`golang.intrange`** (`golangci-lint`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint intrange.

</details>

### `lint-revive`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `advisory` (`golang.revive`; `deterministic`; `golangci-lint`; `check_fragments`) | Go hygiene / Linter-enforced invariants / `list-linters` | — |

- **`golang.revive`** (`golangci-lint`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint revive.

</details>

### `lint-gocritic`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `advisory` (`golang.gocritic`; `deterministic`; `golangci-lint`; `check_fragments`) | Go hygiene / Linter-enforced invariants / `list-linters` | — |

- **`golang.gocritic`** (`golangci-lint`)

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint gocritic.

</details>
