# Impermanence and portable Cairn storage

This feature set gives the three hosts separate root-storage strategies:

- **Cairn:** tmpfs root, separate `/boot` and `/nix`, and one exFAT `/persist` partition that fills the remainder of the USB drive. Selected user data is persisted there as ordinary files and directories, so the same volume can be used as external storage by Windows, macOS, and Linux.
- **Elysium:** Btrfs root rollback from `@root-blank`, with separate `/boot`, `/nix`, and `/persist` filesystems.
- **Tempest:** tmpfs root, separate `/boot`, `/nix`, and `/persist`, plus a Btrfs `/tmp` subvolume recreated at boot.

The Elysium and Tempest modules are exported but deliberately not enabled in their host configurations. Their labels, partition layouts, and Btrfs subvolumes must be reconciled with the actual disks before enabling them.

## Cairn partition layout

The install script sizes the first three partitions identically on every drive and lets the final partition consume all remaining usable sectors:

| GPT partition | Filesystem | Mount | Size |
|---|---|---|---:|
| `CAIRN_BIOS` | Unformatted BIOS boot | — | 2 MiB |
| `CAIRN_EFI` | FAT32 | `/boot` | 512 MiB |
| `CAIRN_NIX` | ext4 | `/nix` | 32 GiB |
| `CAIRN_PERSIST` | exFAT | `/persist` | All remaining space |

A 512 GB and a 2 TB USB drive therefore receive the same system partition sizes; `/persist` grows with the capacity of the selected device. The physical installer determines capacity from the target block device. The image builder takes an explicit image size (default 64 GiB), and its `/persist` partition fills the remainder of that image.

The 2 MiB BIOS boot partition supports GRUB on legacy BIOS with GPT. The FAT32 EFI partition supports UEFI removable-media boot. Secure Boot and non-x86_64 systems are not covered.

## Shared exFAT persistence

Cairn does not use the upstream impermanence module for `/persist`. exFAT cannot represent Unix ownership, permissions, symlinks, hard links, sockets, ACLs, or extended attributes. Instead, `persistentPaths` creates symlinks on the ephemeral Linux root and stores the backing directories as ordinary files/directories on `/persist`.

Cairn currently maps:

- `/home/sheogorath/Documents` to `/persist/Documents`
- `/home/sheogorath/.ssh` to `/persist/.ssh`
- `/home/sheogorath/.gnupg` to `/persist/.gnupg`
- `/home/sheogorath/.local/share/keyrings` to `/persist/.local/share/keyrings`

The exFAT mount uses synthetic owner/group and restrictive mount-wide masks for the Cairn user. These are a Linux convenience only: another operating system can read or modify the files, and the permissions are not a security boundary. Private keys stored there should be encrypted if cross-platform access is not fully trusted. Persisted directories should contain ordinary files and directories, not symlinks or Unix-specific objects. The activation script fails rather than deleting a source directory if its initial copy fails.

Other host state remains ephemeral on Cairn. In particular, NetworkManager and Bluetooth state are not persisted; reconnect or re-pair as necessary after a clean boot. Do not add service state blindly: audit the format and filesystem assumptions first.

## Build, install, and update

Run from the repository root on a NixOS system or installer environment with `nix`, `nixos-install`, `grub-install`, `sfdisk`, `losetup`, `partprobe`, `udevadm`, `wipefs`, `blockdev`, `lsblk`, `blkid`, `mkfs.vfat`, `mkfs.ext4`, `mkfs.exfat`, `mount`, `umount`, and `mountpoint` available.

Build an image (choose the virtual disk capacity explicitly):

```sh
sudo -E modules/hosts/cairn/image/build.sh --size 512G --output ./cairn.img
```

Install to a physical USB drive (destructive; formats the whole selected device):

```sh
sudo -E modules/hosts/cairn/image/install.sh --device /dev/sdX --yes
```

Update an existing Cairn drive without touching `/persist`:

```sh
sudo -E modules/hosts/cairn/image/update.sh --device /dev/sdX
```

The installer refuses mounted partitions and requires the explicit `--yes` flag. The updater verifies the partition labels and filesystem types, refuses mounted partitions, and mounts only `/nix` and `/boot`; it never mounts, formats, or writes to `/persist`.

## Validation status and caveats

The shell scripts are checked with `bash -n`. Nix evaluation, `nix flake check`, image creation, and real BIOS/UEFI boot tests must still be run against the repository's pinned NixOS toolchain. In particular, validate the `nixos-install`/GRUB behavior for the combined removable UEFI and legacy BIOS setup before relying on the drive for recovery. The activation-time persistence helper also needs a first-boot test with the actual exFAT driver and mount options.
