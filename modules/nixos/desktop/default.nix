{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:

# niri desktop with the dux (dms) shell and greeter. The shell itself is set
# up in home-manager (modules/home/desktop).
{
  imports = [
    inputs.dux-greeter.nixosModules.default
    inputs.umbriel.nixosModules.default
  ];

  programs = {
    niri.enable = true;
    # Alternative scrolling compositor, selectable at the greeter.
    umbriel.enable = true;

    dms-greeter = {
      enable = true;
      compositor.name = "niri";
      # Copies the Dux Shell theme and wallpaper into the greeter.
      configHome = config.users.users.guillaume.home;
    };
  };

  services = {
    displayManager.defaultSession = lib.mkForce "umbriel";

    pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };

    power-profiles-daemon.enable = true;
    udisks2.enable = true;
  };

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # Prefer Wayland for electron-based apps (Vesktop, VSCode, etc.)
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  hardware = {
    graphics.enable = true;
    bluetooth.enable = true;
    xpadneo.enable = true;
    # Lets `qmk flash` reach keyboard bootloaders without sudo.
    keyboard.qmk.enable = true;
  };

  environment.systemPackages = [
    pkgs.xwayland-satellite
    pkgs.lxqt.lxqt-policykit
    pkgs.udiskie
  ];
}
