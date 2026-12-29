<!-- tier: standard -->

# Go tooling, linting, and Nix packaging

Reproducible Go module and workspace management, `golangci-lint` v2 configuration, `govulncheck` call-graph auditing, and Nix `buildGoModule` hygiene.

## Modules, tool directives, and workspaces

- **Use `go.mod` `tool` directives (Go 1.24+):** Add Go tools with `go get -tool` and run via `go tool` (including `//go:generate`) instead of `tools.go` or global `go install`.
- **`go.work` discipline:** Commit `go.work` only for coupled monorepos; gitignore ad-hoc local workspaces.

## Static analysis and vulnerability scanning

- **`golangci-lint` v2 schema:** Set `version: "2"`, `linters.default: standard`, `linters.exclusions.presets`, top-level `formatters`, and `run.relative-path-mode: cfg` (no v1 `disable-all`).
- **Static + reachability gates:** Run `go vet ./...`, `govulncheck ./...` (call-graph reachability), and `modernize` checks.

## Reproducible builds and Nix packaging

- **Nix `buildGoModule` hygiene:** Pin `subPackages`, `proxyVendor = true` + `vendorHash`, `env.CGO_ENABLED = 0` for pure Go, `ldflags = [ "-s" "-w" ]`, and `-trimpath`; keep repo binaries out of `devShells.default`.

## Linter-enforced invariants

- **Never write bare `//nolint`:** Always name the exact linter and explain why (`//nolint:gosec // validated by os.Root`).

## Related skills

- `golang-hygiene`: idiomatic Go rules checked by `errcheck`, `errorlint`, `revive`, and `modernize`.
- `golang-testing`: test suites, `-race`, and `usetesting` / `thelper` checks.
- `golang-performance`: `benchstat` and `pprof` profiling workflows.
- `nix-flakes`: flake structure, `flake-parts` partitions, `devshell`, and `treefmt-nix` conventions.
