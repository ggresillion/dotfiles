{ pkgs, ... }:

# Minimal gaming support, scaled down from hosts/desktop/gaming.nix: no VR,
# no AMD OC/LACT, no gamescope HDR session, no kernel/scheduler tuning — this
# is an Optimus laptop, not a gaming rig. The dGPU is offload-only (see
# hardware.nix): Steam itself is wrapped with the same env vars as
# `nvidia-offload` so every game it launches inherits them and runs on the
# Nvidia GPU by default, no per-game launch options needed.
{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    package = pkgs.steam.override {
      extraEnv = {
        __NV_PRIME_RENDER_OFFLOAD = "1";
        __NV_PRIME_RENDER_OFFLOAD_PROVIDER = "NVIDIA-G0";
        __GLX_VENDOR_LIBRARY_NAME = "nvidia";
        __VK_LAYER_NV_optimus = "NVIDIA_only";
      };
    };
  };

  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    mangohud
    winetricks
    protontricks
  ];
}
