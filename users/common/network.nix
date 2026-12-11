{ lib, pkgs, username, ... }: {
    services.openvpn = {
        package = (pkgs.openvpn.overrideAttrs (old: {
            SYSTEMD_ASK_PASSWORD = "${pkgs.systemd}/bin/systemd-ask-password";
        }));

        servers = {
            au776tcp  = { config = "config ${./ovpn/au776.nordvpn.com.tcp.ovpn}"; autoStart = false; };
            au808tcp  = { config = "config ${./ovpn/au808.nordvpn.com.tcp.ovpn}"; autoStart = false; };
            au828tcp  = { config = "config ${./ovpn/au828.nordvpn.com.tcp.ovpn}"; autoStart = false; };
            au878tcp = { config = "config ${./ovpn/au878.nordvpn.com.tcp.ovpn}"; autoStart = false; };
            au999tcp = { config = "config ${./ovpn/au999.nordvpn.com.tcp.ovpn}"; autoStart = false; };
            au1011tcp = { config = "config ${./ovpn/au1011.nordvpn.com.tcp.ovpn}"; autoStart = false; };
            au1043tcp = { config = "config ${./ovpn/au1043.nordvpn.com.tcp.ovpn}"; autoStart = false; };
        };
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
