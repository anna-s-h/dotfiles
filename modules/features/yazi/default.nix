{ ... }: {
  flake.nixosModules.yazi = { pkgs, ... }: let
    yazi-plugins = pkgs.fetchFromGitHub {
      owner = "yazi-rs";
      repo = "plugins";
      rev = "864a021";
      hash = "sha256-m3709h7/AHJAtoJ3ebDA40c77D+5dCycpecprjVqj/k=";
    };
  in {
    persist.users.directories = [
      ".local/state/yazi"
    ];

    programs.yazi = {
      enable = true;
      # TODO: restore the options that were once handled by home-manager
      #enableZshIntegration = true;
      #shellWrapperName = "f";

      #settings = {
      #  manager = {
      #    show_hidden = true;
      #    #ignorecase = true;
      #  };
      #};

      plugins = {
        #toggle-pane = "${inputs.yazi-plugins}/toggle-pane.yazi";
        toggle-pane = "${yazi-plugins}/toggle-pane.yazi";
      };

      #initLua = ''
        #require("session"):setup {
          #sync_yanked = true,
        #}
      #'';

      # TODO: restore - this says it's not an option?
      #keymap = {
      #  manager.prepend_keymap = [ 
      #  {
      #    on = "T";
      #    run = "plugin toggle-pane max-preview";
      #    desc = "Maximize or restore the preview pane";
      #  }
      #  {
      #    on = ["c" "r"];
      #    run = "shell '${pkgs.ripdrag} $0'";
      #    desc = "Drag the hovered file";
      #  }
      #  ];
      #};

    };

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
