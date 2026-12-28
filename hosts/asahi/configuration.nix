{ config, lib, ... }:

{
  networking.hostName = "guillaume-asahi";

  hardware.asahi.enable = true;

  boot = {
    # Workaround (see default.nix): built-in HDMI port.
    # Passed to the Asahi kernel directly: through boot.kernelPatches it would
    # be applied twice (nixos-apple-silicon forwards them and NixOS adds them).
    kernelPackages = lib.mkForce (
      config.hardware.asahi.pkgs.linux-asahi.override {
        _kernelPatches = config.boot.kernelPatches ++ [
          {
            name = "j504-hdmi";
            patch = ./patches/j504-hdmi.patch;
          }
        ];
      }
    );

    # Workaround (see default.nix): GPU up to performance state 5.
    kernelParams = [ "aurora.t8122_pstate_cap=5" ];

    # m1n1 + U-Boot expose a bare UEFI: no Secure Boot and no writable EFI
    # variables, so limine's secure boot setup from common can't apply.
    # Aurora's module boots through GRUB (removable EFI path).
    loader.limine.enable = lib.mkForce false;
    # The 476 MB ESP holds every listed generation's kernel and initrd.
    loader.grub.configurationLimit = 3;
  };

  hardware.xpadneo.enable = lib.mkForce false;

  zramSwap.enable = true;

  system.stateVersion = "26.05";
}
