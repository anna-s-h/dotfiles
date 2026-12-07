# ══════════════════════════════════════════════════════════════════════
# Feature: theme — fonts, cursors, GTK dark mode (NEW, backlog "theming")
# CHANGED: moved from modules/features/theme/default.nix (voidarc layout, see docs/dendritic-references.md)
# CHANGED (decisions Q8, Q9): MesloLGS Nerd Font as the monospace font plus the
# old build's extra fonts; console colours from the custom-mirage palette.
# ══════════════════════════════════════════════════════════════════════
{ config, ... }:
let
  a = config.colors.ansi;
in {
  flake.nixosModules.theme = { pkgs, ... }: {

    # ── Fonts ────────────────────────────────────────────────────────
    fonts = {
      packages = with pkgs; [
        # ── Monospace (shell prompt, terminal, launcher, lock screen) ──
        nerd-fonts.meslo-lg        # CHANGED: MesloLGS Nerd Font, as on the old build
        nerd-fonts.symbols-only    # icon fallback for any font
        # ── Text and other scripts ──
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
        # NEW: the old build's extras
        font-awesome
        source-han-sans
        source-han-serif
        open-sans
      ];
      fontconfig.defaultFonts = {
        monospace = [ "MesloLGS Nerd Font" ]; # CHANGED
        sansSerif = [ "Noto Sans" ];
        serif = [ "Noto Serif" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };

    # ── Cursors ── (Hyprland's own format + XCursor for X11/GTK/Qt apps)
    # Fixes the missing cursor: hyprland.lua already asked for rose-pine-hyprcursor,
    # but the package was never installed.
    environment.systemPackages = with pkgs; [
      rose-pine-hyprcursor
      rose-pine-cursor
    ];
    environment.sessionVariables = {
      HYPRCURSOR_THEME = "rose-pine-hyprcursor";
      HYPRCURSOR_SIZE = "24";
      XCURSOR_THEME = "BreezeX-RosePine-Linux";
      XCURSOR_SIZE = "24";
    };

    # ── GTK: dark, same font and cursor ──────────────────────────────
    environment.etc = {
      "xdg/gtk-3.0/settings.ini".text = ''
        [Settings]
        gtk-application-prefer-dark-theme=1
        gtk-font-name=Noto Sans 11
        gtk-cursor-theme-name=BreezeX-RosePine-Linux
        gtk-cursor-theme-size=24
      '';
      "xdg/gtk-4.0/settings.ini".text = ''
        [Settings]
        gtk-application-prefer-dark-theme=1
        gtk-font-name=Noto Sans 11
        gtk-cursor-theme-name=BreezeX-RosePine-Linux
        gtk-cursor-theme-size=24
      '';
    };
    programs.dconf.enable = true;

    # ── Console (TTY) colours from the palette ── CHANGED: custom-mirage
    console.colors = [
      a.black a.red a.green a.yellow a.blue a.magenta a.cyan a.white
      a.black-bold a.red-bold a.green-bold a.yellow-bold a.blue-bold a.magenta-bold a.cyan-bold a.white-bold
    ];
  };
}
