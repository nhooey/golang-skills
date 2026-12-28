# Rationale

## Included maintainer rationale

- **`lint-copyloopvar`**:
  - **maintainer:** Enforced mechanically via golangci-lint copyloopvar.
- **`lint-errcheck`**:
  - **maintainer:** Enforced mechanically via golangci-lint errcheck with check-type-assertions and check-blank.
- **`lint-errorlint`**:
  - **maintainer:** Enforced mechanically via golangci-lint errorlint.
- **`lint-exhaustive`**:
  - **maintainer:** Enforced via golangci-lint exhaustive with default-signifies-exhaustive.
- **`lint-gocritic`**:
  - **maintainer:** Enforced mechanically via golangci-lint gocritic.
- **`lint-intrange`**:
  - **maintainer:** Enforced mechanically via golangci-lint intrange.
- **`lint-modernize`**:
  - **maintainer:** Enforced mechanically via golangci-lint modernize.
- **`lint-nilerr`**:
  - **maintainer:** Enforced via golangci-lint nilerr.
- **`lint-nilnil`**:
  - **maintainer:** Enforced via golangci-lint nilnil.
- **`lint-revive`**:
  - **maintainer:** Enforced mechanically via golangci-lint revive.
- **`pure-core-thin-shell`**:
  - **maintainer:** Keeps unit tests fast and deterministic without mocks or global overrides.

## Omitted items

- **`absorbed-basic-err-check`** (declared `included`):
  - **classifier:** Omitted from profile "frontier" because concept is marked model_absorbed.
  - **maintainer:** Standard Go guard-clause idiom absorbed by frontier models.
- **`absorbed-gofmt-and-loopvar`** (declared `included`):
  - **classifier:** Omitted from profile "frontier" because concept is marked model_absorbed.
  - **maintainer:** Absorbed baseline formatting and Go 1.22 loop semantics.

## Rejected items

- **`rejected-init-io`**:
  - **maintainer:** Rejected because init() cannot return errors and executes implicitly during import, breaking tests and CLI help paths.
- **`rejected-string-error-matching`**:
  - **maintainer:** Rejected because error text is unstable; callers must match sentinel errors or typed errors via errors.Is and errors.As/AsType.

## Rejected alternatives

- **`avoid-init-and-globals` — Package-level singleton clients initialized in init()**
  - **witnesses:** `w-uber-go-style`
  - **maintainer:** Hidden initialization couples tests, hides startup errors, and prevents parallel isolation.

## Profile coverage matrix

| Node | complete | legacy | small | frontier | linters |
| --- | --- | --- | --- | --- | --- |
| `sec-root` | full | full | full | full | — |
| `sec-architecture` | full | full | full | full | — |
| `list-architecture` | full | full | full | full | — |
| `pure-core-thin-shell` | full | full | cue | full | — |
| `consumer-side-interfaces` | full | full | cue | cue | — |
| `avoid-init-and-globals` | full | full | cue | cue | — |
| `table-driven-dispatch` | full | full | cue | cue | — |
| `zero-value-and-boundary-copies` | full | full | cue | full | — |
| `package-naming-and-stutter` | full | full | cue | cue | — |
| `rejected-init-io` | rejected | rejected | rejected | rejected | — |
| `sec-errors` | full | full | full | full | — |
| `list-errors` | full | full | full | full | — |
| `wrap-and-inspect-errors` | full | full | cue | full | — |
| `handle-errors-once-no-panic` | full | full | cue | cue | — |
| `absorbed-basic-err-check` | full | omit (absorbed) | omit (absorbed) | omit (absorbed) | — |
| `rejected-string-error-matching` | rejected | rejected | rejected | rejected | — |
| `sec-modern-stdlib` | full | full | full | full | — |
| `list-modern-stdlib` | full | full | full | full | — |
| `modern-stdlib-helpers` | full | full | cue | full | — |
| `absorbed-gofmt-and-loopvar` | full | omit (absorbed) | omit (absorbed) | omit (absorbed) | — |
| `sec-linters` | full | full | full | full | — |
| `list-linters` | full | full | full | full | — |
| `lint-errcheck` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-errorlint` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-nilerr` | full | full | full | full | linter (golangci-lint) |
| `lint-nilnil` | full | full | full | full | linter (golangci-lint) |
| `lint-exhaustive` | full | full | full | full | linter (golangci-lint) |
| `lint-modernize` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-copyloopvar` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-intrange` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-revive` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-gocritic` | full | linter | linter | linter | linter (golangci-lint) |
| `sec-related` | full | full | full | full | — |
| `list-related` | full | full | full | full | — |
| `related-skills-list` | full | full | full | full | — |
