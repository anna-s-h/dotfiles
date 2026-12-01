{...}:{
  flake.nixosModules.elysiumHostConfig = {pkgs, ...}: {

    environment.systemPackages = with pkgs; [
      git
    ];

    imports = [
      ./_hardware-configuration.nix
    ];

    networking.hostName = "elysium";

  };
}
