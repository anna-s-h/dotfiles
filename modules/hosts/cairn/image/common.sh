#!/usr/bin/env bash
set -euo pipefail

CAIRN_BIOS_LABEL=CAIRN_BIOS
CAIRN_EFI_LABEL=CAIRN_EFI
CAIRN_NIX_LABEL=CAIRN_NIX
CAIRN_PERSIST_LABEL=CAIRN_PERSIST

require_root() {
  if [[ ${EUID} -ne 0 ]]; then
    echo "Run this command as root (for example, sudo -E)." >&2
    exit 1
  fi
}

require_tools() {
  local tool
  for tool in nix sfdisk losetup partprobe udevadm wipefs blockdev mkfs.vfat mkfs.ext4 mkfs.exfat mount umount mountpoint lsblk blkid nixos-install grub-install; do
    command -v "$tool" >/dev/null 2>&1 || {
      echo "Missing required tool: $tool" >&2
      exit 1
    }
  done
}

build_system() {
  local out
  out=$(nix build .#nixosConfigurations.cairn.config.system.build.toplevel --no-link --print-out-paths)
  printf '%s\n' "$out" | tail -n1
}

partition_for_label() {
  local disk=$1 wanted=$2
  lsblk -nrpo NAME,PARTLABEL "$disk" | awk -v wanted="$wanted" '$2 == wanted { print $1; found=1 } END { if (!found) exit 1 }'
}

assert_unmounted() {
  local disk=$1
  if lsblk -nrpo MOUNTPOINT "$disk" | grep -q '[^[:space:]]'; then
    echo "Refusing to operate on $disk: one or more partitions are mounted." >&2
    lsblk -o NAME,SIZE,FSTYPE,LABEL,PARTLABEL,MOUNTPOINT "$disk" >&2
    exit 1
  fi
}

assert_cairn_layout() {
  local disk=$1 label part expected_type
  for label in "$CAIRN_BIOS_LABEL" "$CAIRN_EFI_LABEL" "$CAIRN_NIX_LABEL" "$CAIRN_PERSIST_LABEL"; do
    partition_for_label "$disk" "$label" >/dev/null || {
      echo "Expected partition label '$label' not found on $disk." >&2
      exit 1
    }
  done
  for label in "$CAIRN_EFI_LABEL" "$CAIRN_NIX_LABEL" "$CAIRN_PERSIST_LABEL"; do
    part=$(partition_for_label "$disk" "$label")
    case "$label" in
      "$CAIRN_EFI_LABEL") expected_type=vfat ;;
      "$CAIRN_NIX_LABEL") expected_type=ext4 ;;
      "$CAIRN_PERSIST_LABEL") expected_type=exfat ;;
    esac
    [[ $(blkid -s TYPE -o value "$part") == "$expected_type" ]] || {
      echo "$part ($label) is not formatted as $expected_type." >&2
      exit 1
    }
    [[ $(blkid -s LABEL -o value "$part") == "$label" ]] || {
      echo "$part has an unexpected filesystem label." >&2
      exit 1
    }
  done
}

mount_cairn_system() {
  local disk=$1 root=$2 include_persist=${3:-no}
  mkdir -p "$root/nix" "$root/boot"
  mount "$(partition_for_label "$disk" "$CAIRN_NIX_LABEL")" "$root/nix"
  mount "$(partition_for_label "$disk" "$CAIRN_EFI_LABEL")" "$root/boot"
  if [[ $include_persist == yes ]]; then
    mkdir -p "$root/persist"
    mount -o uid=1000,gid=100,fmask=0177,dmask=0077 "$(partition_for_label "$disk" "$CAIRN_PERSIST_LABEL")" "$root/persist"
  fi
}

unmount_tree() {
  local root=$1
  mountpoint -q "$root/persist" && umount "$root/persist" || true
  mountpoint -q "$root/boot" && umount "$root/boot" || true
  mountpoint -q "$root/nix" && umount "$root/nix" || true
}

install_system_to_mounted_root() {
  local root=$1 system=$2 disk=$3
  nixos-install --root "$root" --system "$system" --no-root-passwd
  # UEFI removable-media GRUB is configured by the NixOS module. Install the
  # BIOS target too; the GPT BIOS boot partition is intentionally unformatted.
  grub-install --target=i386-pc --boot-directory="$root/boot" "$disk"
}

format_and_partition_disk() {
  local disk=$1
  [[ -b $disk ]] || { echo "Not a block device: $disk" >&2; exit 1; }
  local bytes
  bytes=$(blockdev --getsize64 "$disk")
  # 2 MiB BIOS + 512 MiB EFI + 32 GiB Nix + alignment/headroom.
  (( bytes >= 35000000000 )) || {
    echo "Device is too small for Cairn's fixed system partitions: $disk" >&2
    exit 1
  }
  wipefs -a "$disk"
  sfdisk "$disk" <<PARTITIONS
label: gpt
unit: sectors
first-lba: 2048

start=2048, size=4096, type=21686148-6449-6e6f-744e-656564454649, name="$CAIRN_BIOS_LABEL"
size=1048576, type=uefi, name="$CAIRN_EFI_LABEL"
size=67108864, type=linux, name="$CAIRN_NIX_LABEL"
type=linux, name="$CAIRN_PERSIST_LABEL"
PARTITIONS
  partprobe "$disk"
  udevadm settle

  local efi nix persist
  efi=$(partition_for_label "$disk" "$CAIRN_EFI_LABEL")
  nix=$(partition_for_label "$disk" "$CAIRN_NIX_LABEL")
  persist=$(partition_for_label "$disk" "$CAIRN_PERSIST_LABEL")
  mkfs.vfat -F 32 -n "$CAIRN_EFI_LABEL" "$efi"
  mkfs.ext4 -F -L "$CAIRN_NIX_LABEL" "$nix"
  mkfs.exfat -L "$CAIRN_PERSIST_LABEL" "$persist"
}
