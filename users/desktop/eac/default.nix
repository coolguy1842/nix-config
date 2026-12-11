{ config, lib, pkgs, configName, ... }: {
    boot.kernelPackages = pkgs.linuxPackages_cachyos-eac-bin;
    chaotic.cachyos-eac.enable = true;

    environment.systemPackages = with pkgs; [
        sbctl

        (writeShellScriptBin "rebuild-switch" "sudo nixos-rebuild switch --flake ~/nix-config#${configName} --impure --specialisation eac")
        (writeShellScriptBin "rebuild-boot" "sudo nixos-rebuild boot --flake ~/nix-config#${configName} --impure --specialisation eac")
        (writeShellScriptBin "rebuild-test" "sudo nixos-rebuild test --flake ~/nix-config#${configName} --impure --specialisation eac")
    ];

    boot.loader.systemd-boot.extraInstallCommands = ''
        ${pkgs.coreutils}/bin/install -Dm644 ${pkgs.systemd-boot-cachyos-signed}/systemd-bootx64.efi.signed \
        ${lib.escapeShellArg config.boot.loader.efi.efiSysMountPoint}/EFI/cachyos-eac/systemd-bootx64.efi
    '';
}
