{...}:{
  flake.nixosModules.solanumPreservation = {...}: {
    preservation = {
      enable = true;
      preserveAt."/persist" = {
        users.solanum = {

          files = [

          ];

          directories = [
            "dotfiles" # this repo
            "documents"
            "pictures"
            "downloads"
            "games"
            "keys"
            "videos"
            ".local/state/wireplumber"
            ".local/state/nvim"
            ".local/state/yazi"
            ".local/state/undo"
          ];

        };
      };
    };
  };
}
