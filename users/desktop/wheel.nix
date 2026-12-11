{ pkgs, ... }: {
    # doesnt work with eac enabled
    # hardware.new-lg4ff.enable = true;

    services.udev.packages = with pkgs; [ oversteer ];
    services.udev.extraRules = ''
        ACTION=="add", SUBSYSTEM=="usb", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="c261", RUN+="${pkgs.usb-modeswitch}/bin/usb_modeswitch -v 046d -p c261 -m 01 -r 01 -C 03 -M '0f00010142'"
    '';

    environment.systemPackages = with pkgs; [ oversteer ];
}
