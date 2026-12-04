{ moduleWithSystem, self, ... }:{
  flake.nixosModules.desktop = moduleWithSystem({ pkgs, ... }: let

  modules = with self.nixosModules; [
    system
    hyprland
    networking
  ];

  in {
    imports = modules;
    environment.systemPackages = with pkgs; [
    ];
  });
}
