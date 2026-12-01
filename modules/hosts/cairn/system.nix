{...}:{
  flake.nixosModules.cairnHostConfig = {pkgs, ...}: {

    environment.systemPackages = with pkgs; [
      git
    ];

    imports = [
      ./_hardware-configuration.nix
    ];

    networking.hostName = "cairn";

  };
}
