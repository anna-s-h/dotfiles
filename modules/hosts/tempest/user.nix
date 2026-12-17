{...}:{
  flake.nixosModules.solanum = {...}: {
    passwordFiles.users = [ "solanum" ];
    users.users.solanum = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
      ];
    };
    sops.secrets.github-ssh-private = {
      owner = "solanum";
      mode = "0400";
    };
    sops.secrets.github-ssh-public = {
      owner = "solanum";
      mode = "0400";
    };
  };
}
