# CHANGED: moved from modules/features/hugepage/default.nix (voidarc layout, see docs/dendritic-references.md)
# Transparent huge pages tuned for large-model inference (madvise, deferred defrag).
# Written through systemd-tmpfiles so it works on any NixOS release.
{ ... }: {
  flake.nixosModules.hugePage = { ... }: {
    systemd.tmpfiles.settings."10-transparent-hugepage" = {
      "/sys/kernel/mm/transparent_hugepage/enabled".w.argument = "madvise";
      "/sys/kernel/mm/transparent_hugepage/defrag".w.argument = "defer";
      "/sys/kernel/mm/transparent_hugepage/shmem_enabled".w.argument = "advise";
      "/sys/kernel/mm/transparent_hugepage/khugepaged/defrag".w.argument = "1";
    };
  };
}
