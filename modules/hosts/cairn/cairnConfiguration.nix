# CHANGED: was system.nix / cairnHostConfig (voidarc naming: <host>Configuration)
{...}:{
  flake.nixosModules.cairnConfiguration = {pkgs, lib, ...}: {

    nixpkgs.hostPlatform = "x86_64-linux";

    #boot.kernelPackages = pkgs.linuxPackages_latest;

    #boot.loader.efi.canTouchEfiVariables = lib.mkForce false;

    #boot.loader.grub.efiSupport = true;
    #boot.loader.grub.efiInstallAsRemovable = true;
    #boot.loader.grub.device = "nodev";

    #hardware.enableAllFirmware = true;

    boot.initrd.availableKernelModules = [
      "ahci"
      "nvme"
      "sd_mod"
      "sr_mod"
      "uas"
      "usb_storage"
      "usbhid"
      "xhci_pci"
    ];

    fileSystems."/" = {
      device = "none";
      fsType = "tmpfs";
      options = [ "mode=0755" ];
    };

    fileSystems."/boot" = {
      device = "/dev/disk/by-label/CAIRN_BOOT";
      fsType = "vfat";
      options = [ "umask=0077" ];
    };

    fileSystems."/nix" = {
      device = "/dev/disk/by-label/CAIRN_NIX";
      fsType = "ext4";
    };

    fileSystems."/persist" = {
      device = "/dev/disk/by-label/CAIRN_DATA";
      fsType = "exfat";
      options = [
        "uid=1000"
        "gid=100"
        "umask=0022"
      ];
    };

    environment.systemPackages = with pkgs; [
      git
    ];

    networking.hostName = "cairn";

  };
}
