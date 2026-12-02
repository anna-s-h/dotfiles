{ self, ... }:
{
  flake.nixosModules.tempestImpermanence = { ... }: {
    imports = [ self.nixosModules.tmpfsRoot self.nixosModules.btrfsTmpRollback self.nixosModules.persistentPaths ];

    fileSystems."/boot" = {
      device = "/dev/disk/by-label/TEMPEST_EFI";
      fsType = "vfat";
      options = [ "umask=0077" ];
      neededForBoot = true;
    };
    fileSystems."/nix" = {
      device = "/dev/disk/by-label/TEMPEST_NIX";
      fsType = "ext4";
      neededForBoot = true;
    };
    fileSystems."/persist" = {
      device = "/dev/disk/by-label/TEMPEST_PERSIST";
      fsType = "ext4";
      neededForBoot = true;
    };
    fileSystems."/tmp" = {
      device = "/dev/disk/by-label/TEMPEST_TMP";
      fsType = "btrfs";
      options = [ "subvol=@tmp" "noatime" "compress=zstd" ];
    };

    dendritic.impermanence.btrfsTmpRollback = {
      enable = true;
      device = "/dev/disk/by-label/TEMPEST_TMP";
      subvolume = "@tmp";
    };
    dendritic.persistence = {
      enable = true;
      directories = {
        "/var/lib/nixos" = "state/nixos";
        "/var/lib/NetworkManager" = "state/NetworkManager";
        "/var/lib/bluetooth" = "state/bluetooth";
        "/home/sheogorath/Documents" = "Documents";
        "/home/sheogorath/.ssh" = ".ssh";
        "/home/sheogorath/.gnupg" = ".gnupg";
        "/home/sheogorath/.local/share/keyrings" = ".local/share/keyrings";
      };
    };
  };
}
