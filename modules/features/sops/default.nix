{ inputs, ... }: {
  flake.nixosModules.sops = { pkgs, ... }: {
    imports = [ inputs.sops-nix.nixosModules.default ];
    sops = {
      age.keyFile = "/persist/sops-age-key";
      defaultSopsFile = ../../../secrets.yaml;
    };
  };
}
