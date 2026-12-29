# golang-skills

Agent skills for writing Go, packaged as a Nix flake with `agent-skills-nix`.

Individual skill directories live under `skills/` using `golang-` slugs (not `go-`), matching the repository name and avoiding ambiguity.
Project skills are declared in `.agents/skills.yaml` and reconciled into `.agents/skills/` via `agent-skills-nix`.

## Layout

- **`sources/golang-*/`**: declarative skill manifests (`skill.yaml`) and public citation catalogs (`sources.yaml`).
- **`skills/golang-*/`**: compiled frontier skill (`SKILL.md`) and smaller-model tiers (`model-tiers/standard.md`, `model-tiers/compact.md`) packaged by `flake.nix`.
- **`meta/golang-*/`**: compiled complete handbooks (`handbook.md`), rationale and profile coverage matrices (`rationale.md`), and citation provenance (`provenance.yaml`).
- **`linters/`**: per-skill and merged `norma` check-fragment catalogs (`linters/golang-*/check-fragments.yaml`, `linters/check-fragments.yaml`), `linters/norma.yaml`, and the `norma`-composed `golangci-lint` v2 configuration (`linters/.golangci.yaml`).
- **`tools/compile-skills.sh`**: standalone build and `--check` parity script driving `agent-skills-citena`, `norma`, `check-jsonschema`, and `golangci-lint config verify`.
- **`flake.nix` and `dev/`**: root consumer flake using `agent-skills-nix.lib.mkAllSkillsFlake` with `discoverCheckFragments ./linters` and `flake-parts` `partitions.dev` for dev shell, formatting, and checks.

## Build and check

Enter the dev shell with `nix develop` and run `menu` to list commands:

- **`check`**: runs `nix flake check` across all skill packages, `agent-skills-nix` checks (`skill-layout`, `skill-description`, `skill-lint`, `skill-shipped-links`, `skill-budget`, `skill-public-leak`, `skill-lock`, `skills-manifest-schema`), `compiled-skills-parity`, `passthru-check-fragments`, and `treefmt`.
- **`compile-skills`**: recompiles all skills, metadata, check-fragment catalogs, and `linters/.golangci.yaml` from `sources/`.
- **`fmt`**: runs `nix fmt` (`nixfmt`, `shfmt`, `yamlfmt`, and `markdown-sentence-per-line`).
- **`update-flake`**: refreshes `flake.lock` and `dev/flake.lock`.
