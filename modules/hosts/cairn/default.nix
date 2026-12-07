# Cairn is a liveUSB with persistent storage - It is primarily an installation, management, and recovery tool,
# but it also works as a convenient and portable minimal host.

{ self, inputs, ... }: {
  flake.nixosConfigurations.cairn = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      cairnConfiguration
      core
      zsh
    ];
  };
}
