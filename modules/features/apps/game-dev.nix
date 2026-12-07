# ══════════════════════════════════════════════════════════════════════
# Feature: gameDev — game development tools from the old build
# NEW (decision Q3 "game dev")
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  flake.nixosModules.gameDev = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      godot_4   # engine
      ldtk      # 2D level editor
      vscodium  # editor
    ];
  };
}
