{ ... }: {
  # NEW: unfree allow-list (modules/flake/unfree.nix): Aseprite
  unfree.packages = [ "aseprite" ];

  flake.nixosModules.creativeApps = { pkgs, ... }: {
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
