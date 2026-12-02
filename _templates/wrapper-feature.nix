{self, ...}:{
  flake.wrappers.@package@ = { pkgs, ... }: let

# Set up dependency linking, depending on target configuration language
  #nixPaths = pkgs.writeText "nix_paths.lua" ''
  #  return {
  #    foot = "${pkgs.foot}/bin/foot",
  #  }
  #'';

  in {
  # Set up the files to be put in the nix store, including generated ones 
    #configFile."hyprland.lua".source = ./hyprland.lua;
    #configFile."nix_paths.lua".source = nixPaths;
  };

  flake.overlays.default = final: prev: {
    @package@ = (self.wrapperModules.@package@.apply { pkgs = prev; }).wrapper;
  };
}
