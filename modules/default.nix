{ lib, self, inputs, ... }: {

  flake.nixosConfigurations.solanum = inputs.nixpkgs.lib.nixosSystem {
    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    modules = with self.nixosModules; [
      system
    ];
  };

}
