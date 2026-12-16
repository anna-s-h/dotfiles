{ inputs, moduleWithSystem, ... }: {
  flake.wrappers.yazi = moduleWithSystem ({ ... }: { pkgs, ... }: let
    yazi-plugins = pkgs.fetchFromGitHub {
      owner = "yazi-rs";
      repo = "plugins";
      rev = "864a021";
      hash = "sha256-m3709h7/AHJAtoJ3ebDA40c77D+5dCycpecprjVqj/k=";
    };
  in {
    imports = [
      inputs.wrappers.lib.wrapperModules.yazi
    ];

    # yazi.toml
    settings.yazi = {
      mgr.show_hidden = true;
    };

    # keymap.toml
    settings.keymap.mgr.prepend_keymap = [
      {
        on = "T";
        run = "plugin toggle-pane max-preview";
        desc = "Maximize or restore the preview pane";
      }
      {
        on = [ "c" "r" ];
        run = "shell 'ripdrag \"$0\"'";
        desc = "Drag the hovered file";
      }
      {
        on = "q";
        run = "quit --no-cwd-file";
        desc = "Quit without changing directory";
      }
      {
        on = "Q";
        run = "quit";
        desc = "Quit and change directory";
      }
    ];

    plugins = {
      toggle-pane = "${yazi-plugins}/toggle-pane.yazi";
    };

    initLua = ''
      require("session"):setup {
        sync_yanked = true,
      }
    '';
  });
  flake.nixosModules.yazi = moduleWithSystem ({ self', ... }: { pkgs, ... }: {
    persist.users.directories = [
      ".local/state/yazi"
    ];
 
    # preview helpers 
    environment.systemPackages = with pkgs; [
      self'.packages.yazi
      ffmpegthumbnailer # video thumbnails
      poppler-utils     # PDF previews
      imagemagick       # images
      p7zip             # archives
      jq                # JSON
      fd ripgrep fzf    # search
      zoxide            # jump to recent directories
    ];
  });
}

