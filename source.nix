# The skill source's upstream owner, shared across this repository so
# agent-skills-nix namespaces package keys as `agent-skill-<owner>-<name>`.
# A flake cannot read its own `github:owner/repo` off `self`, so the owner is
# declared once here and imported as the `source` argument.
{ owner = "nhooey"; }
