# Elysium is a modified Steam Deck. Its main purpose is booting directly into Steam and running games.

{ self, inputs, ... }: {
  flake.nixosConfigurations.elysium = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      elysiumConfiguration
      gor
      desktop
    ];
  };
}
