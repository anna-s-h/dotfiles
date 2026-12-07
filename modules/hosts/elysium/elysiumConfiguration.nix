# CHANGED: was system.nix / elysiumHostConfig (voidarc naming: <host>Configuration)
{...}:{
  flake.nixosModules.elysiumConfiguration = {pkgs, ...}: {

    environment.systemPackages = with pkgs; [
      git
    ];

    imports = [
      ./_hardware-configuration.nix
    ];

    networking.hostName = "elysium";

  };
}
