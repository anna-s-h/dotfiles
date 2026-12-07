# CHANGED: moved from modules/features/core/bootloader.nix (voidarc layout, see docs/dendritic-references.md)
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
