{ lib, inputs, username, config, pkgs, ... }: let
    # to try 
    monado-pkg = pkgs.monado.overrideAttrs (_: {
        src = inputs.monado;

        patches = [];
    });

    jsonFormat = pkgs.formats.json {};
in {
    home.packages = with pkgs; [
        monado-pkg
        wayvr
        
        xrgears
    ];
    
    xdg = {
        # TODO: when PSVR2tk is 1.0.0 non pre-release swap this to a flake input
        dataFile."ignition".source = pkgs.fetchzip {
            url = "https://github.com/BnuuySolutions/Ignition/releases/download/v1.0.0/Ignition-Linux-Windows.zip";
            sha256 = "sha256-ZJQEQuZ4yC9sJSWcRJCYUMHp9J9YZRT6fDRPaZwzNZY=";

            stripRoot = false;
        };

        configFile = let
            steamvr_runtime = jsonFormat.generate "steamvr_runtime.json" {
                file_format_version = "1.0.0";
                runtime = {
                    name = "SteamVR";
                    library_path = "${config.xdg.dataHome}/Steam/steamapps/common/SteamVR/bin/linux64/vrclient.so";
                };
            };
        in {
            # best options are:
            #   1. steamvr_runtime
            #   2. "${monado-pkg}/share/openxr/1/openxr_monado.json"
            "openxr/1/active_runtime.json".source = steamvr_runtime;

            # external_drivers can also have:
            #   - "${steam}/steamapps/common/PlayStation VR2 App/SteamVR_Plug-In"
            #   - "${monado-pkg}/share/steamvr-monado"
            # best options for runtimes are:
            #   1. "${steam}/steamapps/common/SteamVR"
            #   2. "${pkgs.opencomposite}/lib/opencomposite"
            #   3. "${pkgs.xrizer}/lib/xrizer"
            "openvr/openvrpaths.vrpath".source = let
                steam = "${config.xdg.dataHome}/Steam";
            in jsonFormat.generate "openvrpaths.vrpath" {
                version = 1;
                jsonid = "vrpathreg";

                config = [ "${steam}/config" ];
                log = [ "${steam}/logs" ];

                runtime = [ "${steam}/steamapps/common/SteamVR" ];
                external_drivers = [
                    "${steam}/steamapps/common/PlayStation VR2 App/SteamVR_Plug-In"
                ];

            };
        };
    };

}
