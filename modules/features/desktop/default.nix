{ moduleWithSystem, self, ... }:{
  flake.nixosModules.desktop = moduleWithSystem({ pkgs, ... }: let

  modules = with self.nixosModules; [
    core
    hyprland
    networking
    audio
    nvim
  ];

  in {
    imports = modules;

    environment.systemPackages = with pkgs; [
      pkgs.xdg-user-dirs
    ];

    services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;
      #wayland.compositor = "kwin";
    };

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
