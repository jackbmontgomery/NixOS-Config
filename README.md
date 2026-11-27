# nixos-config

One flake, two machines: `thinkpad` (laptop) and `desktop` (RTX 5070).

## Layout

```
flake.nix               mkHost; passes hostName + isLaptop to every module
hosts/<name>/
  default.nix           system entry: hardware quirks for this machine only
  home.nix              home-manager entry
  hardware-configuration.nix
modules/                shared system config (core, boot, desktop, network, stylix)
home/                   shared home-manager config (terminal, desktop, hyprland,
                        waybar, dev, apps, nvim/)
```

Machine differences live *inside* the module they affect, guarded by
`isLaptop` — e.g. waybar shows battery on the laptop and GPU usage on the
desktop. Host files only carry what is truly unique hardware (nvidia, regdom).

## Workflow

Both machines track `main`. No branches: anything machine-specific is
expressed in code via `isLaptop` or the host files.

- `nrebuild` — pulls main first, then `nixos-rebuild switch` for this host
- `nupdate` — `nix flake update` + switch
- after changing config: commit, push

## Fresh install checklist

- `nixos-generate-config` and replace `hosts/<name>/hardware-configuration.nix`
- Provision `/etc/nixos/secrets/eduroam.env` with `EDUROAM_PASSWORD=...`
- Log into: Mozilla/Zen, Obsidian (sync), `gh auth login`, `tailscale up`,
  NordPass
- Place the diffsol PJRT plugin at `~/.local/share/pjrt/` if needed
