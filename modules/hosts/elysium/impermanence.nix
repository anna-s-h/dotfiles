{ self, ... }:
{
  flake.nixosModules.elysiumImpermanence = { ... }: {
    imports = [ self.nixosModules.btrfsRootRollback self.nixosModules.persistentPaths ];

    fileSystems."/" = {
      device = "/dev/disk/by-label/ELYSIUM_ROOT";
      fsType = "btrfs";
      options = [ "subvol=@root" "compress=zstd" ];
    };
    fileSystems."/boot" = {
      device = "/dev/disk/by-label/ELYSIUM_EFI";
      fsType = "vfat";
      options = [ "umask=0077" ];
      neededForBoot = true;
    };
    fileSystems."/nix" = {
      device = "/dev/disk/by-label/ELYSIUM_NIX";
      fsType = "ext4";
      neededForBoot = true;
    };
    fileSystems."/persist" = {
      device = "/dev/disk/by-label/ELYSIUM_PERSIST";
      fsType = "ext4";
      neededForBoot = true;
    };

    dendritic.impermanence.btrfsRootRollback = {
      enable = true;
      device = "/dev/disk/by-label/ELYSIUM_ROOT";
      rootSubvolume = "@root";
      blankSubvolume = "@root-blank";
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
