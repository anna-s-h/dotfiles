# Cairn is a portable liveUSB, installation, management, and recovery host.
{ self, inputs, ... }: {
  flake.nixosConfigurations.cairn = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      cairnHostConfig
      cairnImpermanence
      system
    ];
  };
}
