{...}:{
  flake.nixosModules.system = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      git
    ];

    import = [
      /etc/nix/hardware-configuration.nix
    ];
  };
}
