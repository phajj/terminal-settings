# terminal-settings

My terminal settings for Linux (Konsole and bash) and Windows (Windows Terminal and PowerShell 7). Both use the same colors, font and main shortcuts, and suggest past commands as you type.

## Linux

Made for Bazzite, or any KDE system with Homebrew. Run these from the repo root. They overwrite files with the same names, so back up any you want to keep.

1. Install fzf, the font and [ble.sh](https://github.com/akinomyoga/ble.sh):

   ```bash
   brew install fzf
   brew install --cask font-hurmit-nerd-font
   curl -fL https://github.com/akinomyoga/ble.sh/releases/download/nightly/ble-nightly.tar.xz | tar xJ -C /tmp
   bash /tmp/ble-nightly/ble.sh --install ~/.local/share
   ```

2. Copy the settings and make the Konsole profile the default:

   ```bash
   mkdir -p ~/.bashrc.d ~/.config/glow ~/.local/share/konsole ~/.local/share/kxmlgui5/konsole
   cp linux/bash/*.sh ~/.bashrc.d/
   cp linux/konsole/* ~/.local/share/konsole/
   cp linux/kxmlgui5/konsole/konsoleui.rc ~/.local/share/kxmlgui5/konsole/
   cp linux/glow/* ~/.config/glow/
   kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile "Terminal Settings.profile"
   ```

3. Reopen Konsole. Your `~/.bashrc` must load the files in `~/.bashrc.d`, which Fedora and Bazzite do by default.

## Windows

1. Install PowerShell 7, fzf and the PowerShell profile. This backs up an existing profile first:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\windows\install.ps1
   ```

2. Install [Hurmit Nerd Font](https://www.nerdfonts.com/font-downloads).
3. In Windows Terminal, open Settings, then "Open JSON file", and replace its contents with `windows/settings.json`.

## Shortcuts

| Keys | Action |
|---|---|
| Right arrow | Accept the grey suggestion |
| Ctrl+R | Search past commands |
| Ctrl+T | Find a file |
| Ctrl+Shift+F | Find text on screen |
| Alt+Shift+D | Split the pane |
| Shift+Enter | New line in Claude Code |

Copy and paste are Ctrl+C / V on Windows and Ctrl+Shift+C / V on Linux, where Ctrl+C stops the running program.

The settings are copied, not linked. After changing a file here, copy it into place again.
