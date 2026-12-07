# ══════════════════════════════════════════════════════════════════════
# Flake: unfree — per-package allow-list (NEW, 2026-12-06; replaces allowUnfree = true)
# Pattern from Bad3r/nixos and megadots: a feature that installs an unfree package
# says so next to it, e.g. in attrs/desktop-apps/default.nix:
#   unfree.packages = [ "obsidian" ];
# Everything else unfree is refused at evaluation ("has an unfree license"), so a
# new unfree package is always a visible choice. Names are lib.getName (pname).
# Firmware (unfreeRedistributableFirmware) counts as free in nixpkgs: not listed.
# Also replaces core/nix-settings.nix: the package sets for perSystem (wrappers,
# packages) are built here with the same rule.
# ══════════════════════════════════════════════════════════════════════
{ config, inputs, lib, ... }:
let
  allowed = config.unfree.packages;
  predicate = pkg: builtins.elem (lib.getName pkg) allowed;
in {
  # ── Option: any module adds names ──
  options.unfree.packages = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Unfree package names (lib.getName) allowed anywhere in this flake.";
  };

  config = {
    # ── perSystem package sets (flake.wrappers, packages, checks) ──
    perSystem = { system, ... }: {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfreePredicate = predicate;
      };
      _module.args.pkgs-unstable = import inputs.nixpkgs-unstable {
        inherit system;
        config.allowUnfreePredicate = predicate;
      };
    };

    # ── NixOS hosts (core imports this) ──
    flake.nixosModules.unfree = {
      nixpkgs.config.allowUnfreePredicate = predicate;
    };
  };
}
