# ══════════════════════════════════════════════════════════════════════
# System: persist — options every feature uses to list its own state
# NEW (2026-12-06, per-feature persistence as in megadots): a feature says what must
# survive a reboot next to the thing that creates it, e.g. in features/zen:
#   persist.home.directories = [ ".config/zen" ];
# Imported by core, so the options exist on every host. They only take effect on hosts
# that also import `preservation` (tmpfs root); elsewhere they are ignored.
# Entries use preservation's format: a path, or { directory = …; mode = …; user = …; }.
# ══════════════════════════════════════════════════════════════════════
{ ... }: {
  flake.nixosModules.persist = { lib, ... }:
    let
      inherit (lib) mkOption types;
      entries = description: mkOption {
        type = types.listOf (types.either types.str types.attrs);
        default = [ ];
        inherit description;
      };
    in {
      options.persist = {
        root = mkOption {
          type = types.str;
          default = "/persist";
          description = "Where persisted state lives (a real filesystem).";
        };
        user = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "The user whose home gets persist.home.* (set by the host).";
        };
        directories = entries "System directories to keep (absolute paths).";
        files = entries "System files to keep (absolute paths).";
        home = {
          directories = entries "Directories in the user's home to keep (relative to $HOME).";
          files = entries "Files in the user's home to keep (relative to $HOME).";
        };
      };
    };
}
