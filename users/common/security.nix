{ pkgs, username, ... }: let
    actionFile = pkgs.writeTextFile {
        name = "vanilla-actions.xml";
        destination = "/share/polkit-1/actions/com.mattkc.vanilla.policy";

        text = ''
            <?xml version="1.0" encoding="UTF-8"?>
            <!DOCTYPE policyconfig PUBLIC "-//freedesktop//DTD PolicyKit Policy Configuration 1.0//EN" "http://www.freedesktop.org/standards/PolicyKit/1/policyconfig.dtd">
            <policyconfig>
                <vendor>MattKC</vendor>
                <vendor_url>https://mattkc.com</vendor_url>
                <action id="com.mattkc.vanilla">
                <description>Run Vanilla Pipe as root</description>
                <message>Authentication is required to run Vanilla Pipe as root</message>
                <defaults>
                    <allow_any>auth_admin</allow_any>
                    <allow_inactive>auth_admin</allow_inactive>
                    <allow_active>auth_admin</allow_active>
                </defaults>
                <annotate key="org.freedesktop.policykit.exec.path">%s</annotate>
                <annotate key="org.freedesktop.policykit.exec.allow_gui">true</annotate>
                </action>
            </policyconfig>
        '';
    };
in {
    services.gnome.gnome-keyring.enable = true;

    environment.pathsToLink = [ "/share/polkit-1" ];
    environment.systemPackages = with pkgs; [
        polkit
        polkit_gnome

        actionFile
    ];
    
    security = {
        # change hard file limit for horizon zero dawn and forbidden west audio
        pam.loginLimits = [
            { domain = "*"; type = "soft"; item = "nofile"; value = "8192";     }
            { domain = "*"; type = "hard"; item = "nofile"; value = "infinity"; }
        ];
        
        polkit = {
            enable = true;

            # allow reboot and shutdown without auth
            extraConfig = ''
                polkit.addRule(function(action, subject) {
                    if(action.id.indexOf("com.mattkc.vanilla") == 0) {
                        return polkit.Result.YES;
                    }
                });

                polkit.addRule(function(action, subject) {
                    if(
                        subject.user == "${username}"
                        && (
                            action.id.indexOf("org.freedesktop.NetworkManager.") == 0 ||
                            action.id.indexOf("org.freedesktop.ModemManager") == 0
                        )
                    ) {
                        return polkit.Result.YES;
                    }
                });

                polkit.addRule(function(action, subject) {
                    if(
                        subject.isInGroup("users")
                        && (
                            action.id == "org.freedesktop.login1.reboot" ||
                            action.id == "org.freedesktop.login1.reboot-multiple-sessions" ||
                            action.id == "org.freedesktop.login1.power-off" ||
                            action.id == "org.freedesktop.login1.power-off-multiple-sessions"
                        )
                    ) {
                        return polkit.Result.YES;
                    }
                });
            '';
        };
    };

    # autostart gnome polkit
    systemd = {
        user.services.polkit-gnome-authentication-agent-1 = {
            description = "polkit-gnome-authentication-agent-1";
            wantedBy    = ["graphical-session.target"];
            wants       = ["graphical-session.target"];
            after       = ["graphical-session.target"];
            
            serviceConfig = {
                Type = "simple";
                ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
                Restart = "on-failure";
                RestartSec = 1;
                TimeoutStopSec = 10;
            };
        };
    };
}
