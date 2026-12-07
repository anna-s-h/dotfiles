# CHANGED: moved from modules/features/preservation/default.nix (voidarc layout, see docs/dendritic-references.md)
# Persistence for hosts whose / is a tmpfs. The host must define a
# fileSystems."/persist" (or a disko mountpoint) that holds the real data.
{ inputs, ... }: {
  # NEW: input declared here (flake-file), not in flake.nix
  flake-file.inputs.preservation.url = "github:nix-community/preservation";

  flake.nixosModules.preservation = { config, lib, ... }:
    let
      cfg = config.persist; # options: system/preservation/persist.nix
      home = config.users.users.${cfg.user}.home;
      userDir = { user = cfg.user; group = "users"; mode = "0755"; };
    in {
    imports = [ inputs.preservation.nixosModules.preservation ];

    # preservation needs systemd in the initrd: the default on 26.05, and the only
    # stage 1 from 26.11 on (where setting boot.initrd.systemd.enable is an error)
    boot.tmp.cleanOnBoot = true;
    fileSystems.${cfg.root}.neededForBoot = true;

    # the machine-id is bind-mounted from /persist in the initrd, so there is
    # nothing for systemd to commit
    systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];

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
          "/var/lib/boltd"        # authorised USB4 / Thunderbolt devices
          "/var/lib/fwupd"
          "/var/lib/alsa"
          "/var/lib/upower"
          "/var/lib/cups"
          "/etc/NetworkManager/system-connections"
        ] ++ cfg.directories;
        # NEW: the features' home entries (persist.home.*)
        users = lib.optionalAttrs (cfg.user != null) {
          ${cfg.user} = {
            inherit (cfg.home) directories files;
          };
        };
      };
    };

    # ── Parent dirs owned by the user ── (moved from hosts/tempest/preservation.nix)
    # preservation creates missing parents as root; without these ~/.local, ~/.config
    # and ~/.cache would be root-owned and apps couldn't write next to the preserved folders.
    systemd.tmpfiles.settings.preservation = lib.optionalAttrs (cfg.user != null) {
      "${home}/.local".d = userDir;
      "${home}/.local/state".d = userDir;
      "${home}/.local/share".d = userDir;
      "${home}/.config".d = userDir;
      "${home}/.cache".d = userDir;
    };
  };
}
