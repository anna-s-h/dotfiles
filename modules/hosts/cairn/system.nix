{ ... }: {
  flake.nixosModules.cairnHostConfig = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [ git exfatprogs ];
    networking.hostName = "cairn";
    networking.useDHCP = true;
    nixpkgs.hostPlatform = "x86_64-linux";
    hardware.enableRedistributableFirmware = true;
    hardware.graphics.enable = true;
    boot.supportedFilesystems = [ "exfat" ];

    # Cairn must boot on arbitrary x86_64 machines rather than one machine's
    # generated hardware configuration.
    boot.initrd.availableKernelModules = [
      "xhci_pci" "ahci" "usb_storage" "uas" "usbhid"
      "sd_mod" "nvme" "nvme_core" "mmc_block"
    ];
  };
}
