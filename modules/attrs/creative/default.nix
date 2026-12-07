# ══════════════════════════════════════════════════════════════════════
# Feature: creative — art, 3D and texture tools from the old build
# CHANGED: moved from modules/features/apps/creative.nix (voidarc layout, see docs/dendritic-references.md)
# NEW (decision Q3 "creative"). material-maker is in nixpkgs now, so the old
# custom pkgs/materialmaker is no longer needed.
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  # NEW: unfree allow-list (modules/flake/unfree.nix): Aseprite
  unfree.packages = [ "aseprite" ];

  flake.nixosModules.creative = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      gimp                      # old: gimp3 (now just `gimp`)
      krita
      inkscape-with-extensions
      aseprite
      # Prebuilt Blender (from the cache). For GPU rendering on the Radeon 8060S
      # (Cycles HIP) use pkgs.pkgsRocm.blender instead: it builds from source (hours).
      blender
      blockbench
      material-maker
    ];
  };
}
