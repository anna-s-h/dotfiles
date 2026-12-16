# TODO: use proper secrets management; link some of these into homefolder
{ ... }: {
  flake.nixosModules.nas = { ... }: let
    automount_opts = "x-systemd.automount,noauto,x-systemd.idle-timeout=60,x-systemd.device-timeout=5s,x-systemd.mount-timeout=30s,nofail,uid=1000,gid=100";
    nas_credentials = "credentials=/mnt/NAS/credentials";
  in{

    fileSystems."/mnt/NAS/webscrape" = {
      device = "//10.0.0.68/Webscrape";
      fsType = "cifs";
      options = ["${automount_opts},${nas_credentials}"];
    };

    fileSystems."/mnt/NAS/media" = {
      device = "//10.0.0.68/Media";
      fsType = "cifs";
      options = ["${automount_opts},${nas_credentials}"];
    };

    fileSystems."/mnt/NAS/backups" = {
      device = "//10.0.0.68/Backups";
      fsType = "cifs";
      options = ["${automount_opts},${nas_credentials}"];
    };

    fileSystems."/mnt/NAS/sync" = { #TODO get synology sync working instead
      device = "//10.0.0.68/Sync";
      fsType = "cifs";
      options = ["${automount_opts},${nas_credentials}"];
    };
  };
}
