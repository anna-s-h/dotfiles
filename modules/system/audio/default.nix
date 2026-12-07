# CHANGED: moved from modules/features/desktop/audio.nix (voidarc layout, see docs/dendritic-references.md)
{...}:{
  flake.nixosModules.audio = {...}: {
    # ── State kept across reboots (tmpfs root) ── NEW: per-feature persistence
    persist.home.directories = [
      ".local/state/wireplumber"
    ];


    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      #jack.enable = true;
      #media-session.enable = true;
    };

  };
}
