{ pkgs, ... }:

let
  # Vicinae script commands for the reboot helpers in ./reboot.nix.
  vicinaeScript = title: command: {
    executable = true;
    force = true;
    text = ''
      #!/usr/bin/env bash
      # @vicinae.schemaVersion 1
      # @vicinae.title ${title}
      # @vicinae.mode silent

      exec ${command}
    '';
  };
in
{
  imports = [
    ../../modules/home
    ../../modules/home/desktop
    ../../modules/home/apps.nix
    ../../modules/home/extras.nix
    ../../modules/home/gaming.nix
    ../../modules/home/rgb.nix
  ];

  # TEMPORARY: patched with upstream PR #763 (pinned to its commit 27157dc).
  # The Wallpaper Engine asset update of 2026-12-14 broke every particle
  # system ("'SOFTBLEND_DEPTH_SAMPLER' : undeclared identifier", issue #761):
  # scenes render without their particles. Drop this override and go back to
  # plain pkgs.linux-wallpaperengine once the fix is in nixpkgs (the patch
  # will then fail to apply, or #761 is closed).
  # https://github.com/Almamu/linux-wallpaperengine/pull/763
  home.packages = [
    (pkgs.linux-wallpaperengine.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [
        (pkgs.fetchpatch {
          name = "lwpe-pr763-hoisted-includes-in-conditionals.patch";
          url = "https://github.com/AakrishtSP/lwpe-ng/commit/27157dcfe726226682cf527370adefa6b2ddcc3f.patch";
          hash = "sha256-xJoUK0Ek631LyCOnLMhz6iVfit0YigNHiQ8WQen3kYw=";
        })
      ];
    }))
  ];

  xdg.dataFile = {
    "vicinae/scripts/reboot-uefi.sh" = vicinaeScript "Reboot to UEFI" "reboot-uefi";
    "vicinae/scripts/reboot-windows.sh" = vicinaeScript "Reboot to Windows" "reboot-windows";
  };
}
