{ ... }: {
  flake.nixosModules.mouseMods = { ... }: {
    services.kanata = {
      enable = true;
      keyboards = {
        mouseMods = {
          devices = ["/dev/input/by-id/usb-Razer_Razer_DeathAdder_V3-event-mouse"];
          config = ''
            (defsrc mfwd mbck)
            (deflayer mouseMods lsft lctl)
          '';
        };
      };
    };
  };
}

