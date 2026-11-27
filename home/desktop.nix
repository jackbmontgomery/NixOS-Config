# Desktop environment pieces: theming, notifications, launcher, file manager
# glue, and launcher-entry cleanup. The window manager itself is hyprland.nix
# and the bar is waybar.nix.
{
  config,
  pkgs,
  lib,
  ...
}: let
  hidden = name: {
    text = ''
      [Desktop Entry]
      Type=Application
      Name=${name}
      NoDisplay=true
    '';
  };

  # Serialised launch so mashing the keybind can't open two instances
  wofi-open = pkgs.writeShellScriptBin "wofi-open" ''
    exec 9>"''${XDG_RUNTIME_DIR:-/tmp}/wofi.lock"
    if ! ${pkgs.util-linux}/bin/flock -n 9; then
        exit 0
    fi
    exec ${pkgs.wofi}/bin/wofi --show drun
  '';
in {
  # sound-theme-freedesktop provides the event sounds enabled in the GTK
  # config below
  home.packages = [
    wofi-open
    pkgs.sound-theme-freedesktop
  ];

  gtk = {
    enable = true;

    iconTheme = {
      name = "Colloid-Dark";
      package = pkgs.colloid-icon-theme;
    };

    gtk3.extraConfig = {
      gtk-toolbar-style = "GTK_TOOLBAR_ICONS";
      gtk-toolbar-icon-size = "GTK_ICON_SIZE_LARGE_TOOLBAR";
      gtk-button-images = 0;
      gtk-menu-images = 0;
      gtk-enable-event-sounds = 1;
      gtk-enable-input-feedback-sounds = 0;
      gtk-xft-antialias = 1;
      gtk-xft-hinting = 1;
      gtk-xft-hintstyle = "hintslight";
      gtk-xft-rgba = "rgb";
    };

    gtk4.extraConfig = {
      gtk-toolbar-style = "GTK_TOOLBAR_ICONS";
      gtk-toolbar-icon-size = "GTK_ICON_SIZE_LARGE_TOOLBAR";
      gtk-button-images = 0;
      gtk-menu-images = 0;
      gtk-enable-event-sounds = 1;
      gtk-enable-input-feedback-sounds = 0;
      gtk-xft-antialias = 1;
      gtk-xft-hinting = 1;
      gtk-xft-hintstyle = "hintslight";
      gtk-xft-rgba = "rgb";
    };
  };

  dconf.settings."org/gtk/settings/file-chooser".window-size =
    lib.hm.gvariant.mkTuple [(lib.gvariant.mkInt32 960) (lib.gvariant.mkInt32 900)];

  fonts.fontconfig.enable = false;

  # Notifications
  services.dunst = {
    enable = true;
    package = pkgs.dunst;

    settings = {
      global = {
        # Progress bar
        progress_bar = true;
        progress_bar_height = 12;
        progress_bar_frame_width = 0;
        progress_bar_min_width = 200;
        progress_bar_max_width = 280;
        progress_bar_corner_radius = 6;

        # Positioning and geometry
        follow = "mouse";
        indicate_hidden = true;
        offset = "10x10";

        # Separators and borders
        separator_height = 1;
        padding = 12;
        horizontal_padding = 14;
        frame_width = 0;

        # Text and typography
        line_height = 0;
        markup = "full";
        alignment = "left";
        vertical_alignment = "center";
        word_wrap = true;
        stack_duplicates = true;

        # Visual style
        corner_radius = 10;
        timeout = 5;

        # Native icon configuration for NixOS
        min_icon_size = 16;
        max_icon_size = 32;
        text_icon_padding = 6;
        icon_theme = "Colloid-Dark";

        icon_path = let
          iconDir = "${pkgs.colloid-icon-theme}/share/icons/Colloid-Dark";
        in
          lib.mkForce "${iconDir}/status/16:${iconDir}/status/24:${iconDir}/apps/scalable:${iconDir}/apps/22:${iconDir}/devices/16:${iconDir}/devices/24:${iconDir}/actions/16:${iconDir}/actions/24";
      };
    };
  };

  # Launcher
  stylix.targets.wofi.enable = false;
  programs.wofi = {
    enable = true;

    settings = {
      show = "drun";
      prompt = "...";
      layer = "top";
      term = "kitty";
      normal_window = true;
      width = 700;
      height = 250;
      # Layout structure
      columns = 6;
      orientation = "vertical";
      halign = "fill";
      line_wrap = "off";
      dynamic_lines = false;
      # Image and icon options
      allow_images = true;
      image_size = 64;
      # UI adjustments and behaviors
      hide_scroll = true;
      no_actions = true;
      sort_order = "alphabetical";
      filter_rate = 100;
      # Keyboard shortcuts
      key_expand = "Tab";
      key_exit = "Escape";
    };

    style = ''
      #window
      {
          background-color: ${config.lib.stylix.colors.withHashtag.base00};
          border: 20px transparent;
          border-radius: 0px;
      }
      #outer-box
      {
          padding: 10px;
      }
      #input
      {
          background-color: ${config.lib.stylix.colors.withHashtag.base01};
          padding: 4px 8px;
      }
      #inner-box
      {
          margin: 10px;
      }
      #img
      {
          margin: 20px;
      }
      #text
      {
          display: none;
          font-size: 0px;
          color: transparent;
          padding: 0;
          margin: 0;
      }
      #entry
      {
          padding: 1px;
          opacity: 1;
          outline: none;
      }
      #entry:selected
      {
          background-color: transparent;
          opacity: 1;
          outline: none;
          box-shadow: none;
      }
    '';
  };

  # Thunar opens kitty as its terminal
  xdg.dataFile."xfce4/helpers/kitty.desktop".text = ''
    [Desktop Entry]
    Version=1.0
    Type=X-XFCE-Helper
    Encoding=UTF-8
    NoDisplay=true
    Name=Kitty
    Icon=kitty
    X-XFCE-Category=TerminalEmulator
    X-XFCE-Binaries=kitty;
    X-XFCE-Commands=kitty;
    X-XFCE-CommandsWithParameter=kitty -e %s;
  '';

  xdg.configFile."xfce4/helpers.rc".text = ''
    TerminalEmulator=kitty
  '';

  # Hide unwanted launcher entries by overriding them in the user's
  # applications dir (~/.local/share/applications), which takes precedence.
  xdg.dataFile = {
    "applications/kitty-open.desktop" = hidden "kitty URL Launcher";
    "applications/btop.desktop" = hidden "btop";
    "applications/org.freedesktop.Xwayland.desktop" = hidden "Xwayland";
    "applications/xdg-desktop-portal-gtk.desktop" = hidden "Portal";
    "applications/nixos-manual.desktop" = hidden "NixOS Manual";
    "applications/uuctl.desktop" = hidden "uuctl";
    "applications/nvim.desktop" = hidden "Neovim wrapper";
    "applications/vim.desktop" = hidden "Vim wrapper";
    "applications/nm-applet.desktop" = hidden "NetworkManager Applet";
    "applications/nm-connection-editor.desktop" = hidden "Advanced Network Configuration";
    "applications/blueman-adapters.desktop" = hidden "Bluetooth Adapters";
    "applications/blueman-manager.desktop" = hidden "Bluetooth Manager";
    "applications/org.pulseaudio.pavucontrol.desktop" = hidden "Volume Control";
    "applications/thunar-bulk-rename.desktop" = hidden "Bulk Rename";
    "applications/thunar-settings.desktop" = hidden "Thunar Preferences";
    "applications/thunar-volman-settings.desktop" = hidden "Removable Drives and Media";
    "applications/julia.desktop" = hidden "Julia";
    "applications/org.pwmt.zathura.desktop" = hidden "Zathura";

    # Qt theming tools (pulled in by Stylix)
    "applications/kvantummanager.desktop" = hidden "Kvantum Manager";
    "applications/qt5ct.desktop" = hidden "Qt5 Settings";
    "applications/qt6ct.desktop" = hidden "Qt6 Settings";

    # KiCad
    "applications/org.kicad.bitmap2component.desktop" = hidden "KiCad Bitmap2Component";
    "applications/org.kicad.eeschema.desktop" = hidden "KiCad Eeschema";
    "applications/org.kicad.gerbview.desktop" = hidden "KiCad Gerbview";
    "applications/org.kicad.pcbcalculator.desktop" = hidden "KiCad PCB Calculator";
    "applications/org.kicad.pcbnew.desktop" = hidden "KiCad PCBNew";
  };
}
