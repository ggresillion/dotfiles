{
  config,
  lib,
  ...
}:

{
  networking.hostName = "guillaume-asahi";

  hardware.asahi.enable = true;

  # Workaround 1 (see default.nix): aura config lines, appended to Stage 2.
  # The GPU line alone has no power model, so the stand-in is needed too; the
  # fuse line replaces its leakage with this die's value when it has one.
  boot.m1n1ExtraOptions = ''
    chosen.asahi,t8122-gpu=1
    chosen.asahi,t8122-gpu-power-standin=1
    chosen.asahi,t8122-gpu-fuse-leakage=1'';

  # Workaround 3 (see default.nix): GPU up to performance state 5.
  boot.kernelParams = [ "aurora.t8122_pstate_cap=5" ];

  # Workaround 2 (see default.nix): the J504 panel runs at 120 Hz but its
  # swaps go out unstamped, which the 14.7 DCP firmware completes at 60 fps.
  # aurora-silicon/linux#2805 stamps every ProMotion panel, the J504 included.
  # Remove when it is in the pinned kernel (the patch then fails to apply);
  # drop this whole boot.kernelPackages override with it.
  # Passed to the Asahi kernel directly: through boot.kernelPatches it would
  # be applied twice (nixos-apple-silicon forwards them and NixOS adds them).
  boot.kernelPackages = lib.mkForce (
    config.hardware.asahi.pkgs.linux-asahi.override {
      _kernelPatches = config.boot.kernelPatches ++ [
        {
          name = "j504-swap-timestamps";
          patch = ./patches/j504-swap-timestamps.patch;
        }
      ];
    }
  );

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
