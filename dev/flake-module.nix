{
  inputs,
  self,
  ...
}:
{
  imports = [
    inputs.devshell.flakeModule
    inputs.treefmt-nix.flakeModule
  ];

  perSystem =
    {
      pkgs,
      system,
      ...
    }:
    let
      allSkills = self.packages.${system}.agent-skills-nhooey-golang-all;
    in
    {
      # Build every skill package and the aggregate under `nix flake check`,
      # alongside mechanical skill checks (layout, descriptions, lint, shipped
      # links, startup token budget, public leak guard, lock deduplication, and
      # `.agents/skills.yaml` schema validation).
      checks = removeAttrs self.packages.${system} [ "default" ] // {
        skill-budget = inputs.agent-skills-nix.lib.mkBudgetCheck {
          inherit pkgs;
          skills = [ allSkills ];
        };
        skill-lock = inputs.agent-skills-nix.lib.mkSkillLockCheck {
          inherit pkgs;
          lockFile = ../flake.lock;
        };
        skill-public-leak = inputs.agent-skills-nix.lib.mkPublicLeakCheck {
          inherit pkgs;
          paths = [
            ../AGENTS.md
            ../README.md
            ../linters
            ../meta
            ../skills
            ../sources
          ];
        };
        skill-shipped-links = inputs.agent-skills-nix.lib.mkShippedLinksCheck {
          inherit pkgs;
          skills = allSkills;
        };
        skills-manifest-schema = inputs.agent-skills-nix.lib.mkSkillsManifestCheck {
          inherit pkgs;
          manifestFile = ../.agents/skills.yaml;
        };
      };

      # `nix fmt` formats `.nix`, `.sh`, `.yaml`/`.yml`, and enforces one
      # sentence per line in `.md`; `checks.${system}.treefmt` fails on any
      # unformatted file.
      treefmt = {
        projectRootFile = "flake.nix";
        programs = {
          nixfmt.enable = true;
          shfmt.enable = true;
          yamlfmt.enable = true;
        };
        settings.formatter.markdown-sentence-per-line = {
          command = pkgs.lib.getExe inputs.document-skills.packages.${system}.markdown-sentence-per-line;
          includes = [ "*.md" ];
        };
      };

      devshells.default = {
        devshell = {
          name = "golang-skills";
          motd = ''
            {bold}{14}Entering golang-skills dev shell{reset}
            Run {bold}menu{reset} to list available commands.
          '';
        };
        commands = [
          # ci
          {
            name = "check";
            category = "ci";
            help = "Run all flake checks";
            command = "nix flake check";
          }

          # dev
          {
            name = "fmt";
            category = "dev";
            help = "Format all files in the repository";
            command = "nix fmt";
          }

          # maintenance
          {
            name = "update-flake";
            category = "maintenance";
            help = "Update root and dev flake inputs";
            command = "nix flake update && nix flake update --flake ./dev";
          }
        ];
      };
    };
}
