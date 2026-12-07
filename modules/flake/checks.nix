# ══════════════════════════════════════════════════════════════════════
# Flake: checks + formatter (NEW, 2026-12-06; pattern from megadots / Bad3r)
#   nix fmt           format every .nix file (nixfmt), fix lints (statix), drop dead code (deadnix)
#   nix flake check   fails if a file isn't formatted, or if any host doesn't BUILD.
# The host check builds config.system.build.toplevel, so a broken package (like the
# SGLang kernel earlier) fails here instead of in the middle of `nh os switch`.
# ══════════════════════════════════════════════════════════════════════
{ inputs, lib, self, ... }: {
  # input declared here (flake-file)
  flake-file.inputs.treefmt-nix = {
    url = "github:numtide/treefmt-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  imports = [ inputs.treefmt-nix.flakeModule ];

  perSystem = { system, ... }: {
    # ── Formatter (`nix fmt`) + its check ──
    treefmt = {
      projectRootFile = "flake.nix";
      programs.nixfmt.enable = true;
      programs.statix.enable = true;
      programs.deadnix = {
        enable = true;
        no-lambda-pattern-names = true; # keep `{ pkgs, ... }:` args even when unused
      };
    };

    # ── Every host for this system must build: checks.<system>.host-<name> ──
    checks = lib.mapAttrs' (name: host: lib.nameValuePair "host-${name}" host.config.system.build.toplevel)
      (lib.filterAttrs (_: host: host.pkgs.stdenv.hostPlatform.system == system) self.nixosConfigurations);
  };
}
