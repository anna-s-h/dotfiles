# ══════════════════════════════════════════════════════════════════════
# Feature: emulation — emulators and Android apps from the old build
# NEW (decision Q3 "emulators")
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  flake.nixosModules.emulation = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      dolphin-emu                                    # GameCube / Wii
      cemu                                           # Wii U
      (retroarch.withCores (cores: [ cores.tic80 ])) # old: retroarch + libretro.tic80
    ];

    # ── Waydroid (Android in a container; `waydroid init` once) ──
    virtualisation.waydroid.enable = true;
  };
}
