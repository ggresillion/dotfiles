{
  config,
  pkgs,

  lib,
  ...
}:
{
  imports = [ ../../modules/home ];

  # Nix-only CLI packages (everything else is managed by homebrew in hosts/mac)
  home.packages = with pkgs; [
    bat
    eza
    fd
    btop
    yazi
    helix
  ];

  # OmniWM (window manager) config, symlinked out of the store so OmniWM can write to it
  xdg.configFile."omniwm/settings.luau".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/modules/home/config/omniwm/settings.luau";

  # Karabiner-Elements config, symlinked out of the store so Karabiner can write to it
  xdg.configFile."karabiner/karabiner.json".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/modules/home/config/karabiner/karabiner.json";

  # LinearMouse config, symlinked out of the store so LinearMouse can write to it
  home.file."Library/Application Support/linearmouse/linearmouse.json".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/modules/home/config/linearmouse/linearmouse.json";

  # Remove stale symlink left by older home-manager before copyApps creates real dir
  home.activation.removeHomeManagerAppsLink = lib.hm.dag.entryBefore [ "copyApps" ] ''
    if [ -L "$HOME/Applications/Home Manager Apps" ]; then
      $DRY_RUN_CMD rm "$HOME/Applications/Home Manager Apps"
    fi
  '';
}
