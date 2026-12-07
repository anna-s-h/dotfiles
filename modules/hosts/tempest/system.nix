# ══════════════════════════════════════════════════════════════════════
# tempest: host settings (name, time, users' passwords, per-host feature settings)
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  flake.nixosModules.tempestHostConfig = { lib, pkgs, ... }: {
    imports = [
      ./_hardware-configuration.nix
      # regenerate on the machine with:
      # nixos-generate-config --no-filesystems --show-hardware-config > _hardware-configuration.nix
    ];

    # ── Identity ──
    networking.hostName = "tempest";
    time.timeZone = "America/New_York";
    system.stateVersion = "26.05";
    fileSystems."/nix".neededForBoot = true;

    environment.systemPackages = with pkgs; [ git ];

    # ── Users' passwords ──
    # / is a tmpfs, so the user password database is rebuilt on every boot: passwords
    # come from hashed files on /persist instead. Create them BEFORE the first reboot:
    #   mkdir -p /mnt/persist/passwords && mkpasswd -m yescrypt > /mnt/persist/passwords/solanum
    #   (same for sheogorath), chmod 600 both.
    users.mutableUsers = false;
    users.users = lib.genAttrs [ "solanum" "sheogorath" ] (name: {
      hashedPasswordFile = "/persist/passwords/${name}";
      initialPassword = lib.mkForce null;
    });

    # ── nh: where this repo lives ── NEW (nh itself is in core)
    programs.nh.flake = "/home/solanum/dotfiles";

    # ── Monitors ── NEW (backlog "monitors per system with fallback")
    # Hyprland loads this file if it exists; other monitors use the fallback rule.
    environment.etc."hypr/monitors.lua".source = ./monitors.lua;

    # ── NAS ── NEW (decision Q6: the old hosts/nas.nix mounts, as they were)
    # Credential files (username=/password=, chmod 600) go on /persist BEFORE first use:
    #   /persist/secrets/nas-credentials     (10.0.0.68)
    #   /persist/secrets/dadnas-credentials  (10.0.0.12)
    # Nothing at these addresses = the mount just fails on access; boot is not affected.
    nas = {
      mounts = {
        "/mnt/NAS/webscrape".device = "//10.0.0.68/Webscrape";
        "/mnt/NAS/media".device = "//10.0.0.68/Media";
        "/mnt/NAS/backups".device = "//10.0.0.68/Backups";
        "/mnt/NAS/sync".device = "//10.0.0.68/Sync";
        # NOTE: copied as it was. CIFS needs a share name (//10.0.0.12/<share>), so this
        # one can never mount until the share is added.
        "/mnt/DadNAS" = {
          device = "//10.0.0.12";
          credentialsFile = "/persist/secrets/dadnas-credentials";
        };
      };
      linkFor = [ "solanum" ];
    };

    # ── Music ── NEW (decision Q10: the library is on the NAS)
    music.directory = "/mnt/NAS/media/music";
  };
}
