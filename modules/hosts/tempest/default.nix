# Tempest is the most powerful desktop I have owned. It is the my main workstation and the flagship of this fleet.

{ self, inputs, ... }: {
  flake.nixosConfigurations.tempest = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      tempestHostConfig
      tempestDisks
      msS1Max
      hugePage
      desktop
      solanum
      nas
      git-github

      foot
      corne
      zsh
      yazi
      zen
      gaming
    ];
  };
}
