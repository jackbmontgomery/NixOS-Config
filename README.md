# NixOS-Config

Personal NixOS configuration files

This is based on the NixOS-Config from
[poligle](https://github.com/poligle/Nihil-Shell)

## Layout

```text
flake.nix
hosts/<name>/
  default.nix           system entry: hardware quirks for this machine only
  home.nix              home-manager entry
  hardware-configuration.nix
modules/                shared system config (core, boot, desktop, network, stylix)
home/                   home-manager modules (terminal, desktop, hyprland,
                        waybar, dev, apps, nvim/)
```

## Fresh Install Checklist

- Clone to `~/NixOS-Config`
- `nixos-generate-config` and replace `hosts/<name>/hardware-configuration.nix`
- Provision `/etc/nixos/secrets/eduroam.env` with `EDUROAM_PASSWORD=...`
- Log into: Mozilla/Zen, Obsidian (sync), `gh auth login`, `tailscale up`,
  NordPass
