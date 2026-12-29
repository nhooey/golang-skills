# golang-skills

Agent skills for writing Go, packaged as a Nix flake with [`agent-skills-nix`](https://github.com/nhooey/agent-skills-nix).

Each skill lives under [`skills/`](skills/) with a `golang-` slug and a single-line trigger `description` so skills show up cleanly in autocomplete lists.
Declarative skill manifests and citations live under [`sources/`](sources/) and compile via [`agent-skills-citena`](https://github.com/nhooey/agent-skills-citena) into frontier skills and smaller-model tiers (`model-tiers/standard.md`, `model-tiers/compact.md`) under [`skills/`](skills/), handbooks, rationale, and provenance under [`meta/`](meta/), and `norma` check-fragment catalogs plus a [`norma`](https://github.com/nhooey/norma)-composed `golangci-lint` v2 config under [`linters/`](linters/).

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

Per-skill check-fragment catalogs live at `linters/golang-*/check-fragments.yaml` and merge into [`linters/check-fragments.yaml`](linters/check-fragments.yaml).
[`norma`](https://github.com/nhooey/norma) resolves [`linters/norma.yaml`](linters/norma.yaml) against the merged catalog to compose [`linters/.golangci.yaml`](linters/.golangci.yaml).
Both the aggregate package and every per-skill package expose their `check-fragments.yaml` path via `passthru.checkFragments` for downstream `norma` consumption.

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

Each skill derivation installs `$out/share/agent-skills/<skill>/SKILL.md` (alongside `model-tiers/{standard,compact}.md`) and exports `passthru.checkFragments` for consumption via `agent-skills-nix`, `norma`, Home Manager, or `.agents/skills.yaml`.

## Development

Enter the development shell with `nix develop` and run `menu` to list commands:

- **`check`**: runs `nix flake check` (builds every skill package, validates skill layout, single-line trigger descriptions, lint rules, shipped links, startup token budget, public-leak guard, flake lock deduplication, `.agents/skills.yaml` schema, compiled skill and `norma` parity, `passthru.checkFragments` schema validation, and `treefmt`).
- **`compile-skills`**: verifies all manifests with `agent-skills-citena`, recompiles `skills/`, `meta/`, and `linters/golang-*/check-fragments.yaml`, merges `linters/check-fragments.yaml`, composes `linters/.golangci.yaml` via `norma`, and validates all outputs.
- **`fmt`**: formats `.nix`, `.sh`, `.yaml`/`.yml`, and `.md` (one sentence per line) via `nix fmt`.
- **`update-flake`**: updates root and `dev/` flake inputs.

## License

[MIT](LICENSE)
