{...}:{
  flake.nixosModules.system = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      git
    ];

    import = [
      ./_hardware-configuration.nix
    ];
  };
}
