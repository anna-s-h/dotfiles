{ ... }: {
  flake.nixosModules.@HOST@HostConfig = { pkgs, ... }: {
    imports = [
      ./_hardware-configuration.nix
    ];

    environment.systemPackages = with pkgs; [
      git
    ];

    networking.hostName = "@HOST@";
  };
}
