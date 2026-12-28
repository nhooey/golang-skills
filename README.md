# golang-skills

Agent skills for writing Go, packaged as a Nix flake with [`agent-skills-nix`](https://github.com/nhooey/agent-skills-nix).

Each skill lives under [`skills/`](skills/) with a `golang-` slug and a single-line trigger `description` so skills show up cleanly in autocomplete lists.
Declarative skill manifests and citations live under [`sources/`](sources/) and compile into agent-facing skills under [`skills/`](skills/), full handbooks, rationale, and provenance under [`meta/`](meta/), and `golangci-lint` v2 configs under [`linters/`](linters/).

## Skills

| Skill | Scope |
| --- | --- |
| [`golang-concurrency`](skills/golang-concurrency/SKILL.md) | Goroutine exit ownership, `context.Context` propagation and cancellation causes, bounded `errgroup` fan-out, `WaitGroup.Go`, channels vs. mutexes, and leak/race prevention. |
| [`golang-http-services`](skills/golang-http-services/SKILL.md) | Production `net/http` server and client timeouts, `http.MaxBytesReader`, `ServeMux` routing, graceful shutdown, `log/slog` logging, `os.Root` jailing, and parameterized `database/sql`. |
| [`golang-hygiene`](skills/golang-hygiene/SKILL.md) | Pure core and thin I/O shell, small consumer-side interfaces, explicit `%w` error wrapping with `errors.Is`/`errors.AsType`, zero values, boundary copies, and modern stdlib helpers. |
| [`golang-performance`](skills/golang-performance/SKILL.md) | Measurement-driven optimization with `benchstat`, targeted `pprof` profiles, escape analysis, allocation discipline, and `GOMEMLIMIT` / GC pressure control. |
| [`golang-testing`](skills/golang-testing/SKILL.md) | Table-driven subtests, `t.Context()`/`t.TempDir()`/`t.ArtifactDir()`/`t.Cleanup()`, deterministic `testing/synctest` bubbles, native `testing.F` fuzzing, and `for b.Loop()` benchmarks. |
| [`golang-tooling`](skills/golang-tooling/SKILL.md) | `go.mod` `tool` directives, `go.work` scoping, `golangci-lint` v2 configs, `govulncheck` call-graph auditing, reproducible builds, and Nix `buildGoModule` packaging. |

## Linter configuration

The composed `golangci-lint` v2 configuration lives at [`linters/.golangci.yaml`](linters/.golangci.yaml) alongside per-skill configs under `linters/golang-*/.golangci.yaml` and tool-agnostic manifests (`check-fragments.json`, `hook-triggers.json`).

## Usage with Nix

Build every skill or an individual skill derivation:

```bash
# Build all skills (aggregate package `agent-skills-nhooey-golang-all`, also `default`)
nix build github:nhooey/golang-skills

# Build a single skill
nix build github:nhooey/golang-skills#agent-skill-nhooey-golang-hygiene
```

Package outputs:

- `agent-skills-nhooey-golang-all` — aggregate of all six Go skills (also `default`).
- `agent-skill-nhooey-golang-concurrency`
- `agent-skill-nhooey-golang-http-services`
- `agent-skill-nhooey-golang-hygiene`
- `agent-skill-nhooey-golang-performance`
- `agent-skill-nhooey-golang-testing`
- `agent-skill-nhooey-golang-tooling`

Each skill derivation installs `$out/share/agent-skills/<skill>/SKILL.md` for consumption via `agent-skills-nix`, Home Manager, or `.agents/skills.yaml`.

## Development

Enter the development shell with `nix develop` and run `menu` to list commands:

- `check`: runs `nix flake check` (builds every skill package, validates skill layout, single-line trigger descriptions, lint rules, shipped links, startup token budget, public-leak guard, flake lock deduplication, `.agents/skills.yaml` schema, and `treefmt`).
- `fmt`: formats `.nix`, `.sh`, `.yaml`/`.yml`, and `.md` (one sentence per line) via `nix fmt`.
- `update-flake`: updates root and `dev/` flake inputs.

## License

[MIT](LICENSE)
