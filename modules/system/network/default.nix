# CHANGED: moved from modules/features/core/networking.nix (voidarc layout, see docs/dendritic-references.md)
{...}:{
  flake.nixosModules.networking = {...}: {

    networking = {
      networkmanager = {
        enable = true;
        dns = "systemd-resolved";
      };
      nameservers = [
        "8.8.8.8#dns.google"
        "8.8.4.4#dns.google"
        "2001:4860:4860::8888#dns.google"
        "2001:4860:4860::8844#dns.google"
      ];
      # inbound is closed by default; open ports per service, e.g.
      # firewall.allowedTCPPorts = [ 8080 ]; # llama.cpp server on the LAN
      firewall.enable = true;
    };
    systemd.services.NetworkManager-wait-online.enable = false;
    services.resolved.enable = true;

  };
}
