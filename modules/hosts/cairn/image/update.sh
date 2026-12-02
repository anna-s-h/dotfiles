#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$SCRIPT_DIR/common.sh"

usage() { echo "Usage: sudo -E $0 --device /dev/sdX"; }
DEVICE=
while (($#)); do
  case "$1" in
    --device) DEVICE=${2:?missing device}; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done
require_root
require_tools
[[ -b ${DEVICE:-} ]] || { usage >&2; exit 2; }
assert_unmounted "$DEVICE"
assert_cairn_layout "$DEVICE"
SYSTEM=$(build_system)
ROOT=$(mktemp -d)
cleanup() { unmount_tree "$ROOT"; rmdir "$ROOT" 2>/dev/null || true; }
trap cleanup EXIT
mount_cairn_system "$DEVICE" "$ROOT" no
install_system_to_mounted_root "$ROOT" "$SYSTEM" "$DEVICE"
echo "Cairn updated on $DEVICE. The exFAT CAIRN_PERSIST partition was not mounted or modified."
