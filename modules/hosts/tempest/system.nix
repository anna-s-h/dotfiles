{...}:{
  flake.nixosModules.tempestHostConfig = {pkgs, ...}: {

    environment.systemPackages = with pkgs; [
      git
    ];

    imports = [
      ./_hardware-configuration.nix
      # generate with:
      # nixos-generate-config --no-filesystems --flake --dir .
    ];

    time.timeZone = "America/New_York";

    networking.hostName = "tempest";
    system.stateVersion = "26.05";
    fileSystems."/nix".neededForBoot = true;
    
    hardware.amdgpu.opencl.enable = true;
    hardware.enableRedistributableFirmware = true;
    environment.variables = {
      HSA_OVERRIDE_GFX_VERSION = "11.5.1";
      HCC_AMDGPU_TARGET = "gfx1151";
      HSA_ENABLE_SDMA = "1";
    };
    boot.kernelParams = [ "amd_io_mmu=on" "io_mmu=pt" ];

  };
}
