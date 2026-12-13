{ inputs, ... }: {
  flake.nixosModules.preservation = { config, lib, ... }:
    let
      cfg = config.persist;
      inherit (lib) mkOption types;
      entries = description: mkOption {
        type = types.listOf (types.either types.str types.attrs);
        default = [ ];
        inherit description;
      };
    in {
    imports = [ inputs.preservation.nixosModules.preservation ];

    # Utility for modules to more easily register persistent files
    options.persist = {
      root = mkOption {
        type = types.str;
        default = "/persist";
        description = "Where persisted state lives (a real filesystem).";
      };
      directories = entries "System directories to keep (absolute paths).";
      files = entries "System files to keep (absolute paths).";
    };

    config = {
      fileSystems.${cfg.root}.neededForBoot = true;

      # prevent redundant preservation where it is already handled by this module
      systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];
      boot.tmp.cleanOnBoot = true;

      preservation = {
        enable = true;
        # CHANGED: the root and the feature lists come from persist.*
        preserveAt.${cfg.root} = {
          files = [
            { file = "/etc/machine-id"; inInitrd = true; }
          ] ++ cfg.files;
          directories = [
            "/var/lib/systemd/timers"
            "/var/lib/nixos"
            "/var/log"
            "/var/lib/bluetooth"
            "/var/lib/boltd"
            "/var/lib/fwupd"
            "/var/lib/alsa"
            "/var/lib/upower"
            "/var/lib/cups"
            "/etc/NetworkManager/system-connections"
            "/tmp" # cleaned on reboot anyway; exists on disk in case someone tries writing large files to it
          ] ++ cfg.directories;
        };
      };
    };
  };
}
