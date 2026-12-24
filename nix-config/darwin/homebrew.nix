{...}: {
  homebrew = {
    enable = true;
    brews = [
      "mas"
      "sst/tap/sst" # sst
      "opencode"
      "ripgrep" # required by opencode
      "datadog-labs/pack/pup"
      "mole" # mac deep clean/optimize CLI

      # dependencies
      "pkg-config"
      "cairo"
      "pango"
      "libpng"
      "jpeg"
      "giflib"
      "librsvg"
      "git-xargs"
      "redis/tap/riot"
    ];
    casks = [
      "hammerspoon"
      # "the-unarchiver"
      "nikitabobko/tap/aerospace" # tiling window manager
      # "spotify"

      # communication
      # "microsoft-teams"
      # "zoom"
      "discord"

      # development
      # "postman"
      # "zed"
      # "cursor"
      "ghostty"
      "orbstack"
      # "visual-studio-code"
      # "wireshark"
      "dbeaver-community"
      "redis-insight"
      # "claude-code"
      # "flutter"
      # "proxyman"
      "bruno"
      "viscosity" # VPN Client
      "codex"
      "ngrok"
      "circleci-public/circleci/circleci@next"

      # productivity
      "raycast"
      "termius" # SSH Manager

      # streaming
      # "obs"
      "cleanshot"
    ];
    masApps = {
      "Apple Configurator" = 1037126344;
      "PDFgear" = 6469021132;
      "Goodnotes" = 1444383602;
      "Tailscale" = 1475387142;
      "Slack" = 803453959;
    };
    taps = [
      # custom
      "nikitabobko/tap"
      "sst/tap"
      "redis/tap"
      "datadog-labs/pack"
      "circleci-public/circleci"
    ];
    onActivation = {
      cleanup = "zap";
      upgrade = false;
      autoUpdate = false;
    };
  };
}
