# Dendritic NixOS configuration

This repository is a multi-machine NixOS and userspace configuration, organized around the dendritic pattern: features are independently defined flake-parts modules and host configurations compose those features.

## Project goals

- Keep host-specific configuration small; share behavior through reusable feature modules.
- Use Nix and flake-parts as the source of truth for system and userspace configuration.
- Wrap applications with `nix-wrapper-modules` where a wrapper provides useful configuration or dependency integration.
- Generate language-specific dependency/path files from wrapper outputs so configuration languages can refer to store paths rather than assuming commands are on `PATH`.
- Make host storage and persistence strategies explicit, with portable recovery tooling on Cairn.
- Preserve a clear path for bringing useful functionality from the pre-dendritic `main` branch into the dendritic architecture.

## Machines

| Machine | Role | Configuration direction |
|---|---|---|
| **Tempest** | Main desktop/workstation and flagship system. | tmpfs root; dedicated `/boot`, `/nix`, and `/persist`; Btrfs-backed temporary storage for high-write `/tmp`. |
| **Elysium** | Modified Steam Deck, primarily boots directly into Steam and runs games. | Btrfs root rollback; dedicated `/boot`, `/nix`, and `/persist`. |
| **Cairn** | Portable x86_64 live USB for installation, management, recovery, and use as a minimal host. | tmpfs root; `/boot` and `/nix`; exFAT `/persist` uses all remaining drive space and is readable by non-Linux hosts. |
| **Myne** | NAS. | Planned host; configuration not yet represented in the dendritic host set. |
| **Vallath** | Network infrastructure. | Planned network role; configuration not yet represented in the dendritic host set. |
| **Veldora** | Phone. | Provisional device name; no NixOS host configuration currently planned. |
| **Stupid laptop** | Laptop. | Provisional name; host role and configuration remain undecided. |

The old desktop was named Solanum. In the current naming scheme, **Solanum** refers to the shared desktop userspace/features rather than a machine.

## Repository layout

- `modules/features/<feature>/default.nix`: reusable feature modules and related configuration files.
- `modules/hosts/<host>/`: host definitions, hardware configuration, and host-specific storage.
- `modules/system/`: shared system-level modules.
- `modules/wrappers.nix`: wrapper infrastructure, package registry, overlays, and generated dependency-path helpers.
- `_templates/`: templates consumed by `dnx`.
- `dnx`: repository-local Bash generator for collections, hosts, and wrapper features.
- `docs/`: design notes and implementation status.

## dnx

Run `./dnx --help` from the repository root. The script locates the repository relative to itself, so it can be invoked from another working directory.

### Create a wrapper feature

```sh
./dnx create-wrapper <wrapper-name> <nixpkgs-package> [--unstable] [--dry-run]
```

The first argument is the feature/wrapper output name; the second is the original package attribute from nixpkgs. The command inspects the locked `nix-wrapper-modules` input for a built-in wrapper module with the same name as the package. If one exists, it imports it. Otherwise it generates a package-only wrapper using the original nixpkgs package. `--unstable` selects `pkgs-unstable` as the source package set. `--dry-run` prints the generated module without writing it.

Examples:

```sh
./dnx create-wrapper neovim neovim --dry-run
./dnx create-wrapper my-editor helix --unstable
```

The generated feature is placed at `modules/features/<wrapper-name>/default.nix`. Review and evaluate it before adding the feature module to a host or collection. Built-in module lookup currently uses exact package-attribute-name matching; if a library module has a different name, adapt the generated imports manually.

### Other generators

```sh
./dnx create-collection <name> <module...> [--dry-run]
./dnx create-host <name> [--dry-run]
```
