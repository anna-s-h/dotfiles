# Although Sheogorath is the primary user of Cairn, it also exists as a minimal backup user
# in case something goes terribly wrong on another machine.

{...}:{
  flake.nixosModules.sheogorath = {...}: {
    passwordFiles.users = [ "sheogorath" ];
    users.users.sheogorath = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
      ];
    };
  };
}
