{ ... }: {
  flake.nixosModules.nh = { ... }: {
    persist.users.directories = [
      "dotfiles"
    ];
    programs.nh = {
      enable = true;
      flake = "$HOME/dotfiles";
      clean = {
        enable = true;
        extraArgs = "--keep-since 14d --keep 5";
      };
    };
  };
}
