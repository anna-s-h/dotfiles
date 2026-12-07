# ══════════════════════════════════════════════════════════════════════
# tempest: identity, users' passwords, nh
# CHANGED: was system.nix / tempestHostConfig. Split by concern (Bad3r, vix): every
# file in this folder adds to the same module `tempestConfiguration` (flake-parts merges
# same-named modules): monitors.nix, nas.nix, music.nix, persist.nix.
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  flake.nixosModules.tempestConfiguration = { pkgs, ... }: {
    imports = [
      ./_hardware-configuration.nix
      # regenerate on the machine with:
      # nixos-generate-config --no-filesystems --show-hardware-config > _hardware-configuration.nix
    ];

    # ── Identity ──
    networking.hostName = "tempest";
    time.timeZone = "America/New_York";
    system.stateVersion = "26.05";
    fileSystems."/nix".neededForBoot = true;

    environment.systemPackages = with pkgs; [ git ];

    # ── Users' passwords ── CHANGED: module passwordFiles (system/preservation/password-files.nix)
    # Hashes live in /persist/passwords/<user>. Make them with `set-password <user>`
    # (installer: `nix run .#set-password -- <user> /mnt`). A switch is refused while one is missing.
    passwordFiles.users = [ "solanum" "sheogorath" ];

    # ── nh: where this repo lives ── NEW (nh itself is in core)
    programs.nh.flake = "/home/solanum/dotfiles";
  };
}
