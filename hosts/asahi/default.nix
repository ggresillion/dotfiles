# 14" M3 MacBook Pro (J504) on nixos-aurora.
#
# Temporary workarounds, each to remove once its fix is upstream (status as
# of 2026-11-26):
#
# 1. aurora-pr.nix: kernel aurora-silicon/linux main (#3114, merged) and
#    aura#290, the J504 display and GPU support. Without them the Mac boots
#    on simpledrm. Remove when #290 is merged and the channel-testing pins
#    carry both: import inputs.aurora directly again (see the let block below).
# 2. configuration.nix, m1n1ExtraOptions: aura#290 leaves the J504 GPU off by
#    default because its power model is a stand-in worked out on the J613
#    (M3 Air), not measured on the J504; these lines opt in to the same model
#    the J504 used before. Once aura#369 is pinned, adding
#    chosen.asahi,t8122-gpu-fuse-leakage=1 takes the leakage from this die's
#    fuse. Remove when aura reads the J504's power inputs from the machine and
#    turns its GPU on by default.
# 3. configuration.nix, j504-swap-timestamps: 120 Hz instead of 60 fps on the
#    internal panel. Remove when aurora-silicon/linux#2805 is in the pinned
#    kernel: it stamps swaps from the record's .promotion bit (set on the
#    J504) and drops the swap_timestamps field, so the patch then fails to
#    apply.
# 4. configuration.nix, t8122-pstate-cap-5 (experiment, 2026-11-18): Aurora
#    caps the M3 GPU at state 2 (618 MHz) of 8 pending power-management
#    validation; this makes the driver's highest admitted state, 5
#    (1056 MHz), the default. The asahi.t8122_pstate_cap option cannot do it:
#    the module was renamed aurora, so its dotted option name is cut at load
#    ("unknown parameter 'asahi' ignored"). Voltages still come from Apple's
#    table. States 1..=5 are the driver's safe cap (ADT_MAX_PSTATE_LIMIT, run
#    without its thermal limit), which only steps 6..=8 down: at 5 the driver
#    never lowers the GPU when hot; the fan, SMC and SoC protections remain.
#    M3 Airs run state 5 daily (omacom/linux-aurora#164); watch
#    temperatures under sustained 3D load (omacom/linux-aurora#500).
#    Remove if the GPU hangs, or once upstream raises the default or the
#    option reaches the module again.
#
# After removing one, check the panel (niri msg outputs, a vsynced app at
# ~120 fps) and that aura still boots: a broken aura is recovered from macOS
# by restoring m1n1/boot.bin.old on the ESP.
{ config, inputs, ... }:

let
  upstream = inputs.aurora;
  # Aurora with the J504 kernel and aura PRs (see aurora-pr.nix).
  aurora = import ./aurora-pr.nix {
    pkgs = upstream.inputs.nixpkgs.legacyPackages.aarch64-linux;
    src = upstream;
  };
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
    "${aurora}/modules/aurora.nix"
    "${aurora}/modules/installed.nix"
  ];

  nixpkgs.overlays = [
    upstream.inputs.apple-silicon.overlays.default
    (import "${aurora}/overlay.nix")
  ];

  # Hardware stack only: niri and the dux greeter stay the desktop.
  aurora.desktop = "minimal";
  aurora.update.flake = "${config.users.users.guillaume.home}/nixos#guillaume-asahi";

  # Aurora leaves sshd off and port 22 closed by default.
  aurora.openssh.startAtBoot = true;
  services.openssh.openFirewall = true;
}
