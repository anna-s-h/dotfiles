# ══════════════════════════════════════════════════════════════════════
# Persistence for tempest (/ and /home are a tmpfs; only these survive a reboot)
# CHANGED: this module existed but was never imported; tempest imports it now.
# CHANGED (old-build import): state for the newly imported apps and services.
# ══════════════════════════════════════════════════════════════════════
{...}:{
  flake.nixosModules.solanumPreservation = {...}: {
    preservation = {
      enable = true;
      preserveAt."/persist" = {

        # ── System state ──
        directories = [
          # LLM / NPU stack
          "/models"                                           # shared model store (FastFlowLM, GGUF files)
          { directory = "/var/lib/private"; mode = "0700"; }  # Ollama models (DynamicUser state)
          "/var/lib/fastflowlm"
          # NEW
          { directory = "/var/cache/tuigreet"; user = "greeter"; group = "greeter"; } # greetd: last user / session
          "/var/lib/waydroid"       # Android image and containers
        ];

        # ── solanum's home ──
        users.solanum = {

          files = [

          ];

          directories = [
            # ── Your folders ──
            "dotfiles" # this repo (also holds private/passwords, the pass store)
            "documents"
            "pictures"
            "downloads"
            "games"
            "keys"     # git SSH key (core.sshCommand)
            "videos"
            "music"    # NEW: local music (mpd itself reads the NAS)
            "models"                     # NEW: personal model files
            # ── Secrets ── NEW
            { directory = ".gnupg"; mode = "0700"; }   # pass keys
            ".config/keepassxc"
            # ── App state ──
            ".local/state/wireplumber"
            ".local/state/nvim"          # includes nvim's undo history (undodir default)
            ".local/state/yazi"
            ".local/state/undo"
            ".local/share/atuin"         # NEW: shell history (the only history, Q4)
            ".local/share/zoxide"        # NEW
            ".local/share/direnv"        # NEW: allowed .envrc files
            ".local/share/mpd"           # NEW: mpd database + playlists
            ".local/state/mpd"           # NEW: mpd queue / playback state
            ".local/share/Steam"         # NEW: Steam + games
            ".local/share/PrismLauncher" # NEW: Minecraft instances
            ".local/share/waydroid"      # NEW
            ".config/zen"                # NEW: Zen profile (bookmarks, logins, add-on data)
            ".config/obsidian"           # NEW: vault list, settings
            ".config/vesktop"            # NEW: Discord login
            ".config/qBittorrent"        # NEW
            ".local/share/qBittorrent"   # NEW: torrents in progress
            ".config/digikam"            # NEW
            ".local/share/digikam"       # NEW
            ".config/obs-studio"         # NEW: scenes, profiles
            ".config/r2modmanPlus-local" # NEW: mod profiles
            ".config/VSCodium"           # NEW
            ".local/share/godot"         # NEW: editor settings, export templates
            ".config/godot"              # NEW
            ".config/dolphin-emu"        # NEW
            ".local/share/dolphin-emu"   # NEW: saves
            ".config/Cemu"               # NEW
            ".local/share/Cemu"          # NEW: saves
            ".config/retroarch"          # NEW: saves, states, config
            ".cache/huggingface"         # NEW: vLLM / SGLang / torch model downloads
            ".cache/llama.cpp"           # NEW: llama.cpp -hf downloads
            ".cache/flm"                 # NEW: FastFlowLM per-user models
          ];

        };
      };
    };

    # ── Parent dirs owned by the user ── NEW
    # preservation creates missing parents as root; without these ~/.local, ~/.config
    # and ~/.cache would be root-owned and apps couldn't write next to the preserved folders.
    systemd.tmpfiles.settings.preservation = {
      "/home/solanum/.local".d = { user = "solanum"; group = "users"; mode = "0755"; };
      "/home/solanum/.local/state".d = { user = "solanum"; group = "users"; mode = "0755"; };
      "/home/solanum/.local/share".d = { user = "solanum"; group = "users"; mode = "0755"; };
      "/home/solanum/.config".d = { user = "solanum"; group = "users"; mode = "0755"; }; # NEW
      "/home/solanum/.cache".d = { user = "solanum"; group = "users"; mode = "0755"; };
    };
  };
}
