# ══════════════════════════════════════════════════════════════════════
# Feature: git — system-wide git settings (NEW, from the old solanum/gor configuration.nix)
# Your SSH key for git lives in ~/keys (kept across reboots on tempest).
# Name / e-mail are still unset, as before: `git config --global user.name ...`.
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  flake.nixosModules.git = { ... }: {
    # ── State kept across reboots (tmpfs root) ── NEW: per-feature persistence
    persist.home.directories = [
      "keys" # git SSH key (core.sshCommand)
    ];

    programs.git = {
      enable = true;
      config = {
        init.defaultBranch = "main";
        core.sshCommand = "ssh -i ~/keys/git-ssh";
      };
    };
  };
}
