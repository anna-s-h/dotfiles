{...}:{
  flake.nixosModules.solanum = {...}: {
    users.users.solanum = {
      isNormalUser = true;
      initialPassword = "password";
      extraGroups = [
        "root"
        "wheel"
      ];
    };
  };
}
