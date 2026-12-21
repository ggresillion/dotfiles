{ lib, ... }:

{
  networking.hostName = "guillaume-asahi";

  hardware.asahi.enable = true;

  # Workaround (see default.nix): GPU up to performance state 5.
  boot.kernelParams = [ "aurora.t8122_pstate_cap=5" ];

  # m1n1 + U-Boot expose a bare UEFI: no Secure Boot and no writable EFI
  # variables, so limine's secure boot setup from common can't apply.
  # Aurora's module boots through GRUB (removable EFI path).
  boot.loader.limine.enable = lib.mkForce false;
  # The 476 MB ESP holds every listed generation's kernel and initrd.
  boot.loader.grub.configurationLimit = 3;

  hardware.xpadneo.enable = lib.mkForce false;

  zramSwap.enable = true;

  system.stateVersion = "26.05";
}
