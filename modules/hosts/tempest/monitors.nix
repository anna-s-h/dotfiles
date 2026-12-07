# ══════════════════════════════════════════════════════════════════════
# tempest: monitors
# NEW: split out of system.nix (host split by concern); merges into tempestConfiguration
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  flake.nixosModules.tempestConfiguration = { ... }: {
    # ── Monitors ── NEW (backlog "monitors per system with fallback")
    # Hyprland loads this file if it exists; other monitors use the fallback rule.
    environment.etc."hypr/monitors.lua".source = ./monitors.lua;
  };
}
