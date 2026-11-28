{config, ...}: {
  imports = [
    ./hardware-configuration.nix
    ../../modules
  ];

  services.xserver.videoDrivers = ["amdgpu" "nvidia"];
  hardware.nvidia = {
    open = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };
  programs.nix-ld.libraries = [config.hardware.nvidia.package];

  boot.extraModprobeConfig = ''
    options cfg80211 ieee80211_regdom="ZA"
  '';

  system.stateVersion = "26.05";
}
