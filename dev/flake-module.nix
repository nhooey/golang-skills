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
      citenaPkg = inputs.agent-skills-citena.packages.${system}.default;
      citenaCli = inputs.agent-skills-citena.inputs.citena.packages.${system}.default;
      citenaCaptureAdapters =
        inputs.agent-skills-citena.inputs.citena.packages.${system}.citena-capture-adapters;
      normaPkg = inputs.norma.packages.${system}.default;
      normaSchemas = inputs.norma.packages.${system}.schemas;
      normaHarnessSpecs = inputs.norma.inputs.agent-harness-specs.packages.${system}.registry;
      perSkillPackages = builtins.filter (name: pkgs.lib.hasPrefix "agent-skill-nhooey-golang-" name) (
        builtins.attrNames self.packages.${system}
      );
      aggregateCheckFragments = allSkills.passthru.checkFragmentsBySkill;
      expectedSkillNames = map (pkgs.lib.removePrefix "agent-skill-nhooey-") perSkillPackages;
    in
    {
      # Build every skill package and the aggregate under `nix flake check`,
      # alongside mechanical skill checks (layout, descriptions, lint, shipped
      # links, startup token budget, public leak guard, lock deduplication,
      # `.agents/skills.yaml` schema validation, compiled parity, and
      # `passthru.checkFragments` / `checkFragmentsBySkill` integrity).
      checks = removeAttrs self.packages.${system} [ "default" ] // {
        compiled-skills-parity =
          pkgs.runCommand "compiled-skills-parity"
            {
              nativeBuildInputs = [
                citenaPkg
                normaPkg
                pkgs.check-jsonschema
                pkgs.diffutils
                pkgs.golangci-lint
              ];
              NORMA_HARNESS_SPECS = "${normaHarnessSpecs}";
              NORMA_SCHEMAS = "${normaSchemas}";
            }
            ''
              ${../tools/compile-skills.sh} --repo ${../.} --check
              touch "$out"
            '';
        passthru-check-fragments =
          assert !(allSkills.passthru ? checkFragments);
          assert
            builtins.sort builtins.lessThan (builtins.attrNames aggregateCheckFragments)
            == builtins.sort builtins.lessThan expectedSkillNames;
          pkgs.runCommand "passthru-check-fragments"
            {
              nativeBuildInputs = [ pkgs.check-jsonschema ];
            }
            (
              pkgs.lib.concatStringsSep "\n" (
                [
                  "set -euo pipefail"
                  ''schema="${normaSchemas}/check-fragments.schema.json"''
                ]
                ++ map (
                  skillName:
                  let
                    frag = aggregateCheckFragments.${skillName};
                  in
                  ''
                    test -f "${frag}"
                    check-jsonschema --schemafile "$schema" "${frag}"
                  ''
                ) expectedSkillNames
                ++ map (
                  name:
                  let
                    frag = self.packages.${system}.${name}.passthru.checkFragments;
                  in
                  ''
                    test -f "${frag}"
                    check-jsonschema --schemafile "$schema" "${frag}"
                  ''
                ) perSkillPackages
                ++ [ ''touch "$out"'' ]
              )
            );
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
            ../tools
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
        settings.global.excludes = [ "sources/*/snapshots/*" ];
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
        packages = [
          citenaPkg
          citenaCli
          normaPkg
          pkgs.check-jsonschema
          pkgs.golangci-lint
          pkgs.yamlfmt
        ];
        env = [
          {
            name = "NORMA_HARNESS_SPECS";
            value = "${normaHarnessSpecs}";
          }
          {
            name = "NORMA_SCHEMAS";
            value = "${normaSchemas}";
          }
        ];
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
            name = "compile-skills";
            category = "dev";
            help = "Recompile skills, metadata, and check fragments, and verify golangci-lint config";
            command = ''exec "$PRJ_ROOT/tools/compile-skills.sh" "$@"'';
          }
          {
            name = "fmt";
            category = "dev";
            help = "Format all files in the repository";
            command = "nix fmt";
          }

          # maintenance
          {
            name = "snapshot-fetch";
            category = "maintenance";
            help = "Fetch an out-of-band source snapshot via citena capture adapters";
            command = ''PATH="${citenaCaptureAdapters}/bin:$PATH" exec ${citenaCli}/bin/citena snapshot fetch "$@"'';
          }
          {
            name = "snapshot-refresh";
            category = "maintenance";
            help = "Refresh out-of-band source snapshots via citena capture adapters";
            command = ''PATH="${citenaCaptureAdapters}/bin:$PATH" exec ${citenaCli}/bin/citena snapshot refresh "$@"'';
          }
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
