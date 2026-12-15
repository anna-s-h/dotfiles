{ config, ... }: let
  # TODO: Bring back the color feature
  #c = config.colors;
  #a = c.ansi;
in {
  flake.nixosModules.foot = { pkgs, ... }: {
    fonts.packages = [
      pkgs.nerd-fonts.meslo-lg
    ];
    programs.foot = {
      enable = true;
      enableZshIntegration = true;

      settings = {
        main = {
          font = "MesloLGS Nerd Font:size=11.5";
          pad = "0x0 center";
        };
        mouse.hide-when-typing = "yes";
        scrollback.lines = 10000;

        #colors-dark = {
        #  alpha = "0.90";
        #  background = c.common.background;
        #  foreground = c.common.foreground;
        #  selection-background = c.common.background-selection;
        #  selection-foreground = c.common.foreground;
        #  regular0 = a.black; regular1 = a.red;     regular2 = a.green; regular3 = a.yellow;
        #  regular4 = a.blue;  regular5 = a.magenta; regular6 = a.cyan;  regular7 = a.white;
        #  bright0 = a.black-bold; bright1 = a.red-bold;     bright2 = a.green-bold; bright3 = a.yellow-bold;
        #  bright4 = a.blue-bold;  bright5 = a.magenta-bold; bright6 = a.cyan-bold;  bright7 = a.white-bold;
        #};
      };
    };
  };
}
