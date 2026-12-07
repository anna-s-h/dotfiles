# ══════════════════════════════════════════════════════════════════════
# Feature: fuzzel — app launcher (NEW, backlog "rofi: remove rofi")
# Replaces rofi on SUPER+Space. Wayland-native; config in /etc/xdg/fuzzel/fuzzel.ini.
# CHANGED (decisions Q8, Q9): MesloLGS Nerd Font, custom-mirage colours.
# ══════════════════════════════════════════════════════════════════════
{ config, ... }:
let
  c = config.colors;
in {
  flake.nixosModules.fuzzel = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.fuzzel ];

    # ── Config (colours are RRGGBBAA) ──
    environment.etc."xdg/fuzzel/fuzzel.ini".text = ''
      [main]
      font=MesloLGS Nerd Font:size=12
      terminal=foot -e
      icons-enabled=yes
      width=40
      lines=12

      [colors]
      background=${c.common.background-panel}f2
      text=${c.common.foreground}ff
      match=${c.accent}ff
      selection=${c.common.background-selection}ff
      selection-text=${c.common.foreground}ff
      selection-match=${c.ansi.yellow}ff
      border=${c.accent}ff

      [border]
      width=2
      radius=4
    '';
  };
}
