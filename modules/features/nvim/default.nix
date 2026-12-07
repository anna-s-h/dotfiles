{ inputs, moduleWithSystem, ... }: {
  # NEW: input declared here (flake-file)
  flake-file.inputs.nixvim.url = "github:nix-community/nixvim";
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
    # ── State kept across reboots (tmpfs root) ── NEW: per-feature persistence
    persist.home.directories = [
      ".local/state/nvim" # includes undo history (undodir default)
      ".local/state/undo"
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
