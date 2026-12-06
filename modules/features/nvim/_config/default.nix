{  
  imports = [
    ./plugins.nix
    ./remap.nix
    ./options.nix
  ];
  nixpkgs.config.allowUnfree = true;
  colorschemes.ayu = {
    enable = true;
    #disable_background = true;
    settings = {
      mirage = true;
      #overrides = {
      #  "Normal" = { bg = "none"; };
      #  "NormalFloat" = { bg = "none"; };
      #};
    };
  };
}
