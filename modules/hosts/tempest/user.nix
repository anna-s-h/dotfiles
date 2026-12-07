# ══════════════════════════════════════════════════════════════════════
# User: solanum (tempest's main user)
# ══════════════════════════════════════════════════════════════════════
{...}:{
  flake.nixosModules.solanum = {...}: {
    users.users.solanum = {
      isNormalUser = true;
      # tempest replaces this with a hashed file on /persist (passwordFiles, see tempestConfiguration.nix)
      initialPassword = "password";

      # ── Groups ── CHANGED: added device groups
      extraGroups = [
        "wheel"
        "networkmanager"
        "video"   # GPU devices
        "render"  # /dev/dri/renderD*, /dev/kfd (ROCm/HIP) and /dev/accel (NPU); /models is group-writable
        "tss"     # TPM 2.0
        "audio"
        "input"   # kanata / keyd remapping
        "dialout" # serial consoles, microcontrollers
        "wireshark" # NEW: packet capture without root (peripherals feature)
      ];
    };
  };
}
