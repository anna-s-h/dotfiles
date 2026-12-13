# ══════════════════════════════════════════════════════════════════════
# Feature: msS1Max — Minisforum MS-S1 MAX hardware (NEW)
# CHANGED: moved from modules/features/ms-s1-max/default.nix (voidarc layout, see docs/dendritic-references.md)
#   Ryzen AI Max+ 395 (Strix Halo) · Radeon 8060S (gfx1151) · XDNA2 NPU
#   2x RTL8127 10GbE · MT7925 WiFi 7 / BT 5.4 · 2x USB4 + 2x USB4 v2 (Barlow Ridge)
#   2x M.2 NVMe (x4 + x1) · PCIe x16 slot (x4 electrical) · fTPM 2.0
# Import `msS1Max` in any host that runs on one; add `llm` for the AI runtimes.
#
# Every device uses an in-tree driver on kernel 6.18+ (no out-of-tree modules):
#   GPU amdgpu · NPU amdxdna · 10GbE r8169 (6.16+, shutdown/suspend fix in 6.18)
#   WiFi mt7925e · BT btusb+btmtk · USB4 thunderbolt · NVMe nvme · TPM tpm_crb
# Left out on purpose: nix-strix-halo's ec-su-axb35 fan driver (made for the Sixunited
# AXB35 board, not this one: set fan curves in the BIOS) and its ryzenadj power limits.
#
# GPU memory (CHANGED 2026-12-07, "dynamic RAM not working for gaming"): the GPU takes
# RAM on demand (GTT) up to msS1Max.gpuMemoryGiB. Set here, not by nix-strix-halo's
# tuning module any more: it set only ttm.pages_limit, and without a matching
# ttm.page_pool_size the larger limit was not applied reliably. Check with `gpu-mem`.
# BIOS: UMA frame buffer at its minimum (GPU memory comes from GTT instead),
# Secure Boot off (systemd-boot is unsigned), TPM (fTPM) on.
# Don't hard-code NIC names: a BIOS update renamed them (enp7s0 → enp97s0).
# Platform tuning (CHANGED 2026-12-07): zram-tuned VM sysctls, BBR + fq on the 10GbE,
# watchdogs off (fewer interrupts/jitter on a desktop), tuned accelerator-performance.
# USB-C displays (CHANGED 2026-12-12, "make the USB-C to DisplayPort outputs work"):
# all four USB4 ports carry DisplayPort (alt mode, or a DP tunnel through a USB4 dock).
# A USB-C → HDMI adapter (e.g. MOKiN MOUC0555) is DP alt mode plus a DP→HDMI chip in
# the plug, so it shows up as DP-n in Hyprland, never HDMI-A-n. The Type-C drivers
# (ucsi_acpi + typec_displayport) are loaded early so alt mode is entered at hotplug;
# `usbc-display` shows ports, alt modes, outputs and kernel errors; `usbc-display
# --reprobe` makes amdgpu look at every DP output again (adapter plugged in, no picture).
# ══════════════════════════════════════════════════════════════════════
{ inputs, ... }: {
  # NEW: input declared here (flake-file). Its own nixpkgs is kept on purpose:
  # following ours would lose its binary cache hits. features/llm uses it too.
  flake.nixosModules.msS1Max = { config, lib, pkgs, ... }:
    let
      gttPages = toString (config.msS1Max.gpuMemoryGiB * 262144); # 4 KiB pages per GiB

      # `gpu-mem`: what the kernel and Vulkan actually give the GPU
      gpu-mem = pkgs.writeShellApplication {
        name = "gpu-mem";
        runtimeInputs = with pkgs; [ coreutils gawk gnugrep vulkan-tools ];
        text = ''
          gib() { awk '{ printf "%.1f GiB", $1 / 1073741824 }'; }
          echo "kernel cmdline:"
          tr ' ' '\n' </proc/cmdline | grep -E '^(ttm|amdgpu)\.' | sed 's/^/  /' || echo "  (no ttm/amdgpu options)"
          echo "ttm module now:"
          for p in pages_limit page_pool_size; do
            v=$(cat "/sys/module/ttm/parameters/$p" 2>/dev/null || echo "?")
            echo "  $p = $v pages ($(echo "$v" | awk '{ printf "%.1f GiB", $1 * 4096 / 1073741824 }'))"
          done
          for d in /sys/class/drm/card*/device; do
            [ -r "$d/mem_info_gtt_total" ] || continue
            echo "amdgpu ($d):"
            echo "  VRAM (BIOS carve-out): $(gib <"$d/mem_info_vram_total"), used $(gib <"$d/mem_info_vram_used")"
            echo "  GTT  (shared RAM):     $(gib <"$d/mem_info_gtt_total"), used $(gib <"$d/mem_info_gtt_used")"
          done
          echo "Vulkan heaps (what games see):"
          # first GPU only; device-local heaps are what a game counts as "VRAM"
          heaps=$(vulkaninfo 2>/dev/null | awk '/memoryHeaps:/{on=1} /memoryTypes:/{exit} on && /memoryHeaps\[|size *=|DEVICE_LOCAL/' | sed 's/^[[:space:]]*/  /' || true)
          echo "''${heaps:-  (vulkaninfo found no GPU)}"
        '';
      };

      # `usbc-display`: USB-C ports, their alt modes, DRM outputs, USB4 devices, kernel errors
      usbc-display = pkgs.writeShellApplication {
        name = "usbc-display";
        runtimeInputs = with pkgs; [ coreutils gnugrep bolt systemd ];
        text = ''
          if [ "''${1:-}" = "--reprobe" ]; then
            echo "re-probing DP outputs (needs sudo)…"
            for st in /sys/class/drm/card*-DP-*/status; do
              [ -e "$st" ] || continue
              echo detect | sudo tee "$st" >/dev/null || true
            done
            sleep 1
          fi

          echo "USB-C ports:"
          found=0
          for p in /sys/class/typec/port*; do
            n=''${p##*/}
            case "$n" in port[0-9]|port[0-9][0-9]) ;; *) continue ;; esac
            found=1
            partner="/sys/class/typec/$n-partner"
            if [ ! -d "$partner" ]; then
              echo "  $n: empty"
              continue
            fi
            modes=""
            for a in "$partner/$n-partner".*; do
              [ -r "$a/svid" ] || continue
              case "$(cat "$a/svid")" in
                ff01) m="DisplayPort" ;;
                8087) m="Thunderbolt" ;;
                *)    m="svid $(cat "$a/svid")" ;;
              esac
              modes="$modes $m(active=$(cat "$a/active" 2>/dev/null || echo "?"))"
            done
            echo "  $n: device plugged in,''${modes:- no alt modes offered}"
          done
          [ "$found" = 1 ] || echo "  none in /sys/class/typec (is ucsi_acpi loaded? lsmod | grep ucsi)"

          echo "Display outputs (amdgpu):"
          for c in /sys/class/drm/card*-*; do
            [ -r "$c/status" ] || continue
            name=''${c##*/}
            name=''${name#card*-}
            mode=$(head -n1 "$c/modes" 2>/dev/null || true)
            echo "  $name: $(cat "$c/status")''${mode:+ ($mode)}"
          done

          echo "USB4 / Thunderbolt devices:"
          boltctl list 2>/dev/null | sed 's/^/  /' || echo "  (boltd not running)"

          echo "Kernel messages this boot (alt mode, Type-C, DP, USB4):"
          journalctl -k -b --no-pager 2>/dev/null \
            | grep -iE 'alt ?mode|typec|ucsi|displayport|tunnel|amdgpu.*(dp|link|hpd)' \
            | tail -n 20 | sed 's/^/  /' \
            || echo "  (none found; run with sudo to see all)"
        '';
      };
    in {
    # ── nix-strix-halo ───────────────────────────────────────────────
    # CHANGED 2026-12-07: its `tuning` module is no longer imported (it hard-set an
    # 80 GB ttm.pages_limit without page_pool_size); the parts we want are in config.
    imports = [
      inputs.nix-strix-halo.nixosModules.default # overlay: MES firmware, amdtop, xrt… (nothing built unless used)
    ];

    options.msS1Max.gpuMemoryGiB = lib.mkOption {
      type = lib.types.ints.between 8 120;
      default = 80; # 128 GB machine: 48 GB always left for the OS and apps
      description = ''
        Most RAM the GPU may take on demand (GTT), in GiB. The rest stays for the OS and
        apps. Games and LLMs both draw from it; it is only used while something needs it.
      '';
    };

    config = {

    # ── Kernel ───────────────────────────────────────────────────────
    # linuxPackages_latest comes from the bootloader feature (7.3 on 26.05)
    assertions = [{
      assertion = lib.versionAtLeast config.boot.kernelPackages.kernel.version "6.18";
      message = "MS-S1 MAX needs kernel 6.18+ (RTL8127 10GbE fix, gfx1151, amdxdna).";
    }];

    boot = {
      kernelParams = [
        "amd_pstate=active"
        "iommu=pt"                          # (was from nix-strix-halo tuning)
        # GPU memory on demand: both values, or the limit is not applied reliably
        "ttm.pages_limit=${gttPages}"
        "ttm.page_pool_size=${gttPages}"
        "nowatchdog"                        # no soft-lockup/NMI watchdog timers on a desktop
        "pcie_port_pm=off"
      ];
      # NPU (autoloads too) · BBR · USB-C: UCSI port manager + DisplayPort alt mode
      kernelModules = [ "amdxdna" "tcp_bbr" "ucsi_acpi" "typec_displayport" ];
      kernel.sysctl = {
        # swap goes to zram (RAM, compressed): swap early, no read-ahead
        "vm.swappiness" = 180;
        "vm.page-cluster" = 0;
        "vm.watermark_boost_factor" = 0;
        "vm.watermark_scale_factor" = 125;
        "kernel.nmi_watchdog" = 0;
        # 10GbE + Wi-Fi 7: BBR congestion control with fair queueing
        "net.core.default_qdisc" = "fq";
        "net.ipv4.tcp_congestion_control" = "bbr";
      };
      tmp.useTmpfs = true;                  # (was from nix-strix-halo tuning)
      # MT7925: stops the freezes after resume reported on AMD machines
      extraModprobeConfig = ''
        options mt7925e disable_aspm=1
      '';
    };

    # ── Firmware, CPU, GPU, Bluetooth ────────────────────────────────
    hardware = {
      enableRedistributableFirmware = true; # amdgpu, amdnpu, rtl_nic/rtl8127a, mediatek/mt7925
      firmware = [ pkgs.strix-halo-mes-firmware ]; # newer MES (was from nix-strix-halo tuning)
      cpu.amd.updateMicrocode = true;
      amdgpu = {
        initrd.enable = true; # early KMS: right resolution from the first frame
        opencl.enable = true; # ROCm OpenCL runtime
      };
      graphics = {
        enable = true;
        enable32Bit = true;
      };
      bluetooth = {
        enable = true;
        powerOnBoot = true;
      };
    };

    # ── TPM 2.0 (fTPM) ─ answer 2026-12-06: TPM support, no disk encryption ─
    # Usable for keys, ssh-agent (PKCS#11), systemd-creds; members of "tss" can use it.
    security.tpm2 = {
      enable = true;
      pkcs11.enable = true;
      tctiEnvironment.enable = true;
    };

    # ── Platform services ────────────────────────────────────────────
    services = {
      hardware.bolt.enable = true; # USB4 / Thunderbolt device authorisation (docks: `boltctl enroll`)
      fwupd.enable = true;         # BIOS, NVMe and dock firmware updates (LVFS)
      # (was from nix-strix-halo tuning) tuned with the accelerator-performance profile
      tuned.enable = true;
      fstrim.enable = true;
      smartd.enable = true;
      upower.enable = true;
      # NPU device /dev/accel/accel* for the render group (run `flm` / XRT as a user)
      udev.extraRules = ''
        SUBSYSTEM=="accel", KERNEL=="accel*", GROUP="render", MODE="0660"
      '';
    };

    zramSwap.enable = true;

    # ── USB-C display test boot entry ── NEW 2026-12-12 (temporary, USB-C → HDMI debugging)
    # Extra boot menu entry "usbc-test": the same system, but the thunderbolt driver
    # does not reset the USB4 host routers at probe (host_reset=0), so whatever the
    # firmware set up on the USB-C ports (DP alt mode) is kept. Remove once settled.
    specialisation.usbc-test.configuration = {
      system.nixos.tags = [ "usbc-test" ];
      boot.kernelParams = [ "thunderbolt.host_reset=0" ];
    };

    # ── Hardware tools and ROCm basics ───────────────────────────────
    environment = {
      # gfx1151 is native in ROCm 7+; this only helps older prebuilt tools, otherwise a no-op
      variables.HSA_OVERRIDE_GFX_VERSION = "11.5.1";
      systemPackages = with pkgs; [
        pciutils usbutils lm_sensors nvme-cli ethtool tpm2-tools
        amdgpu_top radeontop nvtopPackages.amd
        rocmPackages.rocminfo rocmPackages.rocm-smi clinfo vulkan-tools
        gpu-mem usbc-display
      ];
    };

    systemd.services.tuned-set-profile = {
      description = "Set TuneD profile";
      after = [ "tuned.service" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.tuned}/bin/tuned-adm profile accelerator-performance";
      };
    };
    };
  };
}
