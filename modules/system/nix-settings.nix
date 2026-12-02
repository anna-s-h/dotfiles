{inputs, ...}: {
  perSystem = {system, ...}: {
    _module.args = {
      pkgs-unstable = import inputs.nixpkgs-unstable {
        inherit system;
      };
    };
  };
}
