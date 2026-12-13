{ inputs, self, ... }:{
  flake.nixosModules.core = { ... }: let

  modules = (with self.nixosModules; [
    bootloader
    sheogorath
    preservation
    git 
    packageConfig
  ]) ++ [
    inputs.disko.nixosModules.disko
    inputs.preservation.nixosModules.preservation
  ];

  in {
    imports = modules;
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ]; 
    nixpkgs.config.allowUnfree = true;
  };
}
