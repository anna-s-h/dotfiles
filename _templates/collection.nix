{ self, ... }: {
  flake.nixosModules.@NAME@ = { ... }: let
    modules = with self.nixosModules; [
@MODULES@
    ];
  in {
    imports = modules;
  };
}
