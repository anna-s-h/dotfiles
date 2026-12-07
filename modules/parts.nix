# ══════════════════════════════════════════════════════════════════════
# Flake-parts setup: imported flake modules and the systems we build for
# ══════════════════════════════════════════════════════════════════════
{ inputs, ... }: {

  # ── Flake modules ──────────────────────────────────────────────────
  # nix-wrapper-modules: adds flake.wrappers.<name>, exposed as packages.<system>.<name>
  imports = [
    inputs.wrappers.flakeModules.wrappers
  ];

  # ── Systems ────────────────────────────────────────────────────────
  config = {
    # CHANGED: Linux only. The Hyprland wrapper and the screenshot tool can't build
    # on Darwin, which made `nix flake check` fail there.
    systems = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
