{ ... }: {
  unfree.packages = [ "obsidian" ];
  unstable.packages = [ "vesktop" ];

  flake.nixosModules.desktopApps = { lib, pkgs, ... }: {

    persist.users.directories = [
      ".config/vesktop"
    ];

    environment.systemPackages = with pkgs; [
      # ── Notes and photos ──
      obsidian
      digikam
      # ── Media ──
      mpv
      vlc
      qbittorrent
      # ── Desktop tools ──
      qalculate-qt          # SUPER+MOD5+R
      kdePackages.filelight # disk usage
      udiskie
      # ── Shell / dev tools ──
      ripgrep
      cachix
      devenv
      # ── Game dev ──
      godot_4
      ldtk
      vesktop
    ];

    programs.obs-studio = {
      enable = true;
      enableVirtualCamera = true;
    };

    # ── Removable drives: udisks2 + udiskie automounts them (old: udiskie, udisks2) ──
    services.udisks2.enable = true;
    systemd.user.services.udiskie = {
      description = "Automount removable drives";
      wantedBy = [ "default.target" ];
      serviceConfig = {
        ExecStart = "${lib.getExe' pkgs.udiskie "udiskie"} --automount --notify --no-tray"; # getExe' : udiskie sets no mainProgram
        Restart = "on-failure";
      };
    };

    # ── Electron / Chromium apps (Obsidian, Vesktop, VSCodium) run natively on Wayland ──
    environment.sessionVariables.NIXOS_OZONE_WL = "1"; # as on the old build
  };
}
