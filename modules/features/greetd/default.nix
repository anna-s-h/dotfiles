# ══════════════════════════════════════════════════════════════════════
# Feature: greetd — login screen (NEW, backlog "fix or replace sddm")
# Replaces SDDM (missing cursor, invisible popup), chosen 2026-12-06.
# tuigreet is a text login on tty1 that starts Hyprland directly: nothing to theme or break.
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  flake.nixosModules.greetd = { config, lib, pkgs, ... }: {
    # ── State kept across reboots (tmpfs root) ── NEW: per-feature persistence
    persist.directories = [
      { directory = "/var/cache/tuigreet"; user = "greeter"; group = "greeter"; } # last user / session
    ];

    services.greetd = {
      enable = true;
      useTextGreeter = true; # keeps boot messages from drawing over the greeter
      settings.default_session = {
        user = "greeter";
        # --remember: last user · --asterisks: show typed password length · --time: clock
        command = lib.concatStringsSep " " [
          (lib.getExe pkgs.tuigreet)
          "--time --remember --remember-user-session --asterisks"
          "--greeting 'Welcome to ${config.networking.hostName}'"
          "--cmd ${lib.getExe config.programs.hyprland.package}"
        ];
      };
    };
  };
}
