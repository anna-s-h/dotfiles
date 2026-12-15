{ inputs, moduleWithSystem, self, ... }: {
  flake.wrappers.hyprland = moduleWithSystem ({ pkgs, self', pkgs-base, ... }: {
    imports = [ inputs.wrappers.lib.wrapperModules.hyprland ];
    package = pkgs-base.hyprland;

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
        obsidian = "${pkgs.lib.getExe pkgs.obsidian}";
        screenshot = "${pkgs.lib.getExe self'.packages.screenshot}";
      }

      dofile("${./hyprland.lua}")
    '';
    # add xkbFile = "${../keyboard/keymap.xkb}";
  });

  flake.nixosModules.hyprland = moduleWithSystem ({ self', ... }: {
    programs.hyprland = {
      enable = true;
      package = self'.packages.hyprland;
      xwayland.enable = true;
    };
  });

}
