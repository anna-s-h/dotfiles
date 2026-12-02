#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$SCRIPT_DIR/common.sh"

usage() { echo "Usage: sudo -E $0 [--size 512G] [--output ./cairn.img]"; }
SIZE=64G
OUTPUT=./cairn.img
while (($#)); do
  case "$1" in
    --size) SIZE=${2:?missing size}; shift 2 ;;
    --output) OUTPUT=${2:?missing output path}; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done
require_root
require_tools
mkdir -p "$(dirname "$OUTPUT")"
[[ ! -e $OUTPUT ]] || { echo "Refusing to overwrite existing image: $OUTPUT" >&2; exit 1; }
SYSTEM=$(build_system)
truncate -s "$SIZE" "$OUTPUT"
LOOP=$(losetup --find --show --partscan "$OUTPUT")
ROOT=$(mktemp -d)
cleanup() {
  unmount_tree "$ROOT"
  rmdir "$ROOT" 2>/dev/null || true
  losetup -d "$LOOP" 2>/dev/null || true
}
trap cleanup EXIT
format_and_partition_disk "$LOOP"
assert_cairn_layout "$LOOP"
mount_cairn_system "$LOOP" "$ROOT" no
install_system_to_mounted_root "$ROOT" "$SYSTEM" "$LOOP"
echo "Built Cairn image: $OUTPUT"
echo "CAIRN_PERSIST is exFAT and consumes all remaining image capacity."
