# Media server: Jellyfin + request/download automation.
#   Moonfin (TV) -> Jellyfin + Moonbase plugin -> Seerr -> Radarr (movies) / Sonarr (TV) -> Prowlarr -> qBittorrent
#
# Library:   /mnt/hdd/Movies, /mnt/hdd/TV Shows
# Downloads: /mnt/hdd/Downloads/{complete,incomplete}
#
# Radarr, Sonarr and qBittorrent run as guillaume because the library lives on the
# NTFS HDD (mounted uid=1000, see storage.nix), where Unix permissions don't apply.
{ pkgs, ... }:

{
  services = {
    jellyfin = {
      enable = true; # http://<lan-ip>:8096
      openFirewall = true;
    };

    seerr = {
      enable = true; # http://<lan-ip>:5055
      openFirewall = true; # reachable from the TV / Moonfin plugin
    };

    radarr = {
      enable = true; # http://localhost:7878
      user = "guillaume";
      group = "users";
    };

    sonarr = {
      enable = true; # http://localhost:8989
      user = "guillaume";
      group = "users";
    };

    prowlarr.enable = true; # http://localhost:9696
    jackett.enable = true; # http://localhost:9117 (superseded by Prowlarr)

    qbittorrent = {
      enable = true; # http://localhost:8080 (temp admin password in journal)
      user = "guillaume";
      group = "users";
      extraArgs = [ "--confirm-legal-notice" ];
    };
  };

  # Deezer downloader web UI: http://localhost:5000 -> /mnt/hdd/Music
  # The ARL cookie stays out of the store: put `DEEZER_COOKIE_ARL=<arl>` in
  # /var/lib/deezer-downloader/arl.env (root-owned, mode 600).
  systemd.services.deezer-downloader =
    let
      config = pkgs.writeText "deezer-downloader.ini" ''
        [mpd]
        use_mpd = False
        host = localhost
        port = 6600
        music_dir_root = /mnt/hdd/Music

        [download_dirs]
        base = /mnt/hdd/Music
        songs = %(base)s/songs
        albums = %(base)s/albums
        zips = %(base)s/zips
        playlists = %(base)s/playlists
        youtubedl = %(base)s/youtube-dl

        [debug]
        command = journalctl -u deezer-downloader -n 100 --output cat

        [http]
        host = 127.0.0.1
        port = 5000
        url_prefix =
        api_root = %(url_prefix)s
        static_root = %(url_prefix)s/static

        [proxy]
        server =

        [threadpool]
        workers = 4

        [deezer]
        cookie_arl = set-via-DEEZER_COOKIE_ARL
        quality = mp3

        [youtubedl]
        command = ${pkgs.lib.getExe pkgs.yt-dlp}
      '';
    in
    {
      description = "Deezer downloader web UI";
      wantedBy = [ "multi-user.target" ];
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      unitConfig.RequiresMountsFor = "/mnt/hdd";
      path = [ pkgs.systemd ];
      serviceConfig = {
        ExecStart = "${pkgs.lib.getExe pkgs.deezer-downloader} --config ${config}";
        EnvironmentFile = "-/var/lib/deezer-downloader/arl.env";
        StateDirectory = "deezer-downloader";
        User = "guillaume";
        Group = "users";
        Restart = "on-failure";
      };
    };
}
