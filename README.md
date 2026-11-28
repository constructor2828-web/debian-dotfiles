# KDE Dotfiles

Debian 13 and KDE Plasma 6.3 dotfiles. Includes Plasma panels, KWin settings, wallpaper, Tela Circle icons, Bibata cursor, and Kitty with Zsh, Starship, Fastfetch, and JetBrainsMono Nerd Font.

## Install

Run as your regular user from a text console after signing out of Plasma.

```sh
./installer.sh --dry-run
./installer.sh --packages
```

Run `./installer.sh` if the desktop packages are already installed. The installer backs up replaced files in `~/.kde-dotfiles-backup-*`. The bundled Starship binary is for x86_64.

The `system/` directory contains the package inventory and system settings for reference.
