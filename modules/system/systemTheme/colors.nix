# ══════════════════════════════════════════════════════════════════════
# Feature: colors — one palette for the whole flake (backlog "colors module")
# CHANGED: moved from modules/features/colors/default.nix (voidarc layout, see docs/dendritic-references.md)
# A flake-level option, so any feature reads it as `config.colors.<group>.<name>`
# (the outer flake-parts `config`, not the NixOS one). Values are hex without "#".
# CHANGED (import from the old build, decision Q9): Rosé Pine Moon → your
# "custom-mirage" palette (based on ayu-vim mirage, Apache-2.0), same groups and
# names as the old modules/homeManager/systemcolor/custom-mirage.nix.
# ══════════════════════════════════════════════════════════════════════
{ lib, ... }:
let
  common = {
    background-gutter = "101521";
    background = "171B24";
    background-panel = "1F2430";
    background-selectedline = "242936";
    background-selection = "33415E";
    midtone = "707A8C";
    foreground-idle = "607080";
    foreground-accent = "8A9199";
    foreground = "CCCCC6";
  };

  ansi = {
    black = common.background;
    red = "F07178";
    green = "BBE67E";
    yellow = "FFCC66";
    blue = "5CCFE6";
    magenta = "D4BFFF";
    cyan = "95E6CB";
    white = common.foreground;
    black-bold = common.midtone;
    red-bold = "FF3333";
    green-bold = "A2F032";
    yellow-bold = "FFA759";
    blue-bold = "80D4FF";
    magenta-bold = "BB9AFF";
    cyan-bold = "78FCD0";
    white-bold = "EEECE3";
  };
in {
  options.colors = lib.mkOption {
    type = lib.types.attrs;
    description = "Flake-wide colour palette (hex, no leading #), grouped like custom-mirage.";
    default = {
      # ── Accent: the one highlight colour (window borders, focus, links) ──
      accent = ansi.blue; # originally yellow

      # ── Backgrounds and text ──
      inherit common;

      # ── Terminal colours (regular + bold/bright) ──
      inherit ansi;

      # ── Code highlighting ──
      syntax = {
        critical-background = "332430";
        error = ansi.red-bold;
        number = ansi.yellow;
        markup = "F28779";
        constant = ansi.magenta;
        tag = ansi.blue;
        regex = ansi.cyan-bold;
        comment = "5C6773";
        operator = "F29E74";
        regionmarker-background = "2A4254";
        variable = "73D0FF";
        keyword = ansi.yellow-bold;
        string = ansi.green;
        function = "FFD57F";
        spellcheck = "F27983";
        character = ansi.cyan;
        special = "FFE6B3";
      };

      # ── Status colours ──
      other = {
        bookmark = ansi.blue-bold;
        line-added = "A6CC70";
        line-modified = "77A8D9";
        line-removed = "F27983";
        warning = ansi.yellow-bold;
      };
    };
  };
}
