{...}:{
  flake.nixosModules.solanum = {...}: {
    passwordFiles.users = [ "solanum" ];
    users.users.solanum = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
      ];
    };
  };
}
