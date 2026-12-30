# NixOS-Config

Personal NixOS configuration files

This is based on the NixOS-Config from
[poligle](https://github.com/poligle/Nihil-Shell)

## Layout

```text
flake.nix
hosts/<name>/
  default.nix           system entry
  home.nix              home-manager entry
  hardware-configuration.nix
modules/                shared system config
home/                   home-manager modules 
```

## Fresh Install Checklist

- Clone to `~/NixOS-Config`
- `nixos-generate-config` and replace `hosts/<name>/hardware-configuration.nix`
- Provision `/etc/nixos/secrets/eduroam.env` with `EDUROAM_PASSWORD=...`
- Log into: Mozilla/Zen, Obsidian (sync), `gh auth login`, `tailscale up`,
  NordPass
