{ self, inputs, ... }: {
  flake.nixosConfigurations.@HOST@ = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      @HOST@Configuration
      core
    ];
  };
}
