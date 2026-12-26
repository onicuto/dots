# dotfiles

Personal Linux dotfiles for an Arch Linux desktop built around Hyprland (managed with GNU Stow).

## Preview

![screenshot](.config/hypr/wallpapers/main.jpg)

## Stack

- WM: Hyprland
- Bar: Waybar
- Launcher: Wofi
- Shell: Fish
- Terminal: Ghostty
- Editor: Neovim
- Audio: PipeWire + WirePlumber

## Layout

```text
.
├── .bashrc
├── .bash_profile
├── .gitconfig
├── .gtkrc-2.0
├── .config
│   ├── hypr
│   ├── waybar
│   ├── wofi
│   ├── nvim
│   ├── fish
│   ├── ghostty
│   ├── btop
│   ├── cava
│   ├── fastfetch
│   ├── neofetch
│   ├── gtk-2.0 / gtk-3.0 / gtk-4.0
│   ├── qt5ct / qt6ct
│   ├── nwg-look
│   ├── xsettingsd / xfce4
│   ├── Thunar
│   ├── htop
│   ├── git
│   ├── pipewire / wireplumber
│   ├── OpenRGB
│   ├── vgn-f1
│   ├── Deskflow
│   ├── game-discord-rpc / music-discord-rpc
│   ├── systemd/user/game-discord-rpc.service
│   └── gamemode.ini, chromium-flags.conf, mimeapps.list, user-dirs.dirs, ...
├── .local/bin
│   ├── game-discord-rpc
│   ├── rpc-bridge
│   ├── discord-phoenix
│   ├── prism-memlimit
│   └── deskflow-core.conf
├── .icons
└── packages
    ├── native.txt
    └── aur.txt
```

## Install

Clone the repo:

```bash
git clone https://github.com/onicuto/dots.git ~/.dotfiles
cd ~/.dotfiles
```

Restore packages on Arch Linux:

```bash
sudo pacman -S --needed - < packages/native.txt
yay -S --needed - < packages/aur.txt
```

Create symlinks for the configs you want:

```bash
stow .
```

Create backups first if you already have local configs.

## Dependencies

The setup expects at least some of these packages to be installed:

- `hyprland`
- `waybar`
- `wofi`
- `ghostty`
- `fish`
- `neovim`
- `fastfetch`
- `btop`
- `cava`
- `thunar`
- `qt5ct`
- `qt6ct`
- `nwg-look`

Package names may differ depending on your distribution.

## Customization

- Edit [`.config/hypr/hyprland.conf`](.config/hypr/hyprland.conf) for monitor, input, animation, and general layout settings.
- Edit [`.config/hypr/binds.conf`](.config/hypr/binds.conf) for keybindings.
- Edit [`.config/waybar/config`](.config/waybar/config) and [`.config/waybar/style.css`](.config/waybar/style.css) for bar modules and styling.
- Edit [`.config/wofi/style.css`](.config/wofi/style.css) for launcher appearance.
- Edit [`.config/fish/config.fish`](.config/fish/config.fish) for aliases, environment variables, and session startup behavior.
- Edit [`.config/ghostty/config`](.config/ghostty/config) for terminal theme, font, and behavior.

