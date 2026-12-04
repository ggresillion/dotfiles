{ lib, config, ... }:
{
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  # Required by the pinned NVIDIA build below (mkDriver without openSha256).
  nixpkgs.config.nvidia.acceptLicense = true;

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
    # Pinned to 595.99.02. 610+/620.x hit a VA-space mapping bug when VRAM
    # fills up (4 GB GTX 1650 + Diablo IV): the driver livelocks holding the
    # RM lock and every GPU client hangs, open and proprietary module alike.
    # https://github.com/NVIDIA/open-gpu-kernel-modules/issues/1540
    # Diablo IV refuses drivers < 595.71, so 595 is the only usable branch.
    # Revisit once a release ships the fix (upstream PR #1542).
    open = false;
    package = config.boot.kernelPackages.nvidiaPackages.mkDriver {
      version = "595.99.02";
      sha256_64bit = "sha256-6HR3lYv3YwcFSTJL1a1slI66btIQ5EAFs+/4SUD24ew=";
      settingsSha256 = "sha256-GYCcnxfKPrTCrsmd25sMyzfC5cqJQJx0c31haooyTYM=";
      persistencedSha256 = lib.fakeHash;
    };
    # mkDriver without openSha256 ships no GSP firmware; the proprietary
    # module runs fine on Turing without it.
    gsp.enable = false;
    powerManagement.enable = true;
    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };
}
