{ inputs, moduleWithSystem, self, ... }: {
  flake.wrappers.hyprland = moduleWithSystem ({ pkgs, pkgs-unstable, ... }: {
    imports = [ inputs.wrappers.lib.wrapperModules.hyprland ];

    lua.dirs = [ ./. ];

    configFile = ''
      nix = {
        terminal = "${pkgs.lib.getExe pkgs.foot}";
        yazi = "${pkgs.lib.getExe pkgs.yazi}";
        rofi = "${pkgs.lib.getExe pkgs.rofi}";
        btop = "${pkgs.lib.getExe pkgs.btop}";
        playerctl = "${pkgs.lib.getExe pkgs.playerctl}";
        wpctl = "${pkgs.lib.getExe' pkgs.wireplumber "wpctl"}";
        hypridle = "${pkgs.lib.getExe pkgs.hypridle}";
      }

      dofile("${./hyprland.lua}")
    '';
    # add xkbFile = "${../keyboard/keymap.xkb}";
  });

  flake.nixosModules.hyprland = moduleWithSystem ({ self', ... }: {
    programs.hyprland = {
      enable = true;
      package = self'.packages.hyprland;
    };
  });

}
