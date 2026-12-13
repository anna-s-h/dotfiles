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

    environment.systemPackages = with pkgs; [
      pkgs.xdg-user-dirs
    ];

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

  });
}
