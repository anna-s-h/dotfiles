{ inputs, moduleWithSystem, ... }: {

  # ── Wrapped zsh package ────────────────────────────────────────────
  flake.wrappers.zsh = moduleWithSystem ({ ... }: { pkgs, ... }:
    let
      getExe = pkgs.lib.getExe;
      eza = "${getExe pkgs.eza} --icons=auto --group-directories-first";
    in {

      imports = [ inputs.wrappers.lib.wrapperModules.zsh ];

      # ── Aliases ──
      zshAliases = {
        cat = getExe pkgs.bat;
        # NEW
        ls = eza;
        ll = "${eza} -l --git";
        la = "${eza} -la --git";
        tree = "${eza} --tree";
        grep = "grep --color=auto";
        # NEW: from the old build's terminal.nix
        egrep = "grep -E --color=auto";   # old: egrep (deprecated by GNU grep)
        fgrep = "grep -F --color=auto";   # old: fgrep
        mount = "mount | column -t";
        top = getExe pkgs.btop;
        gs = "git fetch; git status";
      };

      zshrc.content = ''
        # Prompt
        source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
        '' + builtins.readFile ./p10k.zsh + ''

        # History
        unset HISTFILE
        HISTSIZE=1000
        SAVEHIST=0
        setopt HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS
        eval "$(${getExe pkgs.atuin} init zsh)"

        # Completion
        fpath=(${pkgs.zsh-completions}/share/zsh/site-functions $fpath)
        autoload -Uz compinit
        mkdir -p "''${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
        compinit -d "''${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
        zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'   # case-insensitive
        zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"
        source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh  # fuzzy completion menu (after compinit)
        source ${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions/zsh-autosuggestions.zsh
        source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
        
        # Automatic Devshell loading
        eval "$(${getExe pkgs.direnv} hook zsh)"

        # Yazi helper
        # TODO: move this to the yazi feature
        function f() {
          local tmp="$(mktemp -t "yazi-cwd.XXXXX")"
          command yazi "$@" --cwd-file="$tmp"
          if cwd="$(<"$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
            builtin cd -- "$cwd"
          fi
          rm -f -- "$tmp"
        }

      '';
    });

  flake.nixosModules.zsh = moduleWithSystem ({ self', ... }: { lib, pkgs, ... }: {
    persist.users.directories = [
      ".atuin"
      ".local/share/atuin"
    ];

    programs.zsh.enable = true; # Pehaps the below works without this? Does this create a conflicting installation? 
    users.defaultUserShell = self'.packages.zsh;
    # CHANGED 2026-12-07 (foot opened zsh's first-run wizard, no settings): NixOS writes
    # the login shell as /run/current-system/sw/bin/zsh, and programs.zsh puts the PLAIN
    # zsh there. hiPrio makes that path the wrapped zsh (ZDOTDIR = the config above).

    # direnv with nix-direnv (`use flake` in .envrc), backlog "direnv"
    programs.direnv.enable = true;

    environment.systemPackages = with pkgs; [
      (lib.hiPrio self'.packages.zsh)
      atuin eza bat fastfetch fzf
    ];
  });
}
