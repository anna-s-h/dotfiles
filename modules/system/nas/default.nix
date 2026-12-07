# ══════════════════════════════════════════════════════════════════════
# Feature: nas — Samba client + NAS mounts (NEW, backlog "samba", "nas link")
# CHANGED: moved from modules/features/nas/default.nix (voidarc layout, see docs/dendritic-references.md)
# Browses SMB shares in file managers, and mounts the host's shares on demand
# (first access mounts, 60 s idle unmounts, as on the old hosts/nas.nix).
# CHANGED (decision Q6): one share → any number of shares (`nas.mounts`), so the old
# build's five mounts port as they were; ~/nas links to the folder holding them.
# Credentials: root-only files on /persist, never in this repo, e.g.
#   /persist/secrets/nas-credentials  →  username=...  password=...  (chmod 600)
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  flake.nixosModules.nas = { config, lib, pkgs, ... }:
    let
      cfg = config.nas;
    in {

      # ── Options (set per host) ──
      options.nas = {
        mounts = lib.mkOption {
          type = lib.types.attrsOf (lib.types.submodule {
            options = {
              device = lib.mkOption {
                type = lib.types.str;
                example = "//nas.lan/media";
                description = "SMB share (//host/share).";
              };
              credentialsFile = lib.mkOption {
                type = lib.types.str;
                default = "/persist/secrets/nas-credentials";
                description = "cifs credentials file (username=/password= lines), root-only.";
              };
            };
          });
          default = { };
          example = { "/mnt/NAS/media".device = "//nas.lan/media"; };
          description = "Mount point → share. Empty = client tools only.";
        };
        linkTarget = lib.mkOption {
          type = lib.types.str;
          default = "/mnt/NAS";
          description = "Folder the ~/nas link points to.";
        };
        linkFor = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          example = [ "solanum" ];
          description = "Users who get a ~/nas link.";
        };
      };

      config = lib.mkMerge [
        # ── SMB client (always) ──
        {
          environment.systemPackages = with pkgs; [ cifs-utils samba ];
          services.gvfs.enable = true;           # smb:// in file managers
          services.samba-wsdd = {                # find Windows/Samba hosts on the LAN
            enable = true;
            openFirewall = true;
          };
        }

        # ── The mounts (old automount options) + links ──
        (lib.mkIf (cfg.mounts != { }) {
          fileSystems = lib.mapAttrs (_: m: {
            inherit (m) device;
            fsType = "cifs";
            options = [
              "x-systemd.automount" "noauto" "x-systemd.idle-timeout=60"
              "x-systemd.device-timeout=5s" "x-systemd.mount-timeout=30s" "nofail"
              "uid=1000" "gid=100"
              "credentials=${m.credentialsFile}"
            ];
          }) cfg.mounts;

          systemd.tmpfiles.settings."10-nas-links" = lib.genAttrs
            (map (u: "/home/${u}/nas") cfg.linkFor)
            (_: { L.argument = cfg.linkTarget; });
        })
      ];
    };
}
