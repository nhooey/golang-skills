# Go tooling, linting, and Nix packaging

Reproducible Go module and workspace management, `golangci-lint` v2 configuration, `govulncheck` call-graph auditing, and Nix `buildGoModule` hygiene.

## Modules, tool directives, and workspaces

- **Pin Go CLI tools with `go.mod` `tool` directives (Go 1.24+):** Register generators and checkers via `go get -tool <pkg>` and invoke them with `go tool <name>` (including `//go:generate go tool ...`) instead of legacy `tools.go` blank-import workarounds or unpinned global `go install`.
  Keep non-Go tools in your Nix dev shell rather than `go.mod`.
- **Scope `go.work` intentionally:** Commit `go.work` only in tightly coupled multi-module monorepos where every contributor shares the same module layout; keep ad-hoc cross-repo `go.work` files untracked and gitignored.
- **Baseline `go.mod` hygiene:** Commit both `go.mod` and `go.sum` and run `go mod tidy` after changing imports or dependencies.

## Static analysis and vulnerability scanning

- **Write strict `golangci-lint` v2 configs (`version: "2"`):** Declare `version: "2"`, select `linters.default: standard` (never legacy v1 `enable-all` / `disable-all`), opt into `linters.exclusions.presets`, place `gofmt` / `goimports` under top-level `formatters`, and anchor config-relative paths with `run.relative-path-mode: cfg` or `${base-path}`.
  Run `golangci-lint migrate` when upgrading existing v1 configs.
- **Gate with `go vet` and `govulncheck ./...`:** Run `go vet ./...` on every change and `govulncheck ./...` in CI or release checks to report only vulnerabilities reachable along your call graph rather than noisy dependency-list CVE alerts.
  Use `go fix` / `modernize` analyzers to adopt newer Go standard library APIs mechanically.

## Reproducible builds and Nix packaging

- **Package Go cleanly with Nix `buildGoModule`:** Always specify `subPackages` (so helper/example binaries are not built inadvertently), use `proxyVendor = true` with a pinned `vendorHash` (refreshing via `lib.fakeHash`), set `env.CGO_ENABLED = 0;` for pure-Go static binaries, strip symbols with `ldflags = [ "-s" "-w" ]`, and pass `-trimpath` for reproducible builds.
  Keep compiled repo packages out of `devShells.default` so `nix develop` stays instant across edits.

## Linter-enforced invariants

- **`golang.staticcheck`** (`golangci-lint`)
  - Run `staticcheck` on top of the `standard` linter baseline and standard `gofmt`/`goimports` formatters.
- **`golang.nolintlint`** (`golangci-lint`)
  - **Never write bare `//nolint`:** Always name the exact linter and explain why (`//nolint:gosec // validated by os.Root`).

## Related skills

- `golang-hygiene`: idiomatic Go rules checked by `errcheck`, `errorlint`, `revive`, and `modernize`.
- `golang-testing`: test suites, `-race`, and `usetesting` / `thelper` checks.
- `golang-performance`: `benchstat` and `pprof` profiling workflows.
- `nix-flakes`: flake structure, `flake-parts` partitions, `devshell`, and `treefmt-nix` conventions.
- Smaller-model tiers: [model-tiers/standard.md](model-tiers/standard.md) and [model-tiers/compact.md](model-tiers/compact.md).
