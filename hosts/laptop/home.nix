{ pkgs, ... }:

{
  imports = [
    ../../modules/home
    ../../modules/home/desktop
    ../../modules/home/apps.nix
  ];

  # Same everyday extras as the desktop, minus the AMD-specific monitoring
  # tools (amdgpu_top): this GPU is Intel+Nvidia, so
  # nvtop (all GPU families) is kept.
  home.packages = with pkgs; [
    vesktop
    gocryptfs
    nvtop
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
