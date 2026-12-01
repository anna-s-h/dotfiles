{...}:{
  flake.nixosModules.user = {...}: {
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
