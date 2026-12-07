# ══════════════════════════════════════════════════════════════════════
# Feature: peripherals — keyboard firmware tools, controller mapping, packet capture
# CHANGED: moved from modules/features/apps/peripherals.nix (voidarc layout, see docs/dendritic-references.md)
# NEW (decision Q3 "peripherals"; old solanum: udev packages qmk/via/vial/antimicrox,
# programs.wireshark). Steam's controller rules come with programs.steam.
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  # NEW: unfree allow-list (modules/flake/unfree.nix): VIA (unfreeRedistributable)
  unfree.packages = [ "via" ];

  flake.nixosModules.peripherals = { pkgs, ... }: {

    # ── QMK / VIA / Vial: flash and configure your keyboards (Corne v4) without root ──
    hardware.keyboard.qmk.enable = true; # qmk-udev-rules
    # CHANGED from the old build: not `services.udev.packages = [ via vial ]`. Their rules
    # make EVERY hidraw device world-writable (MODE 0666), so any local user or service
    # could read keyboards. This grants hidraw to the logged-in user only (uaccess),
    # which is all VIA / Vial need. 70- sorts before 73-seat-late (applies uaccess).
    services.udev.packages = [
      pkgs.antimicrox
      (pkgs.writeTextDir "lib/udev/rules.d/70-hidraw-uaccess.rules" ''
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", TAG+="uaccess"
      '')
    ];
    environment.systemPackages = with pkgs; [ qmk qmk_hid via vial antimicrox ];

    # ── Wireshark (GUI); capture as a member of the `wireshark` group ──
    programs.wireshark = {
      enable = true;
      package = pkgs.wireshark;
    };
  };
}
