# Project TODO

## Verification and correctness

- [ ] Verify wrapper module generation end-to-end: built-in wrapper lookup, package-only fallback, stable package selection, and `--unstable`.
- [ ] Verify `modules/wrappers.nix` evaluation and wrapper package outputs for at least one real wrapper.
- [ ] Verify generated dependency/path files resolve to valid store paths and do not introduce derivation dependency cycles.
- [ ] Verify Cairn image build, partition labels/sizes, exFAT `/persist` filling all remaining capacity, and physical installation on differently sized USB drives.
- [ ] Verify Cairn boots on both UEFI and legacy BIOS x86_64 systems.
- [ ] Verify Cairn first-boot persistence migration, exFAT mount behavior, and update script preservation of `/persist`.
- [ ] Review Cairn's exFAT persistence choices for private-key exposure and Unix filesystem feature incompatibilities.
- [ ] Reconcile Elysium and Tempest impermanence modules with their actual disk layouts before enabling them.
- [ ] Run `nix flake check` and evaluate all currently defined NixOS configurations.

## Feature parity with pre-dendritic main

- [ ] Audit the pre-dendritic `main` branch against the dendritic branch and maintain a feature-by-feature parity matrix.
- [ ] Port the Home Manager module structure and user configuration into reusable dendritic feature modules.
- [ ] Port Firefox configuration, including custom UI/button styling.
- [ ] Port Hyprland and Hypridle configuration.
- [ ] Port music configuration.
- [ ] Port Neovim/Nixvim options, plugins, and key mappings.
- [ ] Port Quickshell shell, clock, and notification components.
- [ ] Port Rofi configuration.
- [ ] Port system color/theme generation and custom Mirage assets/license as appropriate.
- [ ] Port terminal configuration, including Zsh/Powerlevel10k.
- [ ] Port Yazi configuration.
- [ ] Port keyboard and XKB configuration.
- [ ] Review and port useful standalone packages from `pkgs/` (Btd700 and Material Maker) where still relevant.
- [ ] Review NAS, user, and host-specific configuration from the old branch and decide what belongs in the new architecture.

## Architecture and maintenance

- [ ] Document the wrapper authoring conventions and generated per-language path-file pattern.
- [ ] Add automated tests for `dnx` argument validation, duplicate detection, dry-run behavior, and generated output.
- [ ] Add CI checks for formatting, shell syntax, and Nix evaluation.
- [ ] Track deferred hardware-specific work separately from portable shared modules.
