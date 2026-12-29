{ config, lib, ... }:

{
  networking.hostName = "guillaume-asahi";

  hardware.asahi.enable = true;

  boot = {
    # Workaround (see default.nix): built-in HDMI port.
    # With j504-hdmi alone (booted 2026-12-28) the PHY binds, but dcpext's DART
    # 31930c000 fails to probe ("IOVA 0x10040000000 outside 36-bit table",
    # -ERANGE), so no HDMI connector appears (aurora-silicon/linux#8938).
    # j504-dcpext-dart fixes that: with both patches (booted 2026-12-29) the
    # HDMI port works, at 5120x1440@144 with HDR (no VRR).
    # Passed to the Asahi kernel directly: through boot.kernelPatches it would
    # be applied twice (nixos-apple-silicon forwards them and NixOS adds them).
    kernelPackages = lib.mkForce (
      config.hardware.asahi.pkgs.linux-asahi.override {
        _kernelPatches = config.boot.kernelPatches ++ [
          {
            name = "j504-hdmi";
            patch = ./patches/j504-hdmi.patch;
          }
          {
            name = "j504-dcpext-dart";
            patch = ./patches/j504-dcpext-dart.patch;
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
    # The 476 MB ESP holds every listed generation's kernel and initrd
    # (~94 MB each: 39 MB kernel + 55 MB initrd), next to GRUB and Aurora's
    # Stage 2. With 3 generations a switch failed with "aurora-stage2 install:
    # [Errno 28] No space left on device" (2026-12-28, 14 MB free): the new
    # generation is copied before the old ones are pruned.
    # The ESP can't grow in place: btrfs (p5) starts right after it, so it would
    # mean moving the root partition offline. Lasting fix to investigate: keep
    # /boot on btrfs (GRUB reads btrfs + zstd) and only GRUB/Stage 2 on the
    # ESP, if Aurora's Stage 2 installer allows it.
    loader.grub.configurationLimit = 2;
  };

  # Kernel ccache: Aurora's kernel.nix compiles through ccache when
  # /var/cache/aurora-ccache is visible in the sandbox and writable (as in its
  # CI), so a patched kernel rebuild only recompiles the changed C files.
  # Sandbox paths aren't part of the derivation: the kernel stays the same.
  # Rust code (rustc) isn't cached; linking and modules still run each time.
  nix.settings.extra-sandbox-paths = [ "/var/cache/aurora-ccache?" ];
  systemd.tmpfiles.rules = [ "d /var/cache/aurora-ccache 1777 root root -" ];

  hardware.xpadneo.enable = lib.mkForce false;

  zramSwap.enable = true;

  system.stateVersion = "26.05";
}
