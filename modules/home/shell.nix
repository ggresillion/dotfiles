{
  config,
  pkgs,
  inputs,
  ...
}:
{
  home = {
    packages =
      with pkgs;
      [
        ripgrep
        fzf
        jq
      ]
      ++ pkgs.lib.optionals (!pkgs.stdenv.hostPlatform.isDarwin) [
        inputs.nixwrap.packages.${pkgs.stdenv.hostPlatform.system}.wrap
      ];

    # Hides "Last login" and "You have mail" in terminals that start through login(1)
    file.".hushlogin" = pkgs.lib.mkIf pkgs.stdenv.hostPlatform.isDarwin { text = ""; };

    # New WezTerm window without a cold process spawn, bound to Cmd+T in OmniWM
    file."scripts/open-wezterm-window.sh" = pkgs.lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      source = ./config/wezterm/open-wezterm-window.sh;
      executable = true;
      force = true;
    };
  };

  programs = {
    # Direnv
    direnv = {
      enable = true;
      silent = true;
      config = {
        global = {
          load_dotenv = true;
        };
      };
    };

    # Nushell
    nushell = {
      enable = true;
      loadSessionVariables = true;
      # Aliases (nushell syntax)
      shellAliases = {
        g = "git";
        d = "docker";
        dc = "docker compose";
        nrs =
          if pkgs.stdenv.hostPlatform.isDarwin then
            "sudo /run/current-system/sw/bin/darwin-rebuild switch --flake ${config.home.homeDirectory}/nixos#(hostname)"
          else
            "sudo nixos-rebuild switch --flake ${config.home.homeDirectory}/nixos#(hostname)";
        nrt =
          if pkgs.stdenv.hostPlatform.isDarwin then
            "darwin-rebuild build --flake ${config.home.homeDirectory}/nixos#(hostname)"
          else
            "sudo nixos-rebuild test --flake ${config.home.homeDirectory}/nixos#(hostname)";
        nfu = "nix flake update --flake ${config.home.homeDirectory}/nixos";
        nd = "nix develop path:. --command $env.SHELL";
      };
    };

    # Shell integrations — init scripts are generated at build time into config.nu
    starship.enable = true;
    zoxide.enable = true;
    carapace = {
      enable = true;
      environment.CARAPACE_BRIDGES = "zsh,fish,bash";
    };

    # Zellij
    zellij = {
      enable = true;
    };

    # Tmux
    tmux = {
      enable = true;
      plugins = with pkgs.tmuxPlugins; [ tmux-which-key ];
      extraConfig = builtins.readFile ./config/tmux/tmux.conf;
    };

    # Git
    git = {
      enable = true;
    };

    # Neovim
    neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
      package = pkgs.neovim-unwrapped;
      extraPackages = with pkgs; [
        python3
        gcc
        tree-sitter
        nixd
        nixfmt
        lua-language-server
        gopls
        gofumpt
        gotools
        golangci-lint
        golangci-lint-langserver
        typescript-language-server
      ];
    };

    # WezTerm — package managed by homebrew on darwin
    wezterm = pkgs.lib.mkIf (!pkgs.stdenv.hostPlatform.isDarwin) {
      enable = true;
    };
  };

  xdg.configFile = {
    "nushell/autoload".source = ./config/nushell/autoload;

    # Starship
    "starship.toml" = {
      source = ./config/starship/starship.toml;
      force = true;
    };

    # Zellij
    "zellij".source = ./config/zellij;

    # Tmux
    "tmux/which-key.yaml".source = ./config/tmux/which-key.yaml;

    # Git
    "git/config".source = ./config/git/config;

    # Neovim
    "nvim/init.lua" = {
      source = ./config/nvim/init.lua;
      force = true;
    };
    "nvim/lua" = {
      source = ./config/nvim/lua;
      force = true;
    };
    "nvim/colors" = {
      source = ./config/nvim/colors;
      force = true;
    };
    "nvim/snippets" = {
      source = ./config/nvim/snippets;
      force = true;
    };

    # WezTerm
    "wezterm/wezterm.lua" = {
      source = ./config/wezterm/wezterm.lua;
      force = true;
    };

    # Rio — package managed by homebrew, darwin only
    "rio/config.toml" = pkgs.lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      source = ./config/rio/config.toml;
    };
    "rio/themes" = pkgs.lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      source = ./config/rio/themes;
    };

    "tridactyl/tridactylrc".source = ./config/tridactyl/tridactylrc;
    "tridactyl/zen-paths.js".source = ./config/tridactyl/zen-paths.js;
    "tridactyl/zen-paths.py".source = ./config/tridactyl/zen-paths.py;
  };
}
