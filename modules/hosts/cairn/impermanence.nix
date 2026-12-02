{ self, ... }:
{
  flake.nixosModules.cairnImpermanence = { ... }: {
    imports = [ self.nixosModules.tmpfsRoot self.nixosModules.persistentPaths ];

    fileSystems."/boot" = {
      device = "/dev/disk/by-label/CAIRN_EFI";
      fsType = "vfat";
      options = [ "umask=0077" ];
      neededForBoot = true;
    };
    fileSystems."/nix" = {
      device = "/dev/disk/by-label/CAIRN_NIX";
      fsType = "ext4";
      neededForBoot = true;
    };
    fileSystems."/persist" = {
      device = "/dev/disk/by-label/CAIRN_PERSIST";
      fsType = "exfat";
      options = [ "uid=1000" "gid=100" "fmask=0177" "dmask=0077" "noatime" ];
      neededForBoot = true;
    };

    boot.loader.grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      efiInstallAsRemovable = true;
    };
    boot.loader.efi.canTouchEfiVariables = false;

    # exFAT cannot store Unix metadata or links. Persistent data itself is kept
    # as ordinary files/directories; symlinks are created on the tmpfs root.
    # The mount-wide uid/mode options are convenience, not a security boundary.
    dendritic.persistence = {
      enable = true;
      mountPoint = "/persist";
      directories = {
        "/home/sheogorath/Documents" = "Documents";
        "/home/sheogorath/.ssh" = ".ssh";
        "/home/sheogorath/.gnupg" = ".gnupg";
        "/home/sheogorath/.local/share/keyrings" = ".local/share/keyrings";
      };
    };
  };
}
