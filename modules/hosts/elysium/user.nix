{...}:{
  flake.nixosModules.gor = {...}: {
    users.users.gor = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
      ];
    };
  };
}
