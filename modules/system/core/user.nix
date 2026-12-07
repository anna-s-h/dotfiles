# CHANGED: moved from modules/features/core/user.nix (voidarc layout, see docs/dendritic-references.md)
# Although Sheogorath is the primary user of Cairn, it also exists as a minimal backup user
# in case something goes terribly wrong on another machine.

{...}:{
  flake.nixosModules.sheogorath = {...}: {
    users.users.sheogorath = {
      isNormalUser = true;
      initialPassword = "password";
      extraGroups = [
        "wheel"
      ];
    };
  };
}
