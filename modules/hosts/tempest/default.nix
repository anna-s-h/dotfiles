# ══════════════════════════════════════════════════════════════════════
# Host: tempest
# Tempest is the most powerful desktop I have owned. It is the my main workstation and the flagship of this fleet.
# Hardware: Minisforum MS-S1 MAX (modules/system/drivers/ms-s1-max.nix)
# ══════════════════════════════════════════════════════════════════════
{ self, inputs, ... }: {
  flake.nixosConfigurations.tempest = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      # ── This machine ──
      tempestConfiguration  # CHANGED: was tempestHostConfig; split by concern (hosts/tempest/*.nix)
      passwordFiles         # NEW: password hashes on /persist + set-password + switch check
      tempestDisks          # CHANGED: now imports disko itself
      # ── Hardware ──
      msS1Max               # NEW: MS-S1 MAX support (replaces the bare nix-strix-halo import)
      llm                   # NEW: every NPU / LLM runtime
      hugePage
      btd700                # NEW: Sennheiser BTD 700 dongle → HDB 630 (auto-connect, `btd700`)
      keyboard              # NEW: kanata / keyd for your Corne v4, Dell keyboard, Razer mouse
      peripherals           # NEW: QMK / VIA / Vial, antimicrox, wireshark
      # ── tmpfs root ──
      preservation          # CHANGED: no longer pulled in by core; persistence is now listed per feature (persist.*)
      # ── Desktop and user ──
      desktop               # CHANGED: now the full shared desktop (greetd, theme, zen, quickshell...)
      solanum
      zsh
      # ── Imported from the old build (MIGRATION.md, decisions Q2-Q10) ── NEW
      passwords             # pass + KeePassXC
      desktopApps           # obsidian, digikam, media, chat, desktop tools
      creative              # gimp, krita, inkscape, aseprite, blender, blockbench, material-maker
      gameDev               # godot, ldtk, vscodium
      gaming                # steam + mod managers + Minecraft
      emulation             # dolphin, cemu, retroarch, waydroid
      music                 # mpd + mpd-mpris + rmpc (library on the NAS)
      nas                   # the old NAS mounts (see system.nix)
    ];
  };
}
