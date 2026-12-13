{ ... }: {
  flake.nixosModules.mouseMods = { ... }: {
    
    services.keyd = {
      enable = true;
      keyboards = {
        mouse = {
          ids = ["1532:00b2:19ad785e"];
          settings = {
            main = {
              mouse2 = "rightshift";
              mouse1 = "rightcontrol";
            };
          };
        };
      };
    };

  };
}
