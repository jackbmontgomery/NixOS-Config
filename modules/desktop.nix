{
  lib,
  pkgs,
  isLaptop,
  ...
}: {
  # Window manager
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    package = pkgs.unstable.hyprland;
    portalPackage = pkgs.unstable.xdg-desktop-portal-hyprland;
  };

  # Login screen
  stylix.targets.regreet.enable = false;
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd 'uwsm start hyprland-uwsm.desktop'";
        user = "greeter";
      };
    };
  };

  # Audio
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  # ThinkPad micmute LED: writable by the user session so mic-led-sync (home)
  # can mirror the mute state
  services.udev.extraRules = lib.mkIf isLaptop ''
    ACTION=="add", SUBSYSTEM=="leds", KERNEL=="platform::micmute", RUN+="${pkgs.coreutils}/bin/chgrp input /sys/class/leds/%k/brightness", RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/leds/%k/brightness"
  '';

  # Files and removable media
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
  };
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  services.libinput.enable = true;
  hardware.graphics.enable = true;

  # Polkit agent, autostarted by Hyprland
  environment.systemPackages = [pkgs.lxqt.lxqt-policykit];
}
