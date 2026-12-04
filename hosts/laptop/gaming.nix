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

  # ThrottleStop equivalent. The CPU thermal-throttles hard (pinned at base
  # clock ~80°C). Undervolt is not BIOS-locked (verified with `undervolt --read`).
  boot.kernelModules = [ "msr" ];
  services.undervolt = {
    enable = true;
    coreOffset = -100; # mV, core and cache must match
    uncoreOffset = -100;
    p1 = {
      limit = 60;
      window = 28;
    };
    p2 = {
      limit = 78;
      window = 0.00244;
    };
    temp = 100; # TCC offset 0: throttle only at TjMax
  };

  # ThrottleStop "BD PROCHOT" untick: stop the EC/dGPU from forcing the CPU
  # down to ~800 MHz. The CPU's own 100°C protection still applies.
  systemd.services.disable-bd-prochot = {
    description = "Disable BD PROCHOT";
    wantedBy = [
      "multi-user.target"
      "post-resume.target"
    ];
    after = [
      "undervolt.service"
      "post-resume.target"
    ];
    serviceConfig.Type = "oneshot";
    path = [
      pkgs.msr-tools
      pkgs.kmod
    ];
    script = ''
      modprobe msr
      v=$(rdmsr -d 0x1FC)
      wrmsr -a 0x1FC $(( v & ~1 ))
    '';
  };

  # ideapad_acpi fan_mode: 0 super silent, 1 standard, 4 max cooling.
  # Made writable so gamemode (running as user) can switch it.
  systemd.tmpfiles.rules = [
    "z /sys/bus/platform/devices/VPC2004:00/fan_mode 0666 - - -"
  ];

  programs.gamemode = {
    enable = true;
    settings = {
      general.renice = 10;
      custom = {
        start = "${pkgs.bash}/bin/sh -c 'echo 4 > /sys/bus/platform/devices/VPC2004:00/fan_mode; ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set performance'";
        end = "${pkgs.bash}/bin/sh -c 'echo 0 > /sys/bus/platform/devices/VPC2004:00/fan_mode; ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set balanced'";
      };
    };
  };

  environment.systemPackages = with pkgs; [
    mangohud
    winetricks
    protontricks
    msr-tools
  ];
}
