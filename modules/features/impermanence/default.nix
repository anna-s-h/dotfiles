{ lib, ... }:
{
  # Shared persistence primitives. Paths are moved under a persistent mount and
  # replaced with symlinks during activation. This works on filesystems that
  # cannot store Unix ownership, modes, or symlinks themselves (notably exFAT),
  # because the symlinks live on the host root filesystem.
  flake.nixosModules.persistentPaths = { config, lib, ... }:
    let
      cfg = config.dendritic.persistence;
      persistOne = path: relativeTarget: ''
        source=${lib.escapeShellArg path}
        target=${lib.escapeShellArg "${cfg.mountPoint}/${relativeTarget}"}
        mkdir -p "$(dirname "$target")"
        if [ -L "$source" ] && [ "$(readlink "$source")" = "$target" ]; then
          :
        else
          if [ -e "$source" ] || [ -L "$source" ]; then
            if [ -d "$source" ] && [ ! -L "$source" ]; then
              mkdir -p "$target"
              cp -r -n "$source/." "$target/"
            elif [ ! -e "$target" ]; then
              mv "$source" "$target"
            fi
            rm -rf "$source"
          else
            mkdir -p "$target"
          fi
          mkdir -p "$(dirname "$source")"
          ln -s "$target" "$source"
        fi
      '';
    in
    {
      options.dendritic.persistence = {
        enable = lib.mkEnableOption "activation-time persistent path links";
        mountPoint = lib.mkOption {
          type = lib.types.str;
          default = "/persist";
          description = "Mounted filesystem used to hold persistent paths.";
        };
        directories = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = { };
          description = "Map of absolute source directories to relative paths on the persistent filesystem.";
        };
      };

      config = lib.mkIf cfg.enable {
        system.activationScripts.persistentPaths = {
          deps = [ "users" ];
          text = ''
            set -eu
            if ! mountpoint -q ${lib.escapeShellArg cfg.mountPoint}; then
              echo "Persistent filesystem ${cfg.mountPoint} is not mounted" >&2
              exit 1
            fi
            ${lib.concatStringsSep "\n" (lib.mapAttrsToList persistOne cfg.directories)}
          '';
        };
      };
    };

  # Root is an in-memory filesystem. Persistent mounts such as /boot, /nix,
  # and /persist must be declared by the consuming host module.
  flake.nixosModules.tmpfsRoot = { ... }: {
    fileSystems."/" = {
      device = "none";
      fsType = "tmpfs";
      options = [ "mode=755" ];
    };
  };

  # Reset a Btrfs root subvolume from a pristine snapshot before mounting /.
  flake.nixosModules.btrfsRootRollback = { config, lib, pkgs, ... }:
    let cfg = config.dendritic.impermanence.btrfsRootRollback;
    in {
      options.dendritic.impermanence.btrfsRootRollback = {
        enable = lib.mkEnableOption "Btrfs root subvolume reset during initrd";
        device = lib.mkOption { type = lib.types.str; example = "/dev/disk/by-label/ELYSIUM_ROOT"; };
        rootSubvolume = lib.mkOption { type = lib.types.str; default = "@root"; };
        blankSubvolume = lib.mkOption { type = lib.types.str; default = "@root-blank"; };
      };
      config = lib.mkIf cfg.enable {
        boot.initrd.supportedFilesystems = [ "btrfs" ];
        boot.initrd.extraUtilsCommands = lib.mkAfter ''
          copy_bin_and_libs ${pkgs.btrfs-progs}/bin/btrfs
        '';
        boot.initrd.postDeviceCommands = lib.mkBefore ''
          set -eu
          mkdir -p /mnt
          mount -t btrfs -o subvolid=5 ${lib.escapeShellArg cfg.device} /mnt
          cleanup() { umount /mnt; }
          trap cleanup EXIT
          if ! btrfs subvolume show /mnt/${lib.escapeShellArg cfg.blankSubvolume} >/dev/null 2>&1; then
            echo "Missing pristine Btrfs subvolume: ${cfg.blankSubvolume}" >&2
            exit 1
          fi
          if btrfs subvolume show /mnt/${lib.escapeShellArg cfg.rootSubvolume} >/dev/null 2>&1; then
            btrfs subvolume delete /mnt/${lib.escapeShellArg cfg.rootSubvolume}
          fi
          btrfs subvolume snapshot /mnt/${lib.escapeShellArg cfg.blankSubvolume} /mnt/${lib.escapeShellArg cfg.rootSubvolume}
          umount /mnt
          trap - EXIT
        '';
      };
    };

  # Recreate a dedicated Btrfs /tmp subvolume on each boot.
  flake.nixosModules.btrfsTmpRollback = { config, lib, pkgs, ... }:
    let cfg = config.dendritic.impermanence.btrfsTmpRollback;
    in {
      options.dendritic.impermanence.btrfsTmpRollback = {
        enable = lib.mkEnableOption "Btrfs /tmp subvolume reset during initrd";
        device = lib.mkOption { type = lib.types.str; example = "/dev/disk/by-label/TEMPEST_TMP"; };
        subvolume = lib.mkOption { type = lib.types.str; default = "@tmp"; };
      };
      config = lib.mkIf cfg.enable {
        boot.initrd.supportedFilesystems = [ "btrfs" ];
        boot.initrd.extraUtilsCommands = lib.mkAfter ''
          copy_bin_and_libs ${pkgs.btrfs-progs}/bin/btrfs
        '';
        boot.initrd.postDeviceCommands = lib.mkAfter ''
          set -eu
          mkdir -p /mnt
          mount -t btrfs -o subvolid=5 ${lib.escapeShellArg cfg.device} /mnt
          cleanup() { umount /mnt; }
          trap cleanup EXIT
          if btrfs subvolume show /mnt/${lib.escapeShellArg cfg.subvolume} >/dev/null 2>&1; then
            btrfs subvolume delete /mnt/${lib.escapeShellArg cfg.subvolume}
          fi
          btrfs subvolume create /mnt/${lib.escapeShellArg cfg.subvolume}
          chmod 1777 /mnt/${lib.escapeShellArg cfg.subvolume}
          umount /mnt
          trap - EXIT
        '';
      };
    };
}
