{ pkgs, ... }:

# Minimal gaming support, scaled down from hosts/desktop/gaming.nix: no VR,
# no AMD OC/LACT, no gamescope HDR session, no kernel/scheduler tuning — this
# is an Optimus laptop, not a gaming rig. The dGPU is offload-only (see
# hardware.nix), so per-game Steam launch options need `nvidia-offload
# %command%` to actually run on it instead of the Intel iGPU.
{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
  };

  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    mangohud
    winetricks
    protontricks
  ];
}
