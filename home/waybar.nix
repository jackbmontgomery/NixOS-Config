{
  config,
  pkgs,
  lib,
  isLaptop,
  ...
}: let
  wifi-toggle = pkgs.writeShellScript "wifi-toggle" ''
    if [ "$(nmcli radio wifi)" = "enabled" ]; then
        nmcli radio wifi off
    else
        nmcli radio wifi on
    fi
  '';

  mic-status = pkgs.writeShellScript "mic-status" ''
    wpctl get-volume @DEFAULT_AUDIO_SOURCE@ \
        | awk '{ if ($0 ~ /MUTED/) print "󰍭  Muted"; else printf "󰍬 %d%%", int($2*100) }'
  '';

  gpu-status = pkgs.writeShellScript "gpu-status" ''
    nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits
  '';
in {
  stylix.targets.waybar.enable = false;
  programs.waybar = {
    enable = true;
    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        mode = "dock";
        height = 40;
        exclusive = true;
        passthrough = false;
        margin-top = 5;
        margin-left = 5;
        margin-right = 5;
        # The third slot in the system cluster is the machine's scarce
        # resource: battery on the laptop, GPU on the desktop
        modules-left =
          [
            "cpu"
            "memory"
          ]
          ++ (
            if isLaptop
            then ["battery"]
            else ["custom/gpu"]
          )
          ++ [
            "network"
            "bluetooth"
          ];
        modules-center = ["hyprland/workspaces"];
        modules-right =
          [
            "wireplumber"
            "custom/microphone"
          ]
          ++ lib.optionals isLaptop ["backlight"]
          ++ [
            "clock"
            "custom/lock"
            "custom/power"
          ];

        "hyprland/workspaces" = {
          disable-scroll = false;
          all-outputs = false;
          format = "{icon}";
          format-icons = {
            default = "●";
          };
          persistent-workspaces = {
            "*" = [1 2 3 4];
          };
        };

        clock = {
          tooltip = false;
          interval = 60;
          format = "{:%H:%M - %A %d %B}";
        };

        wireplumber = {
          tooltip = false;
          scroll-step = 5;
          format = "{icon}   {volume}%";
          format-muted = "󰝟 Muted";
          format-icons = [
            ""
            ""
            ""
          ];
          on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          on-click-right = "pavucontrol";
        };

        "custom/microphone" = {
          tooltip = false;
          exec = "${mic-status}";
          interval = 2;
          signal = 1;
          return-type = "text";
          on-click = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
          on-click-right = "pavucontrol";
        };

        backlight = {
          tooltip = false;
          format = "󰃠  {percent}%";
          scroll-step = 5;
        };

        cpu = {
          interval = 2;
          format = "  {usage}%";
        };

        memory = {
          interval = 2;
          format = "   {}%";
          format-alt = "   {used} GiB";
        };

        network = {
          tooltip = false;
          format-wifi = "󱚽  {essid}";
          format-ethernet = "󰈀  wired";
          format-disconnected = "󰖪  off";
          on-click = "${wifi-toggle}";
          on-click-right = "nm-connection-editor";
        };

        bluetooth = {
          tooltip = false;
          format = "󰂯";
          format-disabled = "󰂲  off";
          format-connected = "󰂱  {device_alias}";
          on-click = "rfkill toggle bluetooth";
          on-click-right = "blueman-manager";
        };

        battery = {
          tooltip = false;
          interval = 10;
          format = "{icon} {capacity}%";
          format-alt = "{icon} {capacity}% - {time}";
          format-icons = [
            "󰂃"
            "󰁺"
            "󰁻"
            "󰁼"
            "󰁽"
            "󰁾"
            "󰁿"
            "󰂀"
            "󰂁"
            "󰂂"
            "󰁹"
          ];
        };

        "custom/gpu" = {
          tooltip = false;
          exec = "${gpu-status}";
          interval = 2;
          return-type = "text";
          format = "󰢮  {}%";
        };

        "custom/lock" = {
          format = "";
          tooltip = false;
          on-click = "hyprlock";
        };

        "custom/power" = {
          format = "";
          tooltip = false;
          on-click = "systemctl poweroff";
        };
      };
    };
    # Modules are visually clustered into pills: each cluster has a left end,
    # optional middles, and a right end. Which module sits at an end differs
    # between laptop and desktop (battery/backlight close their clusters on
    # the laptop).
    style = let
      pillLeft = ''
        border-radius: 0.5rem 0 0 0.5rem;
        padding-left: 1rem;
        padding-right: 0.45rem;
      '';
      pillMid = ''
        border-radius: 0;
        padding-left: 0.45rem;
        padding-right: 0.45rem;
      '';
      pillRight = ''
        border-radius: 0 0.5rem 0.5rem 0;
        padding-left: 0.45rem;
        padding-right: 1rem;
        margin-right: 1rem;
      '';
    in ''
      @define-color text      ${config.lib.stylix.colors.withHashtag.base05};
      @define-color surface0  ${config.lib.stylix.colors.withHashtag.base00};
      @define-color surface1  ${config.lib.stylix.colors.withHashtag.base03};
      @define-color color1    ${config.lib.stylix.colors.withHashtag.base05};
      @define-color color2    ${config.lib.stylix.colors.withHashtag.base0C};
      @define-color color3    ${config.lib.stylix.colors.withHashtag.base08};
      @define-color color4    ${config.lib.stylix.colors.withHashtag.base0B};
      @define-color color5    ${config.lib.stylix.colors.withHashtag.base0A};
      @define-color color6    ${config.lib.stylix.colors.withHashtag.base0D};
      * {
          border: none;
          border-radius: 0;
          font-family: ${config.stylix.fonts.sansSerif.name};
          font-weight: bold;
          font-size: 20px;
          min-height: 0;
      }
      window#waybar
      {
          background: alpha(@surface0, 0.75);
          color: @text;
          border-radius: 10px;
      }
      #workspaces,
      #clock,
      #wireplumber,
      #custom-microphone,
      #backlight,
      #cpu,
      #memory,
      #custom-gpu,
      #network,
      #bluetooth,
      #battery,
      #custom-lock,
      #custom-power
      {
          color: @color1;
          background-color: alpha(@surface0, 0.75);
          padding: 0.22rem 0.4rem;
          margin-top: 5px;
          margin-bottom: 5px;
          margin-left: 0;
          margin-right: 0;
          box-shadow: none;
          border: none;
      }
      #workspaces
      {
          border-radius: 0.5rem;
          margin-left: 1rem;
          padding: 0 0.35rem;
      }
      #workspaces button
      {
          color: @surface1;
          border-radius: 0.7rem;
          padding: 0 0.35rem;
          margin: 0;
      }
      #workspaces button label
      {
          font-size: 22px;
      }
      #workspaces button.active
      {
          color: @color1;
      }
      #workspaces button:hover
      {
          color: @color2;
      }
      #clock
      {
          border-radius: 0.7rem;
          padding: 0.38rem 0.8rem;
          margin-right: 1rem;
      }

      #cpu { ${pillLeft} }
      #memory { ${pillMid} }
      #battery { ${pillRight} }
      #custom-gpu { ${pillRight} }
      #battery.charging { color: @color4; }
      #battery.warning:not(.charging) { color: @color3; }

      #network { ${pillLeft} }
      #bluetooth { ${pillRight} }

      #wireplumber { ${pillLeft} }
      #custom-microphone { ${
        if isLaptop
        then pillMid
        else pillRight
      } }
      #backlight { ${pillRight} }

      #custom-lock
      {
          color: @color6;
          border-radius: 0.5rem;
          padding-left: 0.7rem;
          padding-right: 0.7rem;
          margin-right: 0.4rem;
      }
      #custom-power
      {
          color: @color3;
          border-radius: 0.5rem;
          padding-left: 0.7rem;
          padding-right: 0.7rem;
          margin-right: 0.4rem;
      }
    '';
  };
}
