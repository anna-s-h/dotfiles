# ══════════════════════════════════════════════════════════════════════
# Feature: desktop — the shared desktop base (tempest, elysium)
# CHANGED: moved from modules/features/desktop/default.nix (voidarc layout, see docs/dendritic-references.md)
# Everything a graphical host needs to log in and work: Hyprland session, login,
# look, terminal, launcher, files, browser, notifications, sound, printing.
# Per-host extras (apps, gaming, passwords, music, NAS...) are imported by each host.
# CHANGED (2026-12-06):
#   • SDDM removed → greetd + tuigreet (backlog "fix or replace sddm": missing cursor,
#     invisible popup)
#   • imports the new desktop features (theme, foot, fuzzel, yazi, zen, quickshell, userDirs)
#   • lowercase XDG folders moved to system/userdirs (they now actually get applied)
#   • graphics / bluetooth kept here for hosts without their own hardware feature
# ══════════════════════════════════════════════════════════════════════
{ self, ... }: {
  flake.nixosModules.desktop = { ... }: {

    # ── Features ─────────────────────────────────────────────────────
    imports = with self.nixosModules; [
      # ── Base system ──
      core
      networking
      audio
      # ── Session and login ──
      hyprland     # compositor + portals + hyprlock / hypridle
      greetd       # NEW: replaces sddm
      # ── Look ──
      theme        # NEW: fonts, cursors, GTK, console colours (palette from system/systemTheme/colors.nix)
      quickshell   # NEW: notifications + clock popup (ported from the old build)
      # ── Core apps ──
      foot         # NEW: terminal
      fuzzel       # NEW: launcher (replaces rofi)
      yazi         # NEW: file manager
      zen          # NEW: browser (replaces firefox)
      nvim
      userDirs     # NEW: lowercase ~/documents, ~/downloads, ...
    ];

    # ── Graphics and devices ─────────────────────────────────────────
    hardware.graphics.enable = true;
    hardware.graphics.enable32Bit = true;
    hardware.bluetooth.enable = true;
    services.printing.enable = true;

    programs.xwayland.enable = true;
  };
}
