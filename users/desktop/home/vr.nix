{ lib, inputs, username, config, pkgs, ... }: let
    monado-pkg = pkgs.monado.overrideAttrs (_: {
        # src = inputs.monado;
        # patches = [];
    });

    jsonFormat = pkgs.formats.json {};
in {
    home.packages = with pkgs; [
        monado-pkg
        wayvr
        
        xrgears
        (pkgs.stdenv.mkDerivation rec {
            pname = "psvr2-toolkit-unity-setup";
            version = "1.0.0";
            
            src = inputs.PSVR2TKUnitySetup;

            nativeBuildInputs = with pkgs; [ makeWrapper ];
            dontBuild = true;
            dontConfigure = true;

            installPhase = ''
                mkdir -p $out/libexec/psvr2-toolkit
                mkdir -p $out/bin

                cp -r ./* $out/libexec/psvr2-toolkit/
                chmod +x $out/libexec/psvr2-toolkit/PSVR2Toolkit.UnitySetup.x86_64
                
                makeWrapper ${pkgs.steam-run}/bin/steam-run $out/bin/${pname} \
                    --add-flags "$out/libexec/psvr2-toolkit/PSVR2Toolkit.UnitySetup.x86_64"
            '';
        })

        (writeShellScriptBin "update-psvr2tk" ''
            PSVR2_PLUGIN_PATH="$HOME/.steam/steam/steamapps/common/PlayStation VR2 App/SteamVR_Plug-In"
            PSVR2_TOOLKIT_URL="https://github.com/BnuuySolutions/PSVR2Toolkit/releases/download/v1.0.0-experimental-3/PSVR2TK-win64-Ignition.zip"

            if [ ! -d "$PSVR2_PLUGIN_PATH" ]; then
                echo "PSVR2 App does not exist at ~/.steam/steam/steamapps/common"
                exit 1
            fi

            echo "Updating Ignition..."
            echo "Deleting old ignition files"
            rm -rf "$PSVR2_PLUGIN_PATH/bin/linux64"

            cd ~/.local/share/ignition
            steam-run ./install_ignition.sh "$PSVR2_PLUGIN_PATH"

            if [ $? != 0 ]; then
                echo "Ignition update failed"
                exit 1
            fi

            echo -e "Updated ignition.\n"

            if [ ! -f "$PSVR2_PLUGIN_PATH/bin/win64/driver_playstation_vr2_orig.dll" ]; then
                echo "Renamed original PSVR2 dll file"
                mv "$PSVR2_PLUGIN_PATH/bin/win64/driver_playstation_vr2.dll" "$PSVR2_PLUGIN_PATH/bin/win64/driver_playstation_vr2_orig.dll"
            else
                echo "Original PSVR2 dll file already renamed, not renaming"
            fi

            # https://stackoverflow.com/a/687052
            TEMPDIR="$(mktemp -d)"
            trap 'rm -rf "$TEMPDIR"' EXIT

            nix run nixpkgs#curl -- -L "$PSVR2_TOOLKIT_URL" -o "$TEMPDIR/PSVR2tk.zip"
            nix run nixpkgs#unzip -- -o "$TEMPDIR/PSVR2tk.zip" -d "$PSVR2_PLUGIN_PATH/bin/win64"
        '')
    ];
    
    xdg = {
        # TODO: when PSVR2tk is 1.0.0 non pre-release swap this to a flake input
        dataFile."ignition".source = pkgs.fetchzip {
            url = "https://github.com/BnuuySolutions/Ignition/releases/download/v1.1.1/Ignition-Linux-Windows.zip";
            sha256 = "sha256-G4UL9R2X+6kTk/nIJ6u0frgVcs9YUuDBGvWdF/8GxlM=";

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
