# ══════════════════════════════════════════════════════════════════════
# tempest: NAS mounts
# NEW: split out of system.nix (host split by concern); merges into tempestConfiguration
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  flake.nixosModules.tempestConfiguration = { ... }: {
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
  };
}
