{ libF, config, pkgs, ... }:
{
  imports =
    map
      (
        identifier:
        (libF.mkNmWifi {
          inherit config;
          wifiIdentifier = "wifi-${identifier}";
          wifiSsidSops = "wifi/${identifier}/ssid";
          wifiPskSops = "wifi/${identifier}/psk";
        })
      )
      [
        "hotspot"
        "zuhause"
        "laila"
        "leon"
        #"luca_wlan"
        #"tankstelle"
      ];
  
  # VPN related packages
  environment.systemPackages = with pkgs; [
    wireguard-tools
    proton-vpn
  ];


  networking = {
    hostId = "33565494";

    # Firewall & VPN / Tailscale Configuration
    firewall = {
      # checkReversePath = false;
      trustedInterfaces = [ "tailscale0" ];
      allowedUDPPorts = [ config.services.tailscale.port ];
    };

    # proxmox fqdn config
    extraHosts = ''
      127.0.0.1 proxmox.local
    '';
  };
  
  # proxmox reverse proxy config
  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    virtualHosts."proxmox.local" = {
      locations."/" = {
        proxyPass = "https://192.168.122.10:8006";
        proxyWebsockets = true;
        extraConfig = ''
          proxy_ssl_verify off;
          proxy_buffering off;
          client_max_body_size 0;
        '';
      };
    };
  };

  # tailscale
  # 1. Tailscale-Dienst aktivieren
  services.tailscale = {
    enable = true;

    # Optional: Routing-Features aktivieren
    # "client" = Exit-Nodes anderer Geräte nutzen
    # "server" = Dieses Gerät als Exit-Node oder Subnet-Router anbieten
    # "both"   = Beides gleichzeitig
    useRoutingFeatures = "client";

    # Optional: Vollständig automatischer Login via Auth-Key (empfohlen mit sops-nix oder agenix)
    # authKeyFile = "/run/secrets/tailscale_authkey";

    # Optional: Flags, die automatisch an `tailscale up` übergeben werden
    # extraUpFlags = [
    #   "--ssh"                  # Tailscale SSH aktivieren
    #   "--accept-routes"        # Routen von Subnet-Routern akzeptieren
    #   # "--advertise-exit-node" # Dieses Gerät als Exit-Node anbieten
    # ];
  };
}
