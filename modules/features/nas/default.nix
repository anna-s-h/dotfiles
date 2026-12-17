# TODO: link some of these into homefolder
{ ... }: {
  flake.nixosModules.nas = { config, ... }: let
    automount_opts = "x-systemd.automount,noauto,x-systemd.idle-timeout=60,x-systemd.device-timeout=5s,x-systemd.mount-timeout=30s,nofail,uid=1000,gid=100";
    nas_credentials = "credentials=${config.sops.templates."nas-credentials".path}";
  in{

    sops.secrets = {
      myne-username = {
        owner = "root";
        mode = "0400";
      };
      myne-password = {
        owner = "root";
        mode = "0400";
      };
    };

    sops.templates."nas-credentials" = {
      content = ''
        username=${config.sops.placeholder.myne-username}
        password=${config.sops.placeholder.myne-password}
      '';
      mode = "0400";
    };

    fileSystems."/mnt/myne/webscrape" = {
      device = "//10.0.0.68/Webscrape";
      fsType = "cifs";
      options = ["${automount_opts},${nas_credentials}"];
    };

    fileSystems."/mnt/myne/media" = {
      device = "//10.0.0.68/Media";
      fsType = "cifs";
      options = ["${automount_opts},${nas_credentials}"];
    };

    fileSystems."/mnt/myne/backups" = {
      device = "//10.0.0.68/Backups";
      fsType = "cifs";
      options = ["${automount_opts},${nas_credentials}"];
    };

    fileSystems."/mnt/myne/sync" = { #TODO get synology sync working instead
      device = "//10.0.0.68/Sync";
      fsType = "cifs";
      options = ["${automount_opts},${nas_credentials}"];
    };
  };
}
