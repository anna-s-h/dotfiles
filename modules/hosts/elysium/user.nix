{...}:{
  flake.nixosModules.gor = {...}: {
    users.users.gor = {
      isNormalUser = true;
      initialPassword = "password";
      extraGroups = [
        "root"
        "wheel"
      ];
    };
  };
}
