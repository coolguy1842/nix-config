{
    description = "NixOS Config";
    inputs = {
        nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
        chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

        home-manager = {
            url = "github:nix-community/home-manager";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        ags.url = "github:coolguy1842/agsv1/v1";
        ags-config = {
            url = "github:coolguy1842/ags";
            flake = false;
        };

        waveeffect.url = "github:coolguy1842/waveeffect";
        savesyncd.url = "github:coolguy1842/SaveSyncd";
        
        capturecardrelay = {
            url = "github:coolguy1842/CaptureCardRelay";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        monado = {
            url = "gitlab:monado/monado?host=gitlab.freedesktop.org";
            # url = "gitlab:Supremium/monado/psvr2-linux-steam-lh?host=gitlab.freedesktop.org";
            flake = false;
        };

        PSVR2TKUnitySetup = {
            url = "https://github.com/BnuuySolutions/PSVR2Toolkit.UnitySetup/releases/latest/download/PSVR2Toolkit.UnitySetup-Linux.zip";
            flake = false;
        };
        
        steamvr-linux-fixes = {
            url = "git+https://github.com/BnuuySolutions/SteamVRLinuxFixes?submodules=1";
            flake = false;
        };

        # for steamvr-linux-fixes
        distorm = {
            url = "github:gdabah/distorm";
            flake = false;
        };

        xrhardware-rules = {
            url = "git+https://gitlab.freedesktop.org/monado/utilities/xr-hardware.git";
            flake = false;
        };

        ngc = {
            url = "github:trevlars/switch2-controllers-linux";
            flake = false;
        };
    };

    outputs = { nixpkgs, home-manager, ... } @ inputs: let
        defaultConfig = configName: username: customModules: nixpkgs.lib.nixosSystem {
            modules = [
                /etc/nixos/hardware-configuration.nix
                ./users/common
                ./users/${configName}
                home-manager.nixosModules.home-manager {
                    home-manager = {
                        useGlobalPkgs = true;
                        useUserPackages = true;
                        backupFileExtension = "hmbak";

                        users."${username}" = {
                            imports = [
                                ./users/common/home
                                ./users/${configName}/home
                            ];
                        };

                        extraSpecialArgs = {
                            inherit inputs username configName;
                        };
                    };
                }
                { nixpkgs.hostPlatform = "x86_64-linux"; }
                { nixpkgs.config.allowUnfree = true; }
                # TODO: allow for agsv1(not ideal)
                { nixpkgs.config.permittedInsecurePackages = [ "libsoup-2.74.3" ]; }
            ] ++ customModules;

            specialArgs = { inherit inputs configName username; };
        };
    in {
        nixosConfigurations = {
            desktop = defaultConfig "desktop" "coolguy" [
                inputs.chaotic.nixosModules.default

                inputs.savesyncd.nixosModules.default
                inputs.capturecardrelay.nixosModules.x86_64-linux.default
            ];

            media = defaultConfig "media" "media" [];
        };
    };
}
