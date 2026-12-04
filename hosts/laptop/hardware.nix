{ lib, ... }:
{
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  # Pulls in linux-firmware. Without it the rtw88_8821ce wifi chip has no
  # firmware blob to load and never probes (no wlan device at all), and
  # Bluetooth/i915 DMC/ethernet firmware are silently missing too.
  hardware.enableRedistributableFirmware = true;

  # Optimus laptop: Intel drives the panel, the Nvidia dGPU is offload-only.
  # Without this, the dGPU falls back to nouveau, which null-derefs in
  # nvkm_gr_units on this chip as soon as niri probes it.
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    # Proprietary module: the open one (620.73.04) wedged on GPU VA-space
    # mapping errors (gpu_vaspace.c _gvaspaceMappingInsert) mid-game.
    open = false;
    powerManagement.enable = true;
    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };
}
