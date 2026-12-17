{ ... }: {
  flake.nixosModules.git-github = { config, ... }: {
    sops.secrets.github-ssh-private = {};

    programs.ssh = {
      extraConfig = ''
        Host github.com
          IdentityFile ${config.sops.secrets.github-ssh-private.path}
          IdentitiesOnly yes
      '';
    };
  };
}
