{
  config,
  pkgs,

  lib,
  ...
}:
{
  imports = [ ../../modules/home ];

  home = {
    # Nix-only CLI packages (everything else is managed by homebrew in hosts/mac)
    packages = with pkgs; [
      bat
      eza
      fd
      btop
      yazi
      helix
    ];

    # LinearMouse config, symlinked out of the store so LinearMouse can write to it
    file."Library/Application Support/linearmouse/linearmouse.json".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/modules/home/config/linearmouse/linearmouse.json";

    # Remove stale symlink left by older home-manager before copyApps creates real dir
    activation.removeHomeManagerAppsLink = lib.hm.dag.entryBefore [ "copyApps" ] ''
      if [ -L "$HOME/Applications/Home Manager Apps" ]; then
        $DRY_RUN_CMD rm "$HOME/Applications/Home Manager Apps"
      fi
    '';
  };

  # Start LinearMouse at login
  launchd.agents.linearmouse = {
    enable = true;
    config = {
      ProgramArguments = [
        "/usr/bin/open"
        "-a"
        "LinearMouse"
      ];
      RunAtLoad = true;
    };
  };

  xdg.configFile = {
    # OmniWM (window manager) config, symlinked out of the store so OmniWM can write to it
    "omniwm/settings.luau".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/modules/home/config/omniwm/settings.luau";
    "omniwm/init.luau".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/modules/home/config/omniwm/init.luau";

    # Karabiner-Elements config, symlinked out of the store so Karabiner can write to it
    "karabiner/karabiner.json".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/modules/home/config/karabiner/karabiner.json";
  };
}
