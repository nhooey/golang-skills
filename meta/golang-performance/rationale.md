# Rationale

## Included maintainer rationale

- **`lint-makezero`**:
  - **maintainer:** Enforced mechanically via golangci-lint makezero.
- **`lint-perfsprint`**:
  - **maintainer:** Enforced mechanically via golangci-lint perfsprint.
- **`lint-prealloc`**:
  - **maintainer:** Enforced mechanically via golangci-lint prealloc.

## Omitted items

- **`absorbed-string-concat-loop`** (declared `included`):
  - **classifier:** Omitted from profile "frontier" because concept is marked model_absorbed.
  - **maintainer:** Basic string-concatenation loop avoidance is absorbed by frontier models.

## Rejected items

- **`rejected-unmeasured-unsafe`**:
  - **maintainer:** Rejected because unsafe aliasing risks memory corruption and violates immutability invariants without measured benefit.

## Rejected alternatives

- **`benchstat-workflow` — Micro-optimizing from a single unrepeated benchmark run or intuition**
  - **witnesses:** `w-go-benchstat`
  - **maintainer:** Single benchmark runs reflect CPU frequency scaling and noise while sacrificing code clarity.

## Profile coverage matrix

| Node | complete | legacy | small | frontier | linters |
| --- | --- | --- | --- | --- | --- |
| `sec-root` | full | full | full | full | — |
| `sec-measure` | full | full | full | full | — |
| `list-measure` | full | full | full | full | — |
| `benchstat-workflow` | full | full | cue | full | — |
| `pprof-and-trace` | full | full | cue | full | — |
| `rejected-unmeasured-unsafe` | rejected | rejected | rejected | rejected | — |
| `sec-allocations-gc` | full | full | full | full | — |
| `list-allocations-gc` | full | full | full | full | — |
| `escape-analysis-and-buffers` | full | full | cue | full | — |
| `gc-pressure-and-runtime` | full | full | cue | full | — |
| `absorbed-string-concat-loop` | full | omit (absorbed) | omit (absorbed) | omit (absorbed) | — |
| `sec-linters` | full | full | full | full | — |
| `list-linters` | full | full | full | full | — |
| `lint-prealloc` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-perfsprint` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-makezero` | full | full | full | full | linter (golangci-lint) |
| `sec-related` | full | full | full | full | — |
| `list-related` | full | full | full | full | — |
| `related-skills-list` | full | full | full | full | — |
