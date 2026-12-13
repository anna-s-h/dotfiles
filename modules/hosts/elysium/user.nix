{...}:{
  flake.nixosModules.gor = {...}: {
    users.users.gor = {
      isNormalUser = true;
      extraGroups = [
        "root"
        "wheel"
      ];
    };
  };
}
