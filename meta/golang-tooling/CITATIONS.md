# Citations — Go tooling, linting, and Nix packaging

Load when configuring Go modules, workspaces, golangci-lint v2, govulncheck, or Nix Go builds; not for Go idioms.

## Summary

| Category | Bucket | Count |
| --- | --- | ---: |
| Origin | [Cited engineering advice](#cited-engineering-advice) (`cited`) | 7 |
| Origin | [Personal preferences](#personal-preferences) (`original`) | 4 |
| Origin | [Uncited rules](#uncited-rules) (`uncited`) | 1 |
| Drift | Fresh (`fresh`) | 7 |
| Drift | Ambient update (`ambient_update`) | 0 |
| Drift | Context drift (`context_drift`) | 0 |
| Drift | Quote drift (`quote_drift`) | 0 |
| Drift | Unanchored (`unanchored`) | 5 |
| Enforcement (`norma`) | Blocking (`blocking`) | 0 |
| Enforcement (`norma`) | Advisory (`advisory`) | 3 |
| Enforcement (`norma`) | Prompt-only (`prompt_only`) | 9 |
| Total | All items | 12 |

## Cited engineering advice

### `go-mod-tool-directive`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go tooling, linting, and Nix packaging / Modules, tool directives, and workspaces / `list-modules-and-tools` | — |

- **Pin Go CLI tools with `go.mod` `tool` directives (Go 1.24+):** Register generators and checkers via `go get -tool <pkg>` and invoke them with `go tool <name>` (including `//go:generate go tool ...`) instead of legacy `tools.go` blank-import workarounds or unpinned global `go install`.

- [Go 1.24 Release Notes](https://go.dev/doc/go1.24) — The Go Authors, 2025 (`go-124-notes`, `go-124-notes.html`, CSS `#excerpt`)

  > Go modules can now track executable dependencies using tool directives in

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> rejected alternative)</summary>

- **Rejected alternative:** Legacy tools.go blank-import file or unpinned CI go install @latest (`w-go-124-notes`) — tools.go pollutes build tags and @latest causes non-reproducible CI breaks.

</details>

### `go-work-policy`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go tooling, linting, and Nix packaging / Modules, tool directives, and workspaces / `list-modules-and-tools` | — |

- **Scope `go.work` intentionally:** Commit `go.work` only in tightly coupled multi-module monorepos where every contributor shares the same module layout; keep ad-hoc cross-repo `go.work` files untracked and gitignored.

- [Go Modules Reference](https://go.dev/ref/mod) — The Go Authors (`go-modules-ref`, `go-modules-ref.html`, CSS `#excerpt`)

  > A workspace can be declared in a go.work file

### `golangci-lint-v2-schema`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `advisory` (`golang.nolintlint`, `golang.staticcheck`; `deterministic`; `golangci-lint`; `check_fragments`) | Go tooling, linting, and Nix packaging / Static analysis and vulnerability scanning / `list-lint-and-vuln` | — |

- **Write strict `golangci-lint` v2 configs (`version: "2"`):** Declare `version: "2"`, select `linters.default: standard` (never legacy v1 `enable-all` / `disable-all`), opt into `linters.exclusions.presets`, place `gofmt` / `goimports` under top-level `formatters`, and anchor config-relative paths with `run.relative-path-mode: cfg` or `${base-path}`.

- [golangci-lint v2 Configuration Documentation](https://golangci-lint.run/docs/configuration/file/) — golangci-lint contributors (`golangci-lint-v2`, `golangci-lint-v2.html`, CSS `#excerpt`)

  > Defines the configuration version.

### `govulncheck-and-vet`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go tooling, linting, and Nix packaging / Static analysis and vulnerability scanning / `list-lint-and-vuln` | — |

- **Gate with `go vet` and `govulncheck ./...`:** Run `go vet ./...` on every change and `govulncheck ./...` in CI or release checks to report only vulnerabilities reachable along your call graph rather than noisy dependency-list CVE alerts.

- [Go Vulnerability Management (govulncheck)](https://go.dev/doc/security/vuln/) — The Go Authors (`govulncheck-docs`, `govulncheck-docs.html`, CSS `#excerpt`)

  > To start using govulncheck, run the following from your project:

### `nix-build-go-module`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `prompt_only` | Go tooling, linting, and Nix packaging / Reproducible builds and Nix packaging / `list-nix-packaging` | — |

- **Package Go cleanly with Nix `buildGoModule`:** Always specify `subPackages` (so helper/example binaries are not built inadvertently), use `proxyVendor = true` with a pinned `vendorHash` (refreshing via `lib.fakeHash`), set `env.CGO_ENABLED = 0;` for pure-Go static binaries, strip symbols with `ldflags = [ "-s" "-w" ]`, and pass `-trimpath` for reproducible builds.

- [Nixpkgs Manual - Go Packaging (buildGoModule)](https://nixos.org/manual/nixpkgs/stable/#sec-language-go) — NixOS contributors (`nixpkgs-go-manual`, `nixpkgs-go-manual.html`, CSS `#excerpt`)

  > buildGoModule builds Go programs that use Go modules.

### `lint-staticcheck-baseline`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `advisory` (`golang.nolintlint`, `golang.staticcheck`; `deterministic`; `golangci-lint`; `check_fragments`) | Go tooling, linting, and Nix packaging / Linter-enforced invariants / `list-linters` | — |

- **`golang.staticcheck`** (`golangci-lint`)

- [golangci-lint v2 Configuration Documentation](https://golangci-lint.run/docs/configuration/file/) — golangci-lint contributors (`golangci-lint-v2`, `golangci-lint-v2.html`, CSS `#excerpt`)

  > Defines the configuration version.

<details>
<summary><b>Derivation chain</b> (<code>1</code> step)</summary>

- Step 1: `lint-staticcheck-baseline` -> `golangci-lint-v2-schema` (`node`)

</details>

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Establishes golangci-lint v2 baseline (default standard, exclusions presets, gofmt/goimports formatters, and staticcheck).

</details>

### `lint-nolintlint`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `cited` | `fresh` | `advisory` (`golang.nolintlint`, `golang.staticcheck`; `deterministic`; `golangci-lint`; `check_fragments`) | Go tooling, linting, and Nix packaging / Linter-enforced invariants / `list-linters` | — |

- **`golang.nolintlint`** (`golangci-lint`)

- [golangci-lint v2 Configuration Documentation](https://golangci-lint.run/docs/configuration/file/) — golangci-lint contributors (`golangci-lint-v2`, `golangci-lint-v2.html`, CSS `#excerpt`)

  > Defines the configuration version.

<details>
<summary><b>Derivation chain</b> (<code>1</code> step)</summary>

- Step 1: `lint-nolintlint` -> `golangci-lint-v2-schema` (`node`)

</details>

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Enforced mechanically via golangci-lint nolintlint with require-specific and require-explanation.

</details>

## Personal preferences

### `absorbed-go-mod-tidy`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go tooling, linting, and Nix packaging / Modules, tool directives, and workspaces / `list-modules-and-tools` | — |

- **Baseline `go.mod` hygiene:** Commit both `go.mod` and `go.sum` and run `go mod tidy` after changing imports or dependencies.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Basic go.mod and go.sum hygiene is absorbed by frontier models.

</details>

### `rejected-blanket-nolint`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` (`rejected`) | `unanchored` | `prompt_only` | Go tooling, linting, and Nix packaging / Static analysis and vulnerability scanning / `list-lint-and-vuln` | — |

Silence linter warnings with bare `//nolint` comments lacking a linter name or justification.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Rejected because bare //nolint masks unrelated correctness and security findings on the same line.

</details>

### `rejected-golangci-v1-syntax`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` (`rejected`) | `unanchored` | `prompt_only` | Go tooling, linting, and Nix packaging / Static analysis and vulnerability scanning / `list-lint-and-vuln` | — |

Author new `.golangci.yaml` files using legacy v1 `linters.disable-all: true` or top-level `linters-settings:`.

<details>
<summary><b>Rationale and alternatives</b> (<code>1</code> maintainer note)</summary>

- **Maintainer rationale:** Rejected because golangci-lint v2 replaced these with version "2", linters.default, and linters.settings.

</details>

### `related-skills-list`

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `original` | `unanchored` | `prompt_only` | Go tooling, linting, and Nix packaging / Related skills / `list-related` | — |

- `golang-hygiene`: idiomatic Go rules checked by `errcheck`, `errorlint`, `revive`, and `modernize`.

## Uncited rules

### Go tooling, linting, and Nix packaging (`sec-root`)

| Origin | Drift | Enforcement | Section | Verification |
| --- | --- | --- | --- | --- |
| `uncited` | `unanchored` | `prompt_only` | Go tooling, linting, and Nix packaging | — |

Reproducible Go module and workspace management, `golangci-lint` v2 configuration, `govulncheck` call-graph auditing, and Nix `buildGoModule` hygiene.
