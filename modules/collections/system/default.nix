{ self, ... }:{
  flake.nixosModules.system = { ... }: let

  modules = with self.nixosModules; [
    bootloader
    sheogorath
  ];

  in {
    imports = modules;
  };
}
