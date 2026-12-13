{...}:{
  flake.nixosModules.tempestHostConfig = { ... }: {

    imports = [
      ./_hardware-configuration.nix
      # generate with:
      # nixos-generate-config --no-filesystems --flake --dir .
    ];

    time.timeZone = "America/New_York";
    networking.hostName = "tempest";
    system.stateVersion = "26.05";

  };
}
