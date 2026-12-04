{...}:{
  flake.nixosModules.bootloader = {pkgs, ...}: {

    boot = {
      loader = {
        timeout = 1;
        efi.canTouchEfiVariables = true;
        grub = {
          efiSupport = true;
          device = "nodev";
        };
      };
      kernelPackages = pkgs.linuxPackages_latest;
    };

  };
}
