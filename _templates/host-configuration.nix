{ ... }: {
  flake.nixosModules.@HOST@Configuration = { pkgs, ... }: {
    imports = [
      ./_hardware-configuration.nix
    ];

    environment.systemPackages = with pkgs; [
      git
    ];

    networking.hostName = "@HOST@";
  };
}
