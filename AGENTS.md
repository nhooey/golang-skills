# golang-skills

Agent skills for writing Go, packaged as a Nix flake with `agent-skills-nix`.

Individual skill directories live under `skills/` using `golang-` slugs (not `go-`), matching the repository name and avoiding ambiguity.
Project skills are declared in `.agents/skills.yaml` and reconciled into `.agents/skills/` via `agent-skills-nix`.
