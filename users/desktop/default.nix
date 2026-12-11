{ lib, inputs, pkgs, configName, username, system, ... }: {
    imports = [
        ./eac
        
        ./system.nix
        ./nvidia.nix
        ./user.nix
        ./packages.nix
        ./syncthing.nix
        ./sunshine.nix
        ./games.nix
        ./vr.nix
        ./wheel.nix
    ];

    environment.systemPackages = [
        (pkgs.writeShellApplication {
            name = "wake-system";
            runtimeInputs = [ pkgs.ydotool ];

            text = ''
                ydotool mousemove -x 1 -y 0 && ydotool mousemove -x -1 -y 0
            '';
        })
    ];

    programs = {
        hyprland = {
            enable = true;
            xwayland.enable = true;
        };

        ydotool = {
            enable = true;
            group = "input";
        };

        CaptureCardRelay = {
            enable = true;
            pipewireSupport = true;

            settings = {
                camera = "Live Gamer MINI";
                recordingDevice = "Live Gamer MINI Analog Stereo";
                displayMode = "contain";
                frameLimiting = "camerax2";
                fullscreen = true;
            };
        };
    };

    hardware.opentabletdriver = {
        enable = true;
        daemon.enable = true;
    };
    
    systemd.services.waveeffect = {
        enable = true;
        serviceConfig = {
            ExecStart = "${inputs.waveeffect.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/waveeffect";
        };

        wantedBy = [ "default.target" ];
    };

    services = {
        flatpak.enable = true;
        zerotierone.enable = true;

        immich = {
            enable = true;
            openFirewall = true;

            host = "0.0.0.0";
        };
    };
}
