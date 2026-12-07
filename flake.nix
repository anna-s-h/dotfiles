# ══════════════════════════════════════════════════════════════════════
# Flake entry point (dendritic): every .nix file under ./modules is a
# flake-parts module, loaded by import-tree. Paths containing "/_" are skipped.
# ══════════════════════════════════════════════════════════════════════
{
  description = "Main Nixos Configuration Flake";

  inputs = {

    # ── Package sets ─────────────────────────────────────────────────
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    # ── Flake structure ──────────────────────────────────────────────
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";
    wrappers.url = "github:BirdeeHub/nix-wrapper-modules";

    # ── System: disks, persistence, hardware ─────────────────────────
    preservation.url = "github:nix-community/preservation";
    disko.url = "github:nix-community/disko";
    # Strix Halo (MS-S1 MAX) overlay + modules. Its own nixpkgs is kept on purpose:
    # following ours would lose its binary cache hits.
    nix-strix-halo.url = "github:hellas-ai/nix-strix-halo";

    # ── Applications ─────────────────────────────────────────────────
    # TODO: make this more dendritic
    nixvim.url = "github:nix-community/nixvim";

    # NEW: Zen browser (not in nixpkgs). Repackaged upstream binaries, so it can
    # follow our nixpkgs without losing anything. Run `nix flake lock` once to add it.
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # NEW: Sennheiser BTD 700 dongle driver source (features/btd700). Plain source,
    # pinned by flake.lock (replaces the old pkgs/btd700 flake with `rev = "main"`).
    btd700ctl = {
      url = "github:sobalap/btd700ctl";
      flake = false;
    };

    # ── Not used (kept for reference) ────────────────────────────────
    # Hyprland from its own flake: not needed. nixpkgs' Hyprland (0.55.4 on 26.05)
    # already has the Lua config and comes from the binary cache.
    #hyprland.url = "git+https://github.com/hyprwm/Hyprland?submodules=1";
    #hyprland-plugins = {
    #  url = "github:hyprwm/hyprland-plugins";
    #  inputs.hyprland.follows = "hyprland";
    #};

    #rose-pine-hyprcursor = { # TODO: use the one I am developing
    #  url = "github:ndom91/rose-pine-hyprcursor";
    #  inputs.nixpkgs.follows = "nixpkgs";
    #  inputs.hyprlang.follows = "hyprland/hyprlang";
    #};

    #firefox-addons = {
    #  url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
    #  inputs.nixpkgs.follows = "nixpkgs";
    #};

    #jovian = {
    #  url =  "github:Jovian-Experiments/Jovian-NixOS";
    #  inputs.nixpkgs.follows = "nixpkgs";
    #};
  };

  # ── Outputs: everything comes from ./modules ───────────────────────
  outputs = inputs: inputs.flake-parts.lib.mkFlake
    {inherit inputs;}
    (inputs.import-tree ./modules);
}
