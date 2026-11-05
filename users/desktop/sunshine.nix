{ pkgs, ... }: {
    services.sunshine = {
        enable = true;

        autoStart = true;
        capSysAdmin = true;
        openFirewall = true;

        settings = {
            sunshine_name = "desktop-nixos";

            capture = "kms";
            encoder = "vaapi";

            output_name = 0;

            adapter_name = "/dev/dri/intel-render";
            kms_node = "/dev/dri/intel-card";
        };
    };
}
