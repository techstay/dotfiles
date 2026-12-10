<div align="center">

# dotfiles

**Cross-platform personal dotfiles & NixOS Flake configuration**

[English](README.md) | [简体中文](README.zh-CN.md)

[![Last Commit](https://img.shields.io/github/last-commit/techstay/dotfiles?style=for-the-badge&logo=github&color=181717)](https://github.com/techstay/dotfiles/commits/main)
[![Repo Size](https://img.shields.io/github/repo-size/techstay/dotfiles?style=for-the-badge&logo=git&color=F05032)](https://github.com/techstay/dotfiles)
[![Commit Activity](https://img.shields.io/github/commit-activity/m/techstay/dotfiles?style=for-the-badge&color=2EA44F)](https://github.com/techstay/dotfiles/pulse)

[![NixOS](https://img.shields.io/badge/NixOS-5277C3?style=for-the-badge&logo=nixos&logoColor=white)](https://nixos.org/)
[![Windows 11](https://img.shields.io/badge/Windows_11-0078D6?style=for-the-badge&logo=windows-11&logoColor=white)](https://www.microsoft.com/windows)
[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white)](https://archlinux.org/)
[![Fedora](https://img.shields.io/badge/Fedora-51A2DA?style=for-the-badge&logo=fedora&logoColor=white)](https://fedoraproject.org/)

[![Managed with mise](https://img.shields.io/badge/mise-F34F29?style=for-the-badge&logo=rust&logoColor=white)](https://mise.jdx.dev/)
[![Jujutsu](https://img.shields.io/badge/Jujutsu_(jj)-000000?style=for-the-badge&logo=git&logoColor=white)](https://jj-vcs.github.io/jj/)
[![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=for-the-badge&logo=powershell&logoColor=white)](https://learn.microsoft.com/powershell/)
[![Zsh](https://img.shields.io/badge/Zsh-F15A24?style=for-the-badge&logo=gnu-bash&logoColor=white)](https://www.zsh.org/)
[![Rime](https://img.shields.io/badge/Rime-1CC883?style=for-the-badge&logo=google-translate&logoColor=white)](https://rime.im/)

</div>

---

Personal dotfiles and NixOS system configuration repository:
- **NixOS (Primary)**: Declarative system and user environment managed with **NixOS Flake + Home Manager**, directly mounting native dotfiles from this repository.
- **Windows 11 / Arch Linux / Fedora**: Cross-platform toolchains, Tera-rendered templates, and symlinks managed with [mise](https://mise.jdx.dev/).

---

## ❄️ NixOS (Flake + Home Manager)

On NixOS, the entire system (kernel, packages, fonts, input method framework, themes, GNOME extensions) and user environment (dotfiles, GNOME `dconf` settings, Fcitx5 Mint Dark Green theme) are reproducibly managed by this single repository.

### Directory Layout

```text
~/.dotfiles/
├── flake.nix                                 # Flake entry point (NixOS 26.11 + Home Manager 26.11)
├── flake.lock                                # Pinned nixpkgs & home-manager revisions
├── nixos/
│   ├── hosts/nixos-vm/
│   │   ├── default.nix                       # Host config: VMware Guest, GDM auto-login, disable VM suspend
│   │   └── hardware-configuration.nix        # Hardware & filesystem scan
│   ├── modules/
│   │   ├── base.nix                          # China binary caches, locale, SSH/GPG, fonts, CLI & dev packages
│   │   └── desktop-gnome.nix                 # GNOME, PipeWire, fcitx5+rime, WhiteSur/Tela, 13 extensions
│   └── home/
│       ├── default.nix                       # Mounts native dotfiles, renders .gitconfig.tera & Mint Dark Green theme
│       └── gnome-dconf.nix                   # Declarative GNOME dconf (theme, extensions, 200% scale, animations)
```

### Fresh Install / Full Restore

1. Install minimal/graphical NixOS and restore SSH/GPG keys (`restorekey.sh`).
2. Clone this repository and rebuild the system:

```bash
git clone git@github.com:techstay/dotfiles.git ~/.dotfiles

# If deploying to new hardware/partitions, copy the generated hardware scan first:
# cp /etc/nixos/hardware-configuration.nix ~/.dotfiles/nixos/hosts/<host>/hardware-configuration.nix

sudo nixos-rebuild switch --flake ~/.dotfiles#nixos-vm
```

3. *(Optional, first boot only)* Deploy Oh-My-Rime Wanxiang dictionaries (~155 MB) into `~/.local/share/fcitx5/rime` and run `rime_deployer --build` (custom schemas and the Mint Dark Green theme are already mounted by Home Manager).

### Daily NixOS Workflow

```bash
cd ~/.dotfiles

# Apply edits to nixos/ or .config/ (remember to track new files in Git/JJ before rebuilding)
sudo nixos-rebuild switch --flake ~/.dotfiles#nixos-vm

# Update pinned inputs (flake.lock) and upgrade system
nix flake update
sudo nixos-rebuild switch --flake ~/.dotfiles#nixos-vm

# Instant rollback if a generation misbehaves
sudo nixos-rebuild switch --rollback
```

---

## 🚀 Quick Start (Windows 11 & Non-NixOS Linux via mise)

### 1. Install `mise`

- **Linux / macOS**:
  ```bash
  curl https://mise.run | sh
  export PATH="$HOME/.local/bin:$PATH"
  ```
- **Windows 11** (via Scoop or Winget):
  ```powershell
  scoop install mise
  ```

### 2. Clone the Repository

```bash
git clone git@github.com:techstay/dotfiles.git ~/.dotfiles
```

### 3. Install Toolchains & Deploy Dotfiles

```bash
cd ~/.dotfiles

# Linux: install system packages, fonts, and deploy dotfiles
mise run setup

# Cross-platform manual steps (Windows & Linux):
mise install        # Install declared CLI toolchains (delta, eza, bat, ripgrep, starship, jj, etc.)
mise dot apply      # Deploy symlinks & render Tera templates (.gitconfig.tera -> ~/.gitconfig)
```

---

## 🖥️ Modular Desktop Architecture (`MISE_ENV`)

On non-NixOS Linux systems, configurations are decoupled between **General Base**, **KDE Plasma**, and **GNOME** desktop environments:

```text
~/.dotfiles/
├── .config/
│   ├── mise/
│   │   ├── config.toml       # Base configuration: tools, shell, terminals, editors, OS variants
│   │   ├── mise.kde.toml     # KDE Plasma 6: KWin effects, tiling, shortcuts, fcitx5 tasks
│   │   └── mise.gnome.toml   # GNOME: Burn My Windows extension profiles
│   ├── kde/
│   │   ├── kwinrc            # KWin effects, tiling ratio, Xwayland HiDPI scale
│   │   └── kglobalshortcutsrc# Global desktop & window management shortcuts
│   └── burn-my-windows/      # GNOME window animation profiles
```

The desktop environment is automatically detected in `~/.zshrc` and `config.fish` (`MISE_ENV=kde` or `MISE_ENV=gnome`), or can be specified explicitly:

```bash
MISE_ENV=kde mise dot apply
MISE_ENV=gnome mise dot apply
```

---

## 📦 Managed Configurations

| Category | Target Path | Layer / OS | Description |
| :--- | :--- | :--- | :--- |
| **NixOS System & Home Manager** | `flake.nix`, `nixos/` | NixOS | Reproducible NixOS 26.11 modules, Home Manager mounts, and GNOME `dconf` |
| **Tool & Dotfile Management** | `~/.config/mise/config.toml`, `scripts/setup.sh` | Cross-platform | Mise toolchains, Tera templates, OS-dispatched variants, and Linux setup script |
| | `~/.config/mise/mise.kde.toml` | KDE Layer | KDE Plasma 6 configurations and maintenance tasks |
| | `~/.config/mise/mise.gnome.toml` | GNOME Layer | GNOME Shell extension profiles |
| **Windows Environment** | `~/Documents/{PowerShell,WindowsPowerShell}/Microsoft.PowerShell_profile.ps1` | Windows | Unified PowerShell 5.1 & 7 profile (`powershell/profile.ps1`) with `eza`/`bat`/`rg` aliases, `z.lua`, `ssh-copy-id`, and deferred Oh My Posh |
| | `~/Documents/{PowerShell,WindowsPowerShell}/Modules/HandyKit` | Windows | Custom PowerShell utility module (`Set-IPProfile`, `Get-ProgramsWithPorts`, `Add-AutoStartTask`, `Remove-ToRecycleBin`, etc.) |
| | `~/AppData/Local/Packages/Microsoft.WindowsTerminal_*/LocalState/settings.json` | Windows | Windows Terminal settings and profiles |
| | `~/AppData/Local/clink/oh-my-posh.lua` | Windows | Clink Oh My Posh prompt integration for `cmd.exe` |
| | `~/AppData/Roaming/TrafficMonitor/config.ini` | Windows | TrafficMonitor taskbar widget configuration |
| **KDE Plasma 6 (Desktop)** | `~/.config/kwinrc` | KDE Layer | KWin effects, tiling splits, Xwayland 2x HiDPI, Wayland launcher |
| | `~/.config/kglobalshortcutsrc` | KDE Layer | Global keyboard shortcuts for tiling, cube, overview |
| **GNOME (Desktop)** | `~/.config/burn-my-windows/profiles/*.conf` | GNOME Layer | Burn My Windows animation profiles |
| **Shell & Prompt** | `~/.zshrc`, `~/.zimrc`, `~/.p10k.zsh` | Linux | Zsh with Zim framework, Powerlevel10k, `eza`, `fzf`, and `bat` |
| | `~/.config/fish/config.fish` | Linux | Fish shell aliases and environment initialization |
| | `~/.bashrc`, `~/.elvish/rc.elv`, `~/.config/starship.toml` | Cross-platform | Bash, Elvish, and Starship prompt configuration |
| **Terminal Emulators** | `~/.config/ghostty/config` | Linux | Ghostty (TokyoNight Moon theme, JetBrainsMono Nerd Font) |
| | `~/.config/kitty/kitty.conf`, `~/.config/alacritty/alacritty.yml` | Linux | Kitty and Alacritty terminal configurations |
| **Editor** | `~/.config/zed/settings.json` | Linux | Zed editor (VSCode keybindings, One Dark theme) |
| **Version Control & CLI** | `~/.gitconfig`, `~/.gitignore`, `~/.config/git/attributes` | Cross-platform | Rendered from `.gitconfig.tera` (`delta`, `difftastic`, GPG signing, aliases) plus global ignore & attributes |
| | `~/.config/jj/config.toml` | NixOS / Linux | Jujutsu (`jj`) configuration (`delta` pager, GPG signing, aliases) |
| | `~/.config/fastfetch/config.jsonc` | Linux | Fastfetch system information layout |
| **Input Method (Fcitx5 & Rime)** | `~/.config/fcitx5/` | Linux | Fcitx5 shortcuts, input method list, Mint Dark Green UI, notifications |
| | `~/AppData/Roaming/rime/` / `~/.local/share/fcitx5/rime/` | Cross-platform | Unified `rime/` schemas (Xiaohe double pinyin, Mint Pinyin, Wanxiang model, Weasel style) |
| **System & Network** | `~/.config/fontconfig/fonts.conf` | Linux | Fontconfig rendering, Simplified Chinese CJK & Nerd Font fallback chains |
| | `~/.config/environment.d/im.conf` | Linux | Clean Wayland input method environment variables |
| | `~/.ssh/config` | Cross-platform | SSH client host configurations |

---

## 🛠️ Daily Workflow & Maintenance (`mise`)

All operations on Windows and non-NixOS Linux systems are driven by `mise`:

```bash
# Check deployment status and differences
mise dot status
mise dot diff

# Apply pending updates, render templates, or restore symlinks
mise dot apply

# Force overwrite conflicting files and deploy
mise dot apply --force --yes

# Cleanly restart Fcitx5 via KWin Wayland Launcher (KDE task)
mise run fcitx5:restart
```

---

## ⌨️ Input Method & Desktop Notes

Configured for **NixOS / Arch Linux / Fedora (Wayland - GNOME / KDE Plasma 6)** and **Windows 11 (Weasel)**:
- **Input Method**: Fcitx 5 / Weasel powered by Rime (Mint Pinyin / Oh-My-Rime schema with Xiaohe Double Pinyin and Wanxiang language model).
- **Theme**: `mint-dark-green` (`fcitx5-theme-mint`) deployed to `~/.local/share/fcitx5/themes/` (declaratively managed by Home Manager on NixOS).
- **Fonts**:
  - `Inter` / `Source Serif 4` / `Noto CJK SC`: Primary UI and document font stack.
  - `Sarasa Term SC`: Monospace and Nerd Font CJK fallback (prevents fallback to CL/JP/TC glyphs).
  - `MiSans`: Primary font for Fcitx5 and Weasel candidates.
  - `JetBrainsMono Nerd Font`: Used in Ghostty, Zed, and Windows Terminal.
  - `MesloLGS NF`: Used in Kitty, Alacritty, and Powerlevel10k.
- **Wayland Protocol**: In KDE Plasma 6 and GNOME Wayland sessions, native Wayland `text-input-v3` is utilized without legacy `QT_IM_MODULE` conflicts.
