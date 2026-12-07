# Tempest is the most powerful desktop I have owned. It is the my main workstation and the flagship of this fleet.

{ self, inputs, ... }: {
  flake.nixosConfigurations.tempest = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      nix-strix-halo.nixosModules.default
      tempestHostConfig
      tempestDisks
      hugePage
      desktop
      solanum
      zsh
    ];
  };
}
