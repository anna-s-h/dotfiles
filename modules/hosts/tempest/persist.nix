# ══════════════════════════════════════════════════════════════════════
# tempest: persistence (/ and /home are a tmpfs)
# NEW: replaces hosts/tempest/preservation.nix (solanumPreservation). Each feature now
# lists its own state (persist.* in that feature); only what belongs to no feature is here.
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  flake.nixosModules.tempestConfiguration = { ... }: {
    # whose home the features' persist.home.* entries go to
    persist.user = "solanum";

    persist.home.directories = [
      "dotfiles" # this repo (also holds private/passwords, the pass store)
      "games"
    ];
  };
}
