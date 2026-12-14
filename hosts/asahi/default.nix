# 14" M3 MacBook Pro (J504) on nixos-aurora.
#
# Temporary workarounds, each to remove once its fix is upstream (status as
# of 2026-12-14):
#
# 1. configuration.nix, j504-swap-timestamps: 120 Hz instead of 60 fps on the
#    internal panel. Remove when aurora-silicon/linux#4410 (merged on main
#    2026-12-06, same change as the patch) is in the pinned kernel: the patch
#    then fails to apply.
# 2. configuration.nix, aurora.t8122_pstate_cap=5 (experiment, 2026-11-18):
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
# After removing one, check the panel (niri msg outputs, a vsynced app at
# ~120 fps) and that aura still boots: a broken aura is recovered from macOS
# by restoring m1n1/boot.bin.old on the ESP.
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
  aurora.desktop = "minimal";
  aurora.update.flake = "${config.users.users.guillaume.home}/nixos#guillaume-asahi";

  # Aurora leaves sshd off and port 22 closed by default.
  aurora.openssh.startAtBoot = true;
  services.openssh.openFirewall = true;
}
