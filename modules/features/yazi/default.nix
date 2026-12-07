# ══════════════════════════════════════════════════════════════════════
# Feature: yazi — terminal file manager (NEW, backlog "yazi")
# Opened by SUPER+E in Hyprland. File-type previews need the extra tools below.
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  flake.nixosModules.yazi = { pkgs, ... }: {
    # ── State kept across reboots (tmpfs root) ── NEW: per-feature persistence
    persist.home.directories = [
      ".local/state/yazi"
    ];

    programs.yazi.enable = true;

    # ── Preview helpers ──
    environment.systemPackages = with pkgs; [
      ffmpegthumbnailer # video thumbnails
      poppler-utils     # PDF previews
      imagemagick       # images
      p7zip             # archives
      jq                # JSON
      fd ripgrep fzf    # search
      zoxide            # jump to recent directories
    ];
  };
}
