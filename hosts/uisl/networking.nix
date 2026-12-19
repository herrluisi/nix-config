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
  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
  };
}
