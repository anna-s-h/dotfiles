{...}:{
  flake.nixosModules.tempestHostConfig = {pkgs, ...}: {

    environment.systemPackages = with pkgs; [
      git
    ];

    imports = [
      ./_hardware-configuration.nix
      # generate with:
      # nixos-generate-config --no-filesystems --flake --dir .
    ];

    time.timeZone = "America/New_York";

    networking.hostName = "tempest";
    system.stateVersion = "26.05";
    fileSystems."/nix".neededForBoot = true;
  };
}
