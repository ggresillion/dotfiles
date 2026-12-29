# 14" M3 MacBook Pro (J504) on nixos-aurora.
#
# Temporary workarounds, each to remove once its fix is upstream (status as of
# 2026-12-29):
#
# configuration.nix, j504-hdmi: the built-in HDMI port. The pinned kernel
#    neither describes it nor drives its PHY (aurora-silicon/linux#7870).
#    Wiring from omacom/linux-aurora#571, tested there on firmware 14.7. The
#    kernel is built from source while this is set. linux#8593 only prepares
#    the PHY and leaves it disabled, but makes this patch fail to apply:
#    rebase it then, and remove it once upstream enables the port.
#    Building from source breaks on kernel 7.4 (nixos-aurora 237b0c1): the
#    pinned apfs kmod (ceffd9e) doesn't build against 7.4's const mnt_idmap
#    inode_operations and moved iomap_ops. flake.lock keeps aurora at 799df12
#    (7.3): update every other input with `nix flake update <input>`, not
#    `nix flake update`, until the apfs pin catches up.
#
# configuration.nix, j504-dcpext-dart: lets the external display DART probe
#    (aurora-silicon/linux#8938), which j504-hdmi needs. Since linux#6868 the
#    DART driver refuses the dcpext firmware's address, which carries bit 40
#    above the DART's low DMA window; this accepts that one alias on T8122.
#    Booted 2026-12-29: with it the HDMI port works.
#    Remove it once #8938 is fixed upstream.
#
# configuration.nix, aurora.t8122_pstate_cap=5 (experiment, 2026-11-18):
#    Aurora caps the M3 GPU at state 2 (618 MHz) of 8 pending power-management
#    validation; this raises it to the driver's highest admitted state, 5
#    (1056 MHz). The option is named aurora.* since linux#3513 (the old
#    asahi.* name never reached the module). Voltages still come from Apple's
#    table. States 1..=5 are the driver's safe cap (ADT_MAX_PSTATE_LIMIT, run
#    without its thermal limit), which only steps 6..=8 down: at 5 the driver
#    never lowers the GPU when hot; the fan, SMC and SoC protections remain.
#    M3 Airs run state 5 daily (omacom/linux-aurora#164); watch
#    temperatures under sustained 3D load (omacom/linux-aurora#500).
#    States 6..=8 need the thermal-limit series (linux#2203, being replaced
#    by freber/linux t8122-pstate-73-main), which only defaults to them on
#    boards whose SMC lists every SoC die key (the J615 today).
#    Remove if the GPU hangs, or once upstream raises the default.
#
# The J504 GPU no longer needs m1n1 opt-in lines: aura#648 (in the pinned
# aura) gives every T8122 board the M3 graphics defaults.
#
# The J504 swap-timestamp patch is gone: aurora-silicon/linux#4410 is in the
# pinned kernel.
#
# After removing one, check that aura still boots: a broken aura is recovered
# from macOS by restoring m1n1/boot.bin.old on the ESP.
{ config, inputs, ... }:

let
  upstream = inputs.aurora;
in
{
  imports = [
    ./hardware.nix
    ./configuration.nix
    ../../modules/nixos/common
    ../../modules/nixos/desktop
    # Aurora: M3 (J504) GPU and display, on its own nixpkgs and
    # nixos-apple-silicon pins so its binary cache applies.
    upstream.inputs.apple-silicon.nixosModules.default
    "${upstream}/modules/aurora.nix"
    "${upstream}/modules/installed.nix"
  ];

  nixpkgs.overlays = [
    upstream.inputs.apple-silicon.overlays.default
    (import "${upstream}/overlay.nix")
  ];

  # Hardware stack only: niri and the dux greeter stay the desktop.
  aurora = {
    desktop = "minimal";
    update.flake = "${config.users.users.guillaume.home}/nixos#guillaume-asahi";

    # Aurora leaves sshd off by default; startAtBoot also opens its ports (#708).
    openssh.startAtBoot = true;
  };
}
