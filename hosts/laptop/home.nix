{ pkgs, ... }:

{
  imports = [
    ../../modules/home
    ../../modules/home/desktop
    ../../modules/home/apps.nix
  ];

  # Same everyday extras as the desktop, minus the AMD-specific monitoring
  # tools (amdgpu_top, nvtopPackages.amd): this GPU is Intel+Nvidia, so
  # nvtopPackages.full covers both instead.
  home.packages = with pkgs; [
    vesktop
    gocryptfs
    nvtopPackages.full
    tor-browser
    qbittorrent
    caprine
    opencode
    mpvpaper
    ncdu
    file
    deezer-tui
    websocat
    faugus-launcher
  ];
}
