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
      
    ];

    services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;
      #wayland.compositor = "kwin";
    };

    hardware.graphics.enable = true;
    hardware.bluetooth.enable = true;
    services.printing.enable = true;

  });
}
