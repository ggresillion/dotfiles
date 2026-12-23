{ lib, ... }:

# Shared by every NixOS host, the headless pi included.
{
  imports = [ ./users.nix ];

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      # GC during builds when free space drops below 5 GiB, until 20 GiB are free.
      min-free = 5 * 1024 * 1024 * 1024;
      max-free = 20 * 1024 * 1024 * 1024;
    };
    optimise.automatic = true;
    gc = {
      automatic = true;
      dates = "daily";
      options = lib.mkDefault "--delete-older-than 3d";
    };
  };
  nixpkgs.config.allowUnfree = true;

  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
    openFirewall = true;
  };

  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "en_US.UTF-8";
}
