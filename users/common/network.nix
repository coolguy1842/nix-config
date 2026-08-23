{ lib, pkgs, username, ... }: {
    services.openvpn.servers = {
        au602tcp  = { config = '' config ${./ovpn/au602.nordvpn.com.tcp.ovpn}''; autoStart = false; };
        au642tcp  = { config = '' config ${./ovpn/au642.nordvpn.com.tcp.ovpn}''; autoStart = false; };
        au943tcp  = { config = '' config ${./ovpn/au943.nordvpn.com.tcp.ovpn}''; autoStart = false; };
        au1006tcp = { config = '' config ${./ovpn/au1006.nordvpn.com.tcp.ovpn}''; autoStart = false; };
    };
    
    networking = {
        hostName = lib.mkDefault "nixos-${username}";

        networkmanager = {
            enable = lib.mkDefault true;
      
            plugins = with pkgs; [
                networkmanager-openvpn
            ];
        };

        firewall.enable = lib.mkDefault false;

        nameservers = lib.mkDefault [ "1.1.1.1" "1.0.0.1" ];
        defaultGateway = {
            address = lib.mkDefault "192.168.1.1";
            interface = lib.mkDefault null;
        };
    };

    # i have slow internet so limit for app bandwidth
    nix.extraOptions = lib.mkDefault ''
        download-speed = 1000
    '';
}
