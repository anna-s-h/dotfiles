{...}:{
  flake.nixosModules.system = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      git
    ];

    import = [
      /etc/nixos/hardware-configuration.nix
    ];

    networking.hostName = "solanum";
  };
}
