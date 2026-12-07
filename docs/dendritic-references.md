# Dendritic reference builds

Example repos and docs to check this flake against. Read 2026-12-06 (commits noted).
Rule of thumb from all of them: **features are the unit, hosts only pick features**;
every `.nix` file under `modules/` is a flake-parts module (import-tree); files
starting with `_` are skipped.

## The sources

| Source | Framework | Closest to us? | Worth taking |
|---|---|---|---|
| **[voidarc/nixos](https://git.voidarc.co.uk/voidarc/nixos) @7382692 — MAIN REFERENCE (user choice 2026-12-06)** | flake-parts + import-tree + `flake.nixosModules` + nix-wrapper-modules | **The base this flake grew from** (same parts.nix, `features/`, `hosts/`) | the folder split: `features/` = apps, each a wrapped binary (`nix run .#<app>`); `attrs/` = bundles made of other modules (gaming, development…); `system/` = base modules with no binary of their own (core, audio, network, drivers, desktop, systemTheme); `hosts/<HOST>/default.nix` + `<host>Configuration.nix` |
| [eduardofuncao/nali](https://github.com/eduardofuncao/nali) @69a42d8 | flake-parts + import-tree + `flake.nixosModules`, flake-file, hjem | **Closest**: same registry style, one desktop host, config files next to their .nix | inputs declared in the feature (`flake-file.inputs.zen-browser = …`); host = one module that only imports features; hardware config merged into the same named module |
| [Bad3r/nixos](https://github.com/Bad3r/nixos) @eaf151f | flake-parts + import-tree + `flake.nixosModules` (744 defs) | Same style at large scale | host split into many small files that all merge into one host module; per-package unfree allow-list any module can add to; pre-commit hooks (statix, nix-parse, gitleaks); one file per app with a header (package, homepage, summary) |
| [tomwrw/megadots](https://github.com/tomwrw/megadots) @1cdcdb4 | den (`den.aspects`, `den.hosts`) + flake-file | Different framework | **persistence declared inside each app's aspect** (`persist.home.directories`); roles (base / workstation / gaming / dev) bundling aspects; treefmt (nixfmt, statix, deadnix) + a check that builds every host; `_hardware.nix` next to the host |
| [vic/vix](https://github.com/vic/vix) @d9dbe56 | Yen (vic's own successor to den) | Far: fleet of 13 machines, typed hosts, Datalog checks | host files split by concern (`frodo/gaming.nix`, `frodo/impermanence.nix`); reusable vs personal modules in separate trees |
| [den docs](https://den.denful.dev/) | den: aspects = one attrset per feature with `nixos` / `homeManager` / … keys, `includes` DAG, parametric `{ host, user }` aspects, `den.hosts.<system>.<name>.users.<u>` | Framework option | if we ever add home-manager: one aspect holds both halves; batteries (hostname, define-user, unfree) |
| [Britter: Exploring the Dendritic Nix Pattern](https://britter.dev/blog/2026/05/11/exploring-the-dendritic-nix-pattern) (2026-05-11) | plain flake-parts `flake.modules.<class>.<name>` | Same idea, pre-migration plan | no enable options (import or don't); **factories** for per-host parameters (`flake.factory.x { … }`); interface aspects for cross-cutting options; hardware config outside import-tree; one file per custom package |

## Layout (voidarc, adopted 2026-12-06)

```
modules/
  parts.nix                 flake-parts setup (systems, wrappers flake module)
  flake/                    flake-level: flake-file.nix, unfree.nix, checks.nix
  features/<app>/           an app + its config, ideally a wrapped binary
  attrs/<bundle>/           bundles of packages / features: desktop-apps, creative,
                            game-dev, emulation, peripherals, gaming
  system/                   base modules: core, network, audio, desktop, systemTheme
                            (theme + colors), drivers (ms-s1-max, hugepage, keyboard),
                            preservation (persist options, passwordFiles), nas, userdirs
  hosts/<host>/             default.nix (picks modules) + <host>Configuration.nix,
                            split by concern (tempest: monitors, nas, music, persist)
```

Kept different from voidarc on purpose (earlier decisions): hardware config in the repo
(`_hardware-configuration.nix`, pure builds; voidarc reads /etc/nixos and needs `--impure`);
an unfree allow-list (voidarc: `allowUnfree = true` + `unfreePkgs`); inputs declared next to
the feature with flake-file (voidarc: one hand-written flake.nix); package-set arg stays
`pkgs-unstable` (voidarc: `unstablePkgs`).

## Where this flake stands

| Practice | References | Here | Status |
|---|---|---|---|
| import-tree over `modules/`, `_` = skip | all | yes | ✅ |
| Features register named modules, hosts import by name | all | `flake.nixosModules.<name>`, hosts list names | ✅ |
| No enable options: import = enabled | Britter, nali, megadots | features are imported, not toggled (exceptions: `llm.servers.*`, `nas`, `music` options = Britter's "factory" case) | ✅ |
| Config files next to the feature (lua, qml, ron, conf) | nali, Bad3r | hyprland/*.lua, quickshell/qml, music/rmpc.ron, btd700.c | ✅ |
| Hardware config beside the host, `_`-prefixed | megadots, Britter, vix | `hosts/tempest/_hardware-configuration.nix` | ✅ |
| Packages built inside the feature that uses them | Britter, vix | `perSystem.packages` in btd700, passwords, screenshot | ✅ |
| Roles / bundles of features | megadots | `desktop` (shared base); app groups are separate features | ✅ (lighter) |
| Inputs declared in the feature (flake-file) | nali, megadots, vix | `flake-file.inputs.*` in each feature; `flake.nix` generated | ✅ |
| Persistence declared in the feature | megadots | `persist.*` in each feature; host only adds dotfiles + games | ✅ |
| Formatter + lint + "build every host" checks | megadots, Bad3r | treefmt (nixfmt, statix, deadnix) + `checks.host-<name>` | ✅ |
| Host split by concern (several files → one host module) | Bad3r, vix | `hosts/tempest/{tempestConfiguration,monitors,nas,music,persist}.nix` | ✅ |
| Per-package unfree list | Bad3r, megadots | `unfree.packages` in attrs (obsidian, aseprite, via, steam) | ✅ |
| home-manager / hjem for dotfiles | den, Britter, nali (hjem) | none: wrappers (nix-wrapper-modules) + /etc/xdg configs | ✅ deliberate (no per-user state, fewer moving parts) |

## Gaps

All five gaps above were closed on 2026-12-06 (with the voidarc layout). After pulling:

    nix flake lock          # new inputs: flake-file, treefmt-nix; import-tree → denful
    nix run .#write-flake   # regenerate flake.nix from the modules
    nix fmt                 # first format of every file (big diff, no behaviour change)
    nix flake check         # formatting + every host builds
