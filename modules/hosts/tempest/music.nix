# ══════════════════════════════════════════════════════════════════════
# tempest: music library
# NEW: split out of system.nix (host split by concern); merges into tempestConfiguration
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  flake.nixosModules.tempestConfiguration = { ... }: {
    # ── Music ── NEW (decision Q10: the library is on the NAS)
    music.directory = "/mnt/NAS/media/music";
  };
}
