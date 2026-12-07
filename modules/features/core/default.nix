# ══════════════════════════════════════════════════════════════════════
# Feature: core — what every host gets
# CHANGED: disko and preservation are no longer forced on every host. They are
# opt-in now (tempestDisks imports disko; tmpfs-root hosts import `preservation`),
# so hosts with a normal root (elysium) aren't affected.
# ══════════════════════════════════════════════════════════════════════
{ self, ... }: {
  flake.nixosModules.core = { ... }: {

    # ── Sub-features ─────────────────────────────────────────────────
    # CHANGED: `locale` was defined but never imported anywhere; it is now.
    imports = with self.nixosModules; [
      bootloader
      locale
      sheogorath
      git          # NEW: defaultBranch main + your SSH key (from the old build)
    ];

    # ── Nix ──────────────────────────────────────────────────────────
    nix.settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;   # NEW: hard-link identical store files
      trusted-users = [ "@wheel" ]; # NEW: lets wheel users use extra substituters
    };
    nixpkgs.config.allowUnfree = true;

    # ── nh: rebuild / update helper ── NEW (backlog "nh") ────────────
    #   nh os switch            rebuild this host
    #   nh os switch --update   update flake inputs, then rebuild
    #   nh search <name>        search nixpkgs
    # Hosts set programs.nh.flake to where this repo lives.
    # nh's cleaner replaces nix.gc (enabling both is an assertion error).
    programs.nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--keep-since 14d --keep 5";
      };
    };
  };
}
