
# Central package selection:
# - stable by default
# - unstable.packages selects unstable versions by package attribute name
# - unfree.packages controls permission independently of channel
# - every flake.wrappers package replaces its ordinary pkgs attribute
#
# Wrapper definitions receive pkgs-wrapper-base for their own underlying
# package. Their other dependencies use the final pkgs set.

{ config, inputs, lib, self, ... }:

let
  unfreePackages = config.unfree.packages;
  unstablePackages = config.unstable.packages;

  predicate = pkg:
    builtins.elem (lib.getName pkg) unfreePackages;

  # The package set used as the basis for wrappers.
  # It has stable/unstable selection, but no wrapper replacements.
  baseOverlay = system:
    final: prev:
    let
      unstablePkgs = import inputs.nixpkgs-unstable {
        inherit system;
        config.allowUnfreePredicate = predicate;
      };
    in
    lib.genAttrs unstablePackages (name: unstablePkgs.${name});

  # All declared wrappers are automatically exposed under their normal
  # package names. This overlay is applied after the unstable selection.
  finalOverlay = system:
    final: prev:
    (baseOverlay system final prev)
    // lib.genAttrs
      (builtins.attrNames config.flake.wrappers)
      (name: self.packages.${system}.${name});

  mkPkgs = system: overlays:
    import inputs.nixpkgs {
      inherit system overlays;
      config.allowUnfreePredicate = predicate;
    };

in
{
  options.unfree.packages = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = ''
      Unfree package names (lib.getName) allowed anywhere in this flake.
    '';
  };

  options.unstable.packages = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = ''
      Package attribute names to take from nixpkgs-unstable instead of stable.
    '';
  };

  config = {
    # Package sets used by flake-parts.
    perSystem = { system, ... }: let
      pkgsBase = mkPkgs system [ (baseOverlay system) ];
    in {
      # Internal exception: wrapper definitions use this only to select
      # their own underlying package.
      wrappers.pkgs = pkgsBase;
      _module.args.pkgs-base = pkgsBase;

      # The normal package set: unstable selections plus wrapper replacements.
      _module.args.pkgs =
        mkPkgs system [ (finalOverlay system) ];
    };

    # The same package resolution applies to NixOS.
    flake.overlays.default = final: prev:
      finalOverlay final.stdenv.hostPlatform.system final prev;

    flake.nixosModules.packageConfig = {
      nixpkgs.config.allowUnfreePredicate = predicate;
      nixpkgs.overlays = [ self.overlays.default ];
    };
  };
}
