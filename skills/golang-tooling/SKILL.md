---
applies_to:
  - '**/go.mod'
  - '**/go.work'
  - '**/.golangci.yaml'
  - '**/.golangci.yml'
  - '**/*.nix'
description: Load when configuring Go modules, workspaces, golangci-lint v2, govulncheck, or Nix Go builds; not for Go idioms.
name: golang-tooling
tags:
  - golang
  - tooling
  - linting
  - nix
---

# Go tooling, linting, and Nix packaging

Reproducible Go module and workspace management, `golangci-lint` v2 configuration, `govulncheck` call-graph auditing, and Nix `buildGoModule` hygiene.

## Modules, tool directives, and workspaces

- **Pin Go CLI tools with `go.mod` `tool` directives (Go 1.24+):** Register generators and checkers via `go get -tool <pkg>` and invoke them with `go tool <name>` (including `//go:generate go tool ...`) instead of legacy `tools.go` blank-import workarounds or unpinned global `go install`.
  Keep non-Go tools in your Nix dev shell rather than `go.mod`.
- **`go.work` discipline:** Commit `go.work` only for coupled monorepos; gitignore ad-hoc local workspaces.

## Static analysis and vulnerability scanning

- **Write strict `golangci-lint` v2 configs (`version: "2"`):** Declare `version: "2"`, select `linters.default: standard` (never legacy v1 `enable-all` / `disable-all`), opt into `linters.exclusions.presets`, place `gofmt` / `goimports` under top-level `formatters`, and anchor config-relative paths with `run.relative-path-mode: cfg` or `${base-path}`.
  Run `golangci-lint migrate` when upgrading existing v1 configs.
- **Static + reachability gates:** Run `go vet ./...`, `govulncheck ./...` (call-graph reachability), and `modernize` checks.

## Reproducible builds and Nix packaging

- **Package Go cleanly with Nix `buildGoModule`:** Always specify `subPackages` (so helper/example binaries are not built inadvertently), use `proxyVendor = true` with a pinned `vendorHash` (refreshing via `lib.fakeHash`), set `env.CGO_ENABLED = 0;` for pure-Go static binaries, strip symbols with `ldflags = [ "-s" "-w" ]`, and pass `-trimpath` for reproducible builds.
  Keep compiled repo packages out of `devShells.default` so `nix develop` stays instant across edits.

## Linter-enforced invariants

- **Keep `staticcheck` and standard formatters green:** Run `staticcheck` on top of the `standard` linter baseline with `gofmt` and `goimports`.
- **Never write bare `//nolint`:** Always name the exact linter and explain why (`//nolint:gosec // validated by os.Root`).

## Related skills

- `golang-hygiene`: idiomatic Go rules checked by `errcheck`, `errorlint`, `revive`, and `modernize`.
- `golang-testing`: test suites, `-race`, and `usetesting` / `thelper` checks.
- `golang-performance`: `benchstat` and `pprof` profiling workflows.
- `nix-flakes`: flake structure, `flake-parts` partitions, `devshell`, and `treefmt-nix` conventions.
