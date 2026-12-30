{
  description = "golang-skills: Agent skills for writing idiomatic, concurrent, tested, and profiled Go, packaged as a Nix flake";

  inputs = {
    # Track nixos-unstable for current skill tooling and Go/Nix packages.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    systems.url = "github:nix-systems/default";

    # `agent-skills-nix` is the builder library, not a skill — it packages
    # skill directories into derivations and aggregates them via
    # `mkAllSkillsFlake`.
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        systems.follows = "systems";
      };
    };
  };

  outputs =
    {
      nixpkgs,
      flake-parts,
      agent-skills-nix,
      ...
    }@inputs:
    let
      # Rich Nix package descriptions kept out of startup SKILL.md frontmatter
      # so autocomplete triggers stay compact while `nix search` / metadata
      # stay descriptive.
      skillDescriptions = {
        golang-concurrency = "Go concurrency discipline: goroutine ownership, context propagation and cancellation causes, bounded errgroup fan-out, WaitGroup.Go, channel vs. mutex selection, and leak/race prevention.";
        golang-http-services = "Production Go HTTP services, clients, structured slog logging, graceful shutdown, request body bounds, parameterized SQL, and os.Root filesystem jailing.";
        golang-hygiene = "Idiomatic Go design: pure core and thin I/O shell, explicit error wrapping with errors.Is/As/AsType, consumer-side small interfaces, zero-value readiness, boundary copies, and modern stdlib helpers.";
        golang-performance = "Measurement-driven Go performance engineering: benchstat statistical validation, pprof CPU/allocation/contention profiling, escape analysis, preallocation, and GC pressure control.";
        golang-testing = "Modern Go testing: table-driven subtests, t.Context/t.Cleanup/t.TempDir/t.ArtifactDir, deterministic testing/synctest bubbles, native fuzzing invariants, b.Loop benchmarks, and testability boundaries.";
        golang-tooling = "Go project and build tooling: go.mod tool directives, go.work workspaces, golangci-lint v2 configuration, go vet and modernize, govulncheck, reproducible builds, and Nix buildGoModule packaging.";
      };

      # Every skill under ./skills packaged into per-skill derivations plus the
      # owner+topic aggregate `agent-skills-nhooey-golang-all` (also `default`),
      # attaching per-skill `passthru.checkFragments` and aggregate
      # `passthru.checkFragmentsBySkill` discovered from `./linters`.
      base = agent-skills-nix.lib.mkAllSkillsFlake {
        inherit nixpkgs;
        source = import ./source.nix;
        skillsDir = ./skills;
        packagePrefix = "agent-skill-";
        descriptions = skillDescriptions;
        checkFragments = agent-skills-nix.lib.discoverCheckFragments ./linters;
        extraDirs = [ "harness" ];
        name = "agent-skills-nhooey-golang-all";
      };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = agent-skills-nix.lib.defaultSystems;
      imports = [
        inputs.flake-parts.flakeModules.partitions
      ];

      partitionedAttrs = {
        checks = "dev";
        devShells = "dev";
        formatter = "dev";
      };

      partitions.dev = {
        extraInputsFlake = ./dev;
        module = {
          imports = [
            ./dev/flake-module.nix
            inputs.agent-skills-nix.flakeModules.skillChecks
          ];
        };
      };

      perSystem =
        { system, ... }:
        {
          packages = base.packages.${system};
        };
    };
}
