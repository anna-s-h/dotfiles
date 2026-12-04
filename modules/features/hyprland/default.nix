{ inputs, moduleWithSystem, self, ... }: {
  flake.wrappers.hyprland = moduleWithSystem ({ pkgs, pkgs-unstable, ... }: {
    imports = [ inputs.wrappers.lib.wrapperModules.hyprland ];

    configFile = ./hyprland.lua;
  });

  flake.nixosModules.hyprland = moduleWithSystem ({ self', ... }: {
    programs.hyprland = {
      enable = true;
      package = self'.packages.hyprland;
    };
  });

}
