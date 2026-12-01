{...}:{
  flake.nixosModules.tempestHostConfig = {pkgs, ...}: {

    environment.systemPackages = with pkgs; [
      git
    ];

    imports = [
      ./_hardware-configuration.nix
    ];

    networking.hostName = "tempest";

  };
}
