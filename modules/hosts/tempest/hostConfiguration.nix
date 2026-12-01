{...}:{
  flake.nixosModules.hostConfiguration = {pkgs, ...}: {

    environment.systemPackages = with pkgs; [
      git
    ];

    imports = [
      /etc/nixos/hardware-configuration.nix
    ];

    networking.hostName = "solanum";

  };
}
