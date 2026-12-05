{ moduleWithSystem, self, ... }:{
  flake.nixosModules.desktop = moduleWithSystem({ pkgs, ... }: let

  modules = with self.nixosModules; [
    core
    hyprland
    networking
    audio
  ];

  in {
    imports = modules;

    environment.systemPackages = with pkgs; [
      
    ];

    services.displayManager.sddm = {
      enable = true;
      wayland.enable = false; 
    };

    hardware.graphics.enable = true;
    hardware.bluetooth.enable = true;
    services.printing.enable = true;

  });
}
