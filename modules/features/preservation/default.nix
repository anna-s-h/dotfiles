{ inputs, ... }: {
  flake.nixosModules.preservation = { config, lib, ... }: let
    cfg = config.persist;
    inherit (lib) mkOption types;

    entries = description: mkOption {
      type = types.listOf (types.either types.str types.attrs);
      default = [ ];
      inherit description;
    };

    # Preserve the upstream preservation module's per-entry attributes.
    # String entries remain convenient; directories get the existing default
    # permissions, while files use the upstream file entry shape unchanged.
    normalizeDirectory = entry:
      if builtins.isString entry then {
        directory = entry;
        mode = "0755";
      } else
        entry;

    normalizeFile = entry:
      if builtins.isString entry then {
        file = entry;
      } else
        entry;

    normalUsers = lib.filterAttrs
      (_: user: user.isNormalUser or false)
      config.users.users;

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
      users.directories = entries "Per-user directories to keep (paths relative to home).";
      files = entries "System files to keep (absolute paths).";
      users.files = entries "Per-user files to keep (paths relative to home).";
    };

    config = {
      fileSystems.${cfg.root}.neededForBoot = true;

      # prevent redundant preservation where it is already handled by this module
      systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];
      boot.tmp.cleanOnBoot = true;

      preservation = {
        enable = true;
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
            { directory = "/tmp"; mode = "1777"; } # cleaned on reboot anyway; exists on disk in case someone tries writing large files to it
          ] ++ cfg.directories;
          users = lib.mapAttrs (_: _: {
            directories = map normalizeDirectory cfg.users.directories;
            files = map normalizeFile cfg.users.files;
          }) normalUsers;
        };
      };
    };
  };
}
