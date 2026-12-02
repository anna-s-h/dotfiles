{self, ...}:{
  flake.nixosModules.system = {...}: let

  modules = with self.nixosModules; [
    networking
    bootloader
    sheogorath
  ];

  in {
    imports = modules;
  };
}
