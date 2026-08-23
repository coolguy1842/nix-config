## NOTE: Each user starts with its password as "nix", make sure to change this using passwd.
#### Wallpaper credits are in ./users/desktop/home/wallpapers/Sources.md

Activate the config by running:
```nix
git clone https://github.com/coolguy1842/nix-config
sudo nixos-rebuild boot --flake .#<config> --impure
reboot
```

<config\> can be either:
  - desktop
  - media

The config is impure for /etc/nixos/hardware-configuration.nix, and for hyprland hotreloading. It isn't hard to make it pure again.

If [ignition](github.com/BnuuySolutions/PSVR2Toolkit/wiki/Linux-support) is needed, run:
```sh
cd ~/.local/share/ignition
steam-run ./install_ignition.sh
```
Nothing else needs to be done. (NOTE: you need the PlayStation VR2 App installed in Steam before running this)
