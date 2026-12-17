{ inputs, moduleWithSystem, ... }: {
  perSystem = { system, ... }:
    let
      nvim = inputs.nixvim.lib.evalNixvim {
        inherit system;
        modules = [
          ./_config
        ];
      };
    in {
      packages.nvim = nvim.config.build.package;
      checks.nvim = nvim.config.build.test;
    };

  flake.nixosModules.nvim = moduleWithSystem ({ self', ... }: {
    persist.users.directories = [
      ".local/state/nvim"
    ];

    environment.systemPackages = [
      self'.packages.nvim
    ];

    environment.variables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  });
}
