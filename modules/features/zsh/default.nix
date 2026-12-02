{ inputs, moduleWithSystem, self, ... }:
{
  flake.wrapperPackages.zsh = "zsh";

  flake.wrappers.zsh = moduleWithSystem ({
    pkgs,
    pkgs-unstable,
    lib,
    ...
  }: {
    imports = [
      inputs.wrappers.lib.wrapperModules.zsh
    ];

    # Avoid selecting the overlaid zsh attribute from inside its own wrapper.
    package = pkgs.zsh-nixpkgs;

    zshAliases = {
      some = lib.getExe pkgs-unstable.vim;
      ff = lib.getExe pkgs.fastfetch;
      cat = lib.getExe pkgs.bat;
    };

    zshrc.content = builtins.readFile ./p10k.zsh;
  });

  flake.nixosModules.zsh = moduleWithSystem ({ self', ... }: {
    nixpkgs.overlays = [
      self.overlays.wrapper-dependencies
    ];

    programs.zsh.enable = true;
    users.defaultUserShell = self'.packages.zsh;
  });
}
