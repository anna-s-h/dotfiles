{...}:{
  flake.nixosModules.tempestDisks = {...}: {
    # Apply with:
    # sudo nix --extra-experimental-features "nix-command flakes" run 'github:nix-community/disko/latest#disko-install' -- --flake .#nixos --disk main /dev/USEREALDISKNAME

    disko.devices.nodev = {
      "/" = {
        fsType = "tmpfs";
        mountOptions = [
          "size=25%"
          "mode=755"
        ];
      };
    };
    disko.devices.disk.main = {
      device = "/dev/nvme"; #fix!!
      type = "disk";
      content.type = "gpt";
      content.partitions = {
        # needed if I want to support legacy/BIOS:
        #boot = {
        #  name = "boot";
        #  size = "1M";
        #  type = "EF02";
        #};
        esp = {
          name = "ESP";
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
          };
        };
        #swap = {};
        root = {
          name = "root";
          size = "100%";
          content = {
            type = "btrfs";
            extraArgs = [ "-f" ];
            subvolumes = {
              "/persist" = {
                mountOptions = [ "subvol=persist" "noatime" ];
                mountpoint = "/persist";
              };
              "/nix" = {
                mountOptions = [ "subvol=nix" "noatime" ];
                mountpoint = "/nix";
              };
            };
          };
        };
      };
    };
  };
}
