{ self, ... }:{
  flake.nixosModules.core = { ... }: let

  modules = with self.nixosModules; [
    bootloader
    sheogorath
  ];

  in {
    imports = modules;
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  };
}
