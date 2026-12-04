{ inputs, moduleWithSystem, self, ... }: {
  flake.wrappers.zsh = moduleWithSystem ({ pkgs, pkgs-unstable, lib, ... }: {
    imports = [ inputs.wrappers.lib.wrapperModules.zsh ];

    zshAliases = {
      some = lib.getExe pkgs-unstable.vim;
      ff = lib.getExe pkgs.fastfetch;
      cat = lib.getExe pkgs.bat;
    };

    zshrc.content = builtins.readFile ./p10k.zsh;
  });

  flake.nixosModules.zsh = moduleWithSystem ({ self', ... }: {
    programs.zsh.enable = true;
    users.defaultUserShell = self'.packages.zsh;
  });

}
