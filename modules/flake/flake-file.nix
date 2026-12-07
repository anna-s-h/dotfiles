# ══════════════════════════════════════════════════════════════════════
# Flake: flake-file — flake.nix is GENERATED from the modules (NEW, 2026-12-06)
# Pattern from the reference builds (nali, megadots, vix): every feature declares the
# inputs it needs next to its own code, e.g. in features/zen:
#   flake-file.inputs.zen-browser = { url = "..."; inputs.nixpkgs.follows = "nixpkgs"; };
# After adding / changing an input:   nix run .#write-flake   (rewrites flake.nix)
# `nix flake check` fails while flake.nix is out of date (check-flake-file).
# Only the inputs every part of the flake needs are declared here.
# ══════════════════════════════════════════════════════════════════════
{ inputs, ... }: {
  # dendritic preset: flake-parts + import-tree inputs, outputs = import-tree ./modules
  imports = [ inputs.flake-file.flakeModules.dendritic ];

  flake-file = {
    description = "Main NixOS configuration flake (dendritic)";

    inputs = {
      # ── Package sets ──
      nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
      nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

      # flake-parts, import-tree and flake-file come from the preset.
      # Everything else is declared by the module that uses it:
      #   wrappers        parts.nix                      nixvim     features/nvim
      #   preservation    system/preservation            zen-browser features/zen
      #   nix-strix-halo  system/drivers/ms-s1-max.nix   btd700ctl  features/btd700
      #   disko           hosts/tempest/disks.nix        treefmt-nix flake/checks.nix
    };
  };

  # ── Not used (kept for reference, moved from the old hand-written flake.nix) ──
  # Hyprland from its own flake: not needed, nixpkgs' Hyprland (0.55.4 on 26.05) has the Lua config.
  #   hyprland.url = "git+https://github.com/hyprwm/Hyprland?submodules=1";
  #   hyprland-plugins = { url = "github:hyprwm/hyprland-plugins"; inputs.hyprland.follows = "hyprland"; };
  #   rose-pine-hyprcursor = { url = "github:ndom91/rose-pine-hyprcursor"; inputs.nixpkgs.follows = "nixpkgs"; };
  #   firefox-addons = { url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons"; inputs.nixpkgs.follows = "nixpkgs"; };
  #   jovian = { url = "github:Jovian-Experiments/Jovian-NixOS"; inputs.nixpkgs.follows = "nixpkgs"; }; # decision Q1: skipped
}
