{
  config,
  pkgs,
  ...
}: {
  imports = [
    ./apps.nix
    ./desktop.nix
    ./dev.nix
    ./hyprland.nix
    ./terminal.nix
    ./waybar.nix
    ./nvim
  ];

  home = {
    username = "jbm";
    homeDirectory = "/home/jbm";
    stateVersion = "26.05";
  };
  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    # Desktop utilities
    pavucontrol
    networkmanagerapplet
    libnotify
    hyprshot
    hyprpicker
    wl-clipboard
    wev
    # Tools
    zotero
    ripgrep
    btop
    fastfetch
    tree
    unzip
    speedtest-go
    ffmpeg
    pandoc
    typst
    # Toolchains
    rustup
    gcc
    cmake
    gnumake
    claude-code
  ];

  home.file."Wallpapers".source = ../wallpapers;

  # Manually provisioned CPU PJRT plugin for diffsol's JAX backend
  home.sessionVariables.DIFFSOL_JAX_PJRT_PLUGIN = "${config.home.homeDirectory}/.local/share/pjrt/pjrt_c_api_cpu_plugin.so";

  programs.imv = {
    enable = true;
    settings = {
      options = {
        overlay = true;
        overlay_text = "[\${imv_current_index}/\${imv_file_count}] \${imv_current_file##*/}";
      };
    };
  };
}
