# Rationale

## Included maintainer rationale

- **`lint-thelper`**:
  - **maintainer:** Enforced mechanically via golangci-lint thelper.
- **`lint-tparallel`**:
  - **maintainer:** Enforced mechanically via golangci-lint tparallel.
- **`lint-usetesting`**:
  - **maintainer:** Enforced mechanically via golangci-lint usetesting.

## Omitted items

- **`absorbed-table-driven-basics`** (declared `included`):
  - **classifier:** Omitted from profile "frontier" because concept is marked model_absorbed.
  - **maintainer:** Basic table-driven test syntax is absorbed by frontier models.

## Rejected items

- **`rejected-sleep-sync`**:
  - **maintainer:** Rejected because fixed sleeps flake on busy machines and slow down test suites; use synctest.Test or explicit channels/WaitGroups.

## Rejected alternatives

- **`synctest-bubbles` — Wall-clock time.Sleep retries in concurrent unit tests**
  - **witnesses:** `w-go-synctest-pkg`
  - **maintainer:** Wall-clock sleeps make CI slow and flaky under load; synctest advances fake time deterministically.

## Profile coverage matrix

| Node | complete | legacy | small | frontier | linters |
| --- | --- | --- | --- | --- | --- |
| `sec-root` | full | full | full | full | — |
| `sec-structure` | full | full | full | full | — |
| `list-structure` | full | full | full | full | — |
| `test-core-and-fakes` | full | full | cue | full | — |
| `modern-testing-helpers` | full | full | cue | full | — |
| `failure-messages-and-race` | full | full | cue | cue | — |
| `absorbed-table-driven-basics` | full | omit (absorbed) | omit (absorbed) | omit (absorbed) | — |
| `sec-concurrency-fuzz-bench` | full | full | full | full | — |
| `list-concurrency-fuzz-bench` | full | full | full | full | — |
| `synctest-bubbles` | full | full | cue | full | — |
| `native-fuzz-invariants` | full | full | cue | full | — |
| `benchmark-b-loop` | full | full | cue | full | — |
| `rejected-sleep-sync` | rejected | rejected | rejected | rejected | — |
| `sec-linters` | full | full | full | full | — |
| `list-linters` | full | full | full | full | — |
| `lint-thelper` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-tparallel` | full | full | full | full | linter (golangci-lint) |
| `lint-usetesting` | full | linter | linter | linter | linter (golangci-lint) |
| `sec-related` | full | full | full | full | — |
| `list-related` | full | full | full | full | — |
| `related-skills-list` | full | full | full | full | — |
