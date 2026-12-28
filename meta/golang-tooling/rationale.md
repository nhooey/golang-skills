# Rationale

## Included maintainer rationale

- **`lint-nolintlint`**:
  - **maintainer:** Enforced mechanically via golangci-lint nolintlint with require-specific and require-explanation.
- **`lint-staticcheck-baseline`**:
  - **maintainer:** Establishes golangci-lint v2 baseline (default standard, exclusions presets, gofmt/goimports formatters, and staticcheck).

## Omitted items

- **`absorbed-go-mod-tidy`** (declared `included`):
  - **classifier:** Omitted from profile "frontier" because concept is marked model_absorbed.
  - **maintainer:** Basic go.mod and go.sum hygiene is absorbed by frontier models.

## Rejected items

- **`rejected-blanket-nolint`**:
  - **maintainer:** Rejected because bare //nolint masks unrelated correctness and security findings on the same line.
- **`rejected-golangci-v1-syntax`**:
  - **maintainer:** Rejected because golangci-lint v2 replaced these with version "2", linters.default, and linters.settings.

## Rejected alternatives

- **`go-mod-tool-directive` — Legacy tools.go blank-import file or unpinned CI go install @latest**
  - **witnesses:** `w-go-124-notes`
  - **maintainer:** tools.go pollutes build tags and @latest causes non-reproducible CI breaks.

## Profile coverage matrix

| Node | complete | legacy | small | frontier | linters |
| --- | --- | --- | --- | --- | --- |
| `sec-root` | full | full | full | full | — |
| `sec-modules-and-tools` | full | full | full | full | — |
| `list-modules-and-tools` | full | full | full | full | — |
| `go-mod-tool-directive` | full | full | cue | full | — |
| `go-work-policy` | full | full | cue | cue | — |
| `absorbed-go-mod-tidy` | full | omit (absorbed) | omit (absorbed) | omit (absorbed) | — |
| `sec-lint-and-vuln` | full | full | full | full | — |
| `list-lint-and-vuln` | full | full | full | full | — |
| `golangci-lint-v2-schema` | full | full | cue | full | — |
| `govulncheck-and-vet` | full | full | cue | cue | — |
| `rejected-blanket-nolint` | rejected | rejected | rejected | rejected | — |
| `rejected-golangci-v1-syntax` | rejected | rejected | rejected | rejected | — |
| `sec-nix-packaging` | full | full | full | full | — |
| `list-nix-packaging` | full | full | full | full | — |
| `nix-build-go-module` | full | full | cue | full | — |
| `sec-linters` | full | full | full | full | — |
| `list-linters` | full | full | full | full | — |
| `lint-staticcheck-baseline` | full | linter | linter | linter | linter (golangci-lint) |
| `lint-nolintlint` | full | full | full | full | linter (golangci-lint) |
| `sec-related` | full | full | full | full | — |
| `list-related` | full | full | full | full | — |
| `related-skills-list` | full | full | full | full | — |
