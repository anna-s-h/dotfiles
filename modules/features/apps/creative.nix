# ══════════════════════════════════════════════════════════════════════
# Feature: creative — art, 3D and texture tools from the old build
# NEW (decision Q3 "creative"). material-maker is in nixpkgs now, so the old
# custom pkgs/materialmaker is no longer needed.
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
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
