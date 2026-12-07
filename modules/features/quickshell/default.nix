# ══════════════════════════════════════════════════════════════════════
# Feature: quickshell — notifications + clock popup (NEW, decision Q5)
# Your QML from the old build (modules/homeManager/quickshell), recoloured:
# every hard-coded colour now comes from Palette.qml, generated below from the
# colors module. Installed as /etc/xdg/quickshell/default, which quickshell finds
# on its own, so a plain `qs` (started by Hyprland) and
# `qs ipc call clock toggle` (SUPER+T) work without paths.
# Provides: notification daemon (cards top-right), clock popup (IPC target "clock").
# ══════════════════════════════════════════════════════════════════════
{ config, ... }:
let
  c = config.colors;
in {
  flake.nixosModules.quickshell = { pkgs, ... }:
    let
      # ── Palette singleton for the QML ──
      palette = pkgs.writeText "Palette.qml" ''
        pragma Singleton
        // Generated from the flake's colors module (system/systemTheme/colors.nix). Do not edit.
        import Quickshell
        import QtQuick

        Singleton {
          readonly property color background: "#${c.common.background}"
          readonly property color backgroundTranslucent: "#dd${c.common.background}"
          readonly property color borderTranslucent: "#aa${c.common.midtone}"
          readonly property color panel: "#${c.common.background-panel}"
          readonly property color selection: "#${c.common.background-selection}"
          readonly property color midtone: "#${c.common.midtone}"
          readonly property color foreground: "#${c.common.foreground}"
          readonly property color foregroundAccent: "#${c.common.foreground-accent}"
          readonly property color accent: "#${c.accent}"
          readonly property color red: "#${c.ansi.red}"
        }
      '';

      # ── The config folder: your QML + the palette ──
      shellConfig = pkgs.runCommand "quickshell-config" { } ''
        mkdir -p $out
        cp ${./qml}/*.qml $out/
        cp ${palette} $out/Palette.qml
      '';
    in {
      environment.systemPackages = [ pkgs.quickshell ];
      environment.etc."xdg/quickshell/default".source = shellConfig;
    };
}
