{ inputs, pkgs, ... }: let 
    steamvr-linux-fixes = pkgs.stdenv.mkDerivation {
        name = "steamvr-linux-fixes";
        
        nativeBuildInputs = with pkgs; [ cmake pkg-config jq ];
        buildInputs = with pkgs; [ vulkan-headers vulkan-loader glslang shaderc ];

        src = inputs.steamvr-linux-fixes;
        separateDebugInfo = true;

        # should probably find a better way to build and install this
        configurePhase = ''
            cmake -DCMAKE_BUILD_TYPE=Release -DFETCHCONTENT_SOURCE_DIR_DISTORM=${inputs.distorm} -DCMAKE_ASM_FLAGS="-Wa,--noexecstack" -S $src -B ./build
        '';
            
        buildPhase = ''
            cmake --build ./build
        '';

        installPhase = ''
            install -d "$out/share/vulkan/implicit_layer.d"
            install -m755 "./build/VkLayer_steamvr_linux_fixes.json" "$out/share/vulkan/implicit_layer.d/VkLayer_steamvr_linux_fixes.json"
            install -d "$out/lib/"
            install -m755 "./build/libsteamvr_linux_fixes.so" "$out/lib/libsteamvr_linux_fixes.so"
        '';

        # https://github.com/NixOS/nixpkgs/blob/nixos-26.05/pkgs/by-name/vu/vulkan-validation-layers/package.nix#L79
        preFixup = ''
            for f in "$out"/share/vulkan/explicit_layer.d/*.json "$out"/share/vulkan/implicit_layer.d/*.json; do
                jq <"$f" >tmp.json ".layer.library_path = \"$out/lib/\" + .layer.library_path[2:]"
                mv tmp.json "$f"
            done
        '';
    };

    xr-hardware = (pkgs.xr-hardware.overrideAttrs (old: {
        src = inputs.xrhardware-rules;
    }));
in {
    hardware.graphics.extraPackages = [ steamvr-linux-fixes ];
    # boot.kernelPatches = [{
    #     name = "bluetooth-sniff";
    #     patch = ./patches/linux-bluetooth-sniff.patch;
    # }];

    hardware.bluetooth.package = pkgs.bluez.overrideAttrs (old: {
        src = inputs.bluez;
    });

    services.udev.packages = [ xr-hardware ];
    environment.systemPackages = [ xr-hardware ];

    services.ananicy.extraRules = [
        {
            "name" = "vrcompositor-launcher";
            "nice" = -20;
        }
        {
            "name" = "vrcompositor";
            "nice" = -20;
        }
    ];
}
