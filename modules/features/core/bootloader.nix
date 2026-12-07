{...}:{
  flake.nixosModules.bootloader = {pkgs, ...}: {

    boot = {
      loader = {
        timeout = 1;
        efi.canTouchEfiVariables = true;
        systemd-boot.enable = true;
      };
      kernelPackages = pkgs.linuxPackages_latest;
    };

  };
}
