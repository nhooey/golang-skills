# Rationale

## Included maintainer rationale

- **`lint-containedctx`**:
  - **maintainer:** Enforced mechanically via golangci-lint containedctx.
- **`lint-contextcheck`**:
  - **maintainer:** Enforced mechanically via golangci-lint contextcheck.
- **`lint-fatcontext`**:
  - **maintainer:** Enforced mechanically via golangci-lint fatcontext.
- **`lint-govet-copylocks`**:
  - **maintainer:** Enforced via golangci-lint govet with enable-all minus fieldalignment.
- **`lint-noctx`**:
  - **maintainer:** Enforced mechanically via golangci-lint noctx.

## Omitted items

- **`absorbed-race-detector`** (declared `included`):
  - **classifier:** Omitted from profile "frontier" because concept is marked model_absorbed.
  - **maintainer:** Basic race-detector invocation is absorbed by frontier models.

## Rejected items

- **`rejected-unbounded-goroutines`**:
  - **maintainer:** Rejected because unbounded goroutines exhaust memory and leak when downstream calls stall.

## Rejected alternatives

- **`errgroup-bounded-fanout` — Unbounded go func() loop over user-controlled input slices**
  - **witnesses:** `w-go-errgroup-pkg`
  - **maintainer:** Unbounded fan-out causes OOM, socket exhaustion, and thundering-herd failures under load.

## Profile coverage matrix

| Node | complete | legacy | small | frontier | linters |
| --- | --- | --- | --- | --- | --- |
| `sec-root` | full | full | full | full | — |
| `sec-lifecycles` | full | full | full | full | — |
| `list-lifecycles` | full | full | full | full | — |
| `own-goroutine-exit` | full | full | cue | full | — |
| `errgroup-bounded-fanout` | full | full | cue | full | — |
| `waitgroup-go` | full | full | cue | full | — |
| `rejected-unbounded-goroutines` | rejected | rejected | rejected | rejected | — |
| `sec-context` | full | full | full | full | — |
| `list-context` | full | full | full | full | — |
| `context-cause-and-afterfunc` | full | full | cue | full | — |
| `context-first-arg-no-values` | full | full | cue | cue | — |
| `sec-sync` | full | full | full | full | — |
| `list-sync` | full | full | full | full | — |
| `channels-vs-mutexes` | full | full | cue | full | — |
| `absorbed-race-detector` | full | omit (absorbed) | omit (absorbed) | omit (absorbed) | — |
| `sec-linters` | full | full | full | full | — |
| `list-linters` | full | full | full | full | — |
| `lint-contextcheck` | full | full | full | full | linter (golangci-lint) |
| `lint-containedctx` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-fatcontext` | full | full | full | full | linter (golangci-lint) |
| `lint-noctx` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-govet-copylocks` | full | linter | linter | linter | linter (golangci-lint) |
| `sec-related` | full | full | full | full | — |
| `list-related` | full | full | full | full | — |
| `related-skills-list` | full | full | full | full | — |
