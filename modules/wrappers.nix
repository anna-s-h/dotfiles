{ inputs, self, lib, config, ... }:
{
  imports = [
    inputs.wrappers.flakeModules.wrappers
  ];

  options.flake.wrapperPackages = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = { };
    description = ''
      Maps wrapper output names to the nixpkgs package attributes they wrap.
      This registry is used to provide explicit -nixpkgs escape hatches and
      warn when an unwrapped nixpkgs package is referenced by mistake.
    '';
  };

  config = {
    flake.overlays.wrapper-dependencies = final: prev:
      lib.foldlAttrs
        (result: wrapperName: packageName:
          result // {
            "${packageName}-nixpkgs" = prev.${packageName};
            "${packageName}" = builtins.trace ''
              The nixpkgs package '${packageName}' has a wrapper named
              '${wrapperName}'. Use self.wrappers.${wrapperName}.wrap
              { inherit pkgs; } to use the configured wrapper, or
              pkgs.${packageName}-nixpkgs to explicitly use the base package.
            '' prev.${packageName};
          })
        { }
        config.flake.wrapperPackages;

    flake.wrapperLib =
      let
        exe = name:
          let
            wrapper = self.wrappers.${name};
          in
          # These are plain output-path strings, not derivation references.
          # Keeping their string context empty is what permits mutually
          # referring generated config files without creating a build cycle.
          "${wrapper.wrapperPaths.placeholder}${wrapper.wrapperPaths.relPath}";

        luaExecutables = pkgs: executables:
          pkgs.writeText "nix-wrapper-paths.lua" ''
            return {
            ${lib.concatStringsSep "\n" (lib.mapAttrsToList
              (name: wrapperName:
                "  [${builtins.toJSON name}] = ${builtins.toJSON (exe wrapperName)},")
              executables)}
            }
          '';
      in
      {
        inherit exe luaExecutables;
      };

    perSystem = { pkgs, system, ... }: {
      wrappers.pkgs = pkgs.extend self.overlays.wrapper-dependencies;

      _module.args.pkgs-unstable =
        (import inputs.nixpkgs-unstable { inherit system; })
          .extend self.overlays.wrapper-dependencies;
    };
  };
}
