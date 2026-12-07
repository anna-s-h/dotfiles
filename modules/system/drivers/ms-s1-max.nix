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
# BIOS: UMA frame buffer at its minimum (GPU memory comes from GTT instead),
# Secure Boot off (systemd-boot is unsigned), TPM (fTPM) on.
# Don't hard-code NIC names: a BIOS update renamed them (enp7s0 → enp97s0).
# ══════════════════════════════════════════════════════════════════════
{ inputs, ... }: {
  # NEW: input declared here (flake-file). Its own nixpkgs is kept on purpose:
  # following ours would lose its binary cache hits. features/llm uses it too.
  flake-file.inputs.nix-strix-halo.url = "github:hellas-ai/nix-strix-halo";
  flake.nixosModules.msS1Max = { config, lib, pkgs, ... }: {

    # ── nix-strix-halo ───────────────────────────────────────────────
    imports = [
      inputs.nix-strix-halo.nixosModules.default # overlay: MES firmware, amdtop, xrt… (nothing built unless used)
      inputs.nix-strix-halo.nixosModules.tuning  # 80 GB GTT (ttm.pages_limit), MES firmware, tuned accelerator profile
    ];

    # ── Kernel ───────────────────────────────────────────────────────
    # linuxPackages_latest comes from the bootloader feature (7.3 on 26.05)
    assertions = [{
      assertion = lib.versionAtLeast config.boot.kernelPackages.kernel.version "6.18";
      message = "MS-S1 MAX needs kernel 6.18+ (RTL8127 10GbE fix, gfx1151, amdxdna).";
    }];

    boot = {
      kernelModules = [ "amdxdna" ];       # NPU (autoloads too; listed so it's always there)
      kernelParams = [ "amd_pstate=active" ];
      # MT7925: stops the freezes after resume reported on AMD machines
      extraModprobeConfig = ''
        options mt7925e disable_aspm=1
      '';
    };

    # ── Firmware, CPU, GPU, Bluetooth ────────────────────────────────
    hardware = {
      enableRedistributableFirmware = true; # amdgpu, amdnpu, rtl_nic/rtl8127a, mediatek/mt7925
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
      hardware.bolt.enable = true; # USB4 / Thunderbolt device authorisation
      fwupd.enable = true;         # BIOS, NVMe and dock firmware updates (LVFS)
      fstrim.enable = true;
      smartd.enable = true;
      upower.enable = true;
      # NPU device /dev/accel/accel* for the render group (run `flm` / XRT as a user)
      udev.extraRules = ''
        SUBSYSTEM=="accel", KERNEL=="accel*", GROUP="render", MODE="0660"
      '';
    };

    zramSwap.enable = true;

    # ── Hardware tools and ROCm basics ───────────────────────────────
    environment = {
      # gfx1151 is native in ROCm 7+; this only helps older prebuilt tools, otherwise a no-op
      variables.HSA_OVERRIDE_GFX_VERSION = "11.5.1";
      systemPackages = with pkgs; [
        pciutils usbutils lm_sensors nvme-cli ethtool tpm2-tools
        amdgpu_top radeontop nvtopPackages.amd
        rocmPackages.rocminfo rocmPackages.rocm-smi clinfo vulkan-tools
      ];
    };
  };
}
