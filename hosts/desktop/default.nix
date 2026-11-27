{config, ...}: {
  imports = [
    ./hardware-configuration.nix
    ../../modules
  ];

  # RTX 5070 (Blackwell): no proprietary kernel module exists, open is mandatory.
  # The AMD iGPU drives the displays; the dGPU is for compute.
  services.xserver.videoDrivers = ["amdgpu" "nvidia"];
  hardware.nvidia = {
    open = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };
  programs.nix-ld.libraries = [config.hardware.nvidia.package];

  # Correct regulatory domain for the AX210; the kernel default is the
  # restrictive "00" world domain. Desktop-only: this machine doesn't travel,
  # and the laptop's firmware handles regulatory per-location on its own.
  # (Note: the AX210 reports a self-managed domain and flags 5 GHz channels
  # "No IR" -- this does NOT block station-mode association, so don't go down
  # that rabbit hole. Weak signal looks identical in the logs. Check
  # `cat /proc/net/wireless` for level/retry/missed-beacon first: anything
  # worse than about -70 dBm is an antenna or placement problem.)
  boot.extraModprobeConfig = ''
    options cfg80211 ieee80211_regdom="ZA"
  '';

  system.stateVersion = "26.05";
}
