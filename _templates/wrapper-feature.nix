{ inputs, moduleWithSystem, self, ... }:
{
  # Replace @package@ with the wrapper output name, @nixpkgs-package@ with
  # the package attribute it wraps, and @wrapper-module@ with the corresponding
  # nix-wrapper-modules module name.
  flake.wrapperPackages.@package@ = "@nixpkgs-package@";

  flake.wrappers.@package@ = moduleWithSystem ({
    pkgs,
    pkgs-unstable,
    lib,
    ...
  }: {
    imports = [
      inputs.wrappers.lib.wrapperModules.@wrapper-module@
    ];

    package = pkgs.@nixpkgs-package@-nixpkgs;

    # Generated language-specific dependency files can use planned wrapper
    # executable paths without adding derivation-to-derivation dependencies.
    #
    # luaPaths = self.wrapperLib.luaExecutables pkgs {
    #   solanoid = "solanoid";
    #   hyprland = "hyprland";
    # };
    #
    # For a wrapper module that accepts config files:
    # configFile."nix-paths.lua".source = luaPaths;
  });

  flake.nixosModules.@package@ = moduleWithSystem ({ self', ... }: {
    nixpkgs.overlays = [
      self.overlays.wrapper-dependencies
    ];

    environment.systemPackages = [
      self'.packages.@package@
    ];
  });
}
