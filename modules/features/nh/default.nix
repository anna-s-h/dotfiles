{ ... }: {
  flake.nixosModules.nh = { ... }: {
    programs.nh = {
      enable = true;
      # put flake path in home and preserve it
      clean = {
        enable = true;
        extraArgs = "--keep-since 14d --keep 5";
      };
    };
  };
}
