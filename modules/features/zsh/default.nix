{ inputs, moduleWithSystem, self, ... }: {
  flake.wrappers.zsh = moduleWithSystem ({ pkgs, pkgs-base, ... }: {
    imports = [ inputs.wrappers.lib.wrapperModules.zsh ];
    
    package = pkgs-base.zsh;

    zshAliases = {
      some = pkgs.lib.getExe pkgs.nvim;
      ff = pkgs.lib.getExe pkgs.fastfetch;
      cat = pkgs.lib.getExe pkgs.bat;
    };

    zshrc.content = 
    "source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme\n"
    + builtins.readFile ./p10k.zsh;
  });

  flake.nixosModules.zsh = moduleWithSystem ({ self', ... }: {
    programs.zsh.enable = true;
    users.defaultUserShell = self'.packages.zsh;
  });

}
