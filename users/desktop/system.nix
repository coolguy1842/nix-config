{ lib, pkgs, ... }: let
    sddm-packages = [
        (pkgs.sddm-astronaut.override {
            embeddedTheme = "jake_the_dog";
        })
        
        pkgs.kdePackages.qtmultimedia
    ];
in {
    # TODO: add acasis driver for when i get that capture card
    boot.enableContainers = true;
    hardware = {
        usb-modeswitch.enable = true;
        i2c.enable = true;
    };

    services = {
        # create consistent paths for GPUs
        udev.packages = let
            createRule = (name: id: pkgs.writeTextFile {
                name = "90-dri-${name}-gpu";
                text = lib.strings.join "\n" [
                    (lib.strings.join ", " [
                        "KERNEL==\"card*\""
                        "KERNELS==\"0000:${id}\""
                        "SUBSYSTEM==\"drm\""
                        "SUBSYSTEMS==\"pci\""
                        "SYMLINK+=\"dri/${name}-card\""
                    ])

                    (lib.strings.join ", " [
                        "KERNEL==\"renderD*\""
                        "KERNELS==\"0000:${id}\""
                        "SUBSYSTEM==\"drm\""
                        "SUBSYSTEMS==\"pci\""
                        "SYMLINK+=\"dri/${name}-render\""
                    ])
                ];

                destination = "/etc/udev/rules.d/90-dri-${name}-gpu.rules";
            });
        in [
            (createRule "intel" "07:00.0")
            (createRule "nvidia" "01:00.0")

            (pkgs.writeTextFile {
                name = "81-disable-mobo-bluetooth";
                text = ''
                    SUBSYSTEM=="usb", ATTRS{idVendor}=="0e8d", ATTRS{idProduct}=="0616", ATTR{authorized}="0"
                '';
            })
        ];

        openssh = {
            enable = true;
            ports = [ 22 ];
            
            settings = {
                PasswordAuthentication = true;
                AllowedUsers = null;
                PermitRootLogin = "no";
            };
        };
    };

    networking = {
        interfaces.enp15s0 = {
            ipv4.addresses = [{
                address = "192.168.1.4";
                prefixLength = 24;
            }];
            
            useDHCP = false;
        };
    };
    
    zramSwap.enable = true;
    environment.systemPackages = sddm-packages;
    services.displayManager.sddm = {
        package = pkgs.kdePackages.sddm;

        theme = "sddm-astronaut-theme";
        extraPackages = sddm-packages;
    };
}
