{
  lib,
  pkgs,
  isLaptop,
  ...
}: {
  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    settings.auto-optimise-store = true;
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };
  systemd.timers.nix-gc.timerConfig.Persistent = true;
  nixpkgs.config.allowUnfree = true;

  time.timeZone = "Africa/Johannesburg";
  i18n.defaultLocale = "en_GB.UTF-8";
  console = {
    font = "Lat2-Terminus16";
    useXkbConfig = true;
  };
  services.xserver.xkb.layout = "us";

  users.users.jbm = {
    isNormalUser = true;
    description = "JBM";
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "input"
    ];
  };

  # ThinkPad fingerprint reader: unlock sudo and hyprlock with a touch
  services.fprintd.enable = isLaptop;
  security.pam.services = lib.mkIf isLaptop {
    sudo.fprintAuth = true;
    hyprlock.fprintAuth = true;
  };
  services.udev.extraRules = lib.mkIf isLaptop ''
    # Keep the fingerprint reader powered
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="06cb", ATTR{idProduct}=="00f9", TEST=="power/control", ATTR{power/control}="on"
  '';

  # Close the lid, suspend (laptop only)
  services.logind.settings.Login = lib.mkIf isLaptop {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
  };

  programs.zsh.enable = true;
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      libx11
      wayland
    ];
  };

  zramSwap.enable = true;

  # YICHIP JLab GO Keys external keyboard: right Win -> right Alt, right Alt ->
  # right Ctrl, so the bottom row matches the ThinkPad layout (left Alt/Win
  # swap is handled via Hyprland kb_options). Keyed to the device, so it is
  # inert unless that keyboard is plugged in.
  services.udev.extraHwdb = ''
    evdev:input:b0003v145Fp02FC*
     KEYBOARD_KEY_700e7=rightalt
     KEYBOARD_KEY_700e6=rightctrl
  '';

  environment = {
    localBinInPath = true;
    systemPackages = with pkgs; [
      wev
      wget
      git
      unzip
      tree
      fastfetch
      btop
      brightnessctl
      playerctl
      trash-cli
      sound-theme-freedesktop
      wl-clipboard
      vim
      tcpdump
      julia-bin
    ];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.hack
    poppins
  ];
}
