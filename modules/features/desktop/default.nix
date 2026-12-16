{ moduleWithSystem, self, ... }:{
  flake.nixosModules.desktop = moduleWithSystem({ pkgs, ... }: let

  modules = with self.nixosModules; [
    core
    hyprland
    networking
    audio
    nvim
    greetd
    desktopApps
    mouseMods
  ];

  in {
    imports = modules;

    hardware.graphics.enable = true;
    hardware.graphics.enable32Bit = true;
    hardware.bluetooth.enable = true;
    services.printing.enable = true;

    programs.xwayland.enable = true;

    environment.etc."xdg/user-dirs.defaults".text = ''
      DESKTOP=desktop
      DOWNLOAD=downloads
      TEMPLATES=templates
      PUBLICSHARE=public
      DOCUMENTS=documents
      MUSIC=music
      PICTURES=pictures
      VIDEOS=videos
    '';

    systemd.user.services.xdg-user-dirs = {
      description = "Initialize XDG user directories";

      wantedBy = [ "default.target" ];

      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.xdg-user-dirs}/bin/xdg-user-dirs-update";
      };

      environment = {
        LC_ALL = "C.UTF-8";
      };
    };

    persist.users.directories = [
      "documents"
      "pictures"
      "downloads"
      "keys"
      "videos"
      # TODO: move the below into seperate features
      ".local/state/wireplumber"
      ".local/state/nvim"
    ];

  });
}
