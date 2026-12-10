<div align="center">

# dotfiles

**跨平台个人配置文件与 NixOS Flake 系统配置仓库**

[English](README.md) | 简体中文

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

本仓库同时管理 **NixOS 系统声明式配置** 与 **跨平台用户配置（dotfiles）**：
- **NixOS（主力系统）**：通过 **NixOS Flake + Home Manager** 声明式管理系统模块、软件包与桌面环境，并直接挂载本仓库中的原生配置文件。
- **Windows 11 / Arch Linux / Fedora**：通过 [mise](https://mise.jdx.dev/) 管理命令行工具链、Tera 模板渲染与跨平台软链接部署。

---

## ❄️ NixOS（Flake + Home Manager）

在 NixOS 上，系统内核、软件包、字体、输入法框架、桌面主题、GNOME 扩展以及用户配置文件、GNOME `dconf` 与 Fcitx5 碧月青主题均由本仓库统一管理。

### 目录结构

```text
~/.dotfiles/
├── flake.nix                                 # Flake 入口（NixOS 26.11 + Home Manager 26.11）
├── flake.lock                                # 锁定的 nixpkgs 与 home-manager 版本
├── nixos/
│   ├── hosts/nixos-vm/
│   │   ├── default.nix                       # 主机配置：VMware 客户机、GDM 自动登录、禁用虚拟机休眠
│   │   └── hardware-configuration.nix        # 硬件与文件系统扫描配置
│   ├── modules/
│   │   ├── base.nix                          # 国内二进制缓存、区域设置、SSH/GPG、字体与 CLI/开发包
│   │   └── desktop-gnome.nix                 # GNOME、PipeWire、fcitx5+rime、WhiteSur/Tela 与 13 个扩展
│   └── home/
│       ├── default.nix                       # 挂载仓库原生 dotfiles、渲染 .gitconfig.tera 与碧月青主题
│       └── gnome-dconf.nix                   # 声明式 GNOME dconf（主题、扩展、200% 缩放、动画效果）
```

### 全新安装与恢复

1. 安装最小化或图形化 NixOS 后，先恢复 SSH/GPG 密钥（`restorekey.sh`）。
2. 克隆本仓库并重建系统：

```bash
git clone git@github.com:techstay/dotfiles.git ~/.dotfiles

# 若部署到新硬件或新分区，先复制新生成的硬件配置：
# cp /etc/nixos/hardware-configuration.nix ~/.dotfiles/nixos/hosts/<host>/hardware-configuration.nix

sudo nixos-rebuild switch --flake ~/.dotfiles#nixos-vm
```

3. *（可选，仅首次启动）* 将 Oh-My-Rime 万象词库（约 155 MB）部署到 `~/.local/share/fcitx5/rime` 并执行 `rime_deployer --build`（自定义方案补丁与碧月青主题已由 Home Manager 自动挂载）。

### NixOS 日常维护

```bash
cd ~/.dotfiles

# 修改 nixos/ 或 .config/ 后应用配置（新建文件需先纳入 Git/JJ 跟踪）
sudo nixos-rebuild switch --flake ~/.dotfiles#nixos-vm

# 更新 flake.lock 锁定输入并升级系统
nix flake update
sudo nixos-rebuild switch --flake ~/.dotfiles#nixos-vm

# 新代配置异常时立即回滚
sudo nixos-rebuild switch --rollback
```

---

## 🚀 快速开始（Windows 11 与非 NixOS Linux，基于 `mise`）

### 1. 安装 `mise`

- **Linux / macOS**：
  ```bash
  curl https://mise.run | sh
  export PATH="$HOME/.local/bin:$PATH"
  ```
- **Windows 11**（使用 Scoop）：
  ```powershell
  scoop install mise
  ```

### 2. 克隆仓库

```bash
git clone git@github.com:techstay/dotfiles.git ~/.dotfiles
```

### 3. 安装工具链并部署配置

```bash
cd ~/.dotfiles

# Linux 一键初始化（自动识别发行版与桌面环境）
mise run setup

# 跨平台手动部署（Windows 与 Linux 通用）：
mise install        # 安装声明的 CLI 工具链（delta、eza、bat、ripgrep、starship、jj 等）
mise dot apply      # 部署软链接并渲染 Tera 模板（.gitconfig.tera -> ~/.gitconfig）
```

---

## 🖥️ 模块化桌面架构（`MISE_ENV`）

在非 NixOS 的 Linux 发行版上，配置按 **通用基础层**、**KDE Plasma** 与 **GNOME** 严格拆分为独立环境：

```text
~/.dotfiles/
├── .config/
│   ├── mise/
│   │   ├── config.toml       # 基础配置：工具链、Shell、终端、编辑器与跨平台变量分发
│   │   ├── mise.kde.toml     # KDE Plasma 6：KWin 特效、平铺、快捷键与 fcitx5 任务
│   │   └── mise.gnome.toml   # GNOME：Burn My Windows 窗口动画配置
│   ├── kde/
│   │   ├── kwinrc            # KWin 特效、平铺比例、Xwayland HiDPI 缩放
│   │   └── kglobalshortcutsrc# 平铺、桌面立方体与概览全局快捷键
│   └── burn-my-windows/      # GNOME 窗口动画配置
```

`~/.zshrc` 和 `config.fish` 会自动识别当前桌面环境（`MISE_ENV=kde` 或 `MISE_ENV=gnome`），也可手动指定：

```bash
MISE_ENV=kde mise dot apply
MISE_ENV=gnome mise dot apply
```

---

## 📦 受管配置清单

| 分类 | 目标路径 | 所属层级 / 平台 | 说明 |
| :--- | :--- | :--- | :--- |
| **NixOS 系统与 Home Manager** | `flake.nix`, `nixos/` | NixOS | NixOS 26.11 系统模块、Home Manager 挂载与 GNOME `dconf` 配置 |
| **工具链与配置分发** | `~/.config/mise/config.toml`, `scripts/setup.sh` | 跨平台 | `mise` 工具声明、Tera 模板、分系统变量映射与 Linux 初始化脚本 |
| | `~/.config/mise/mise.kde.toml` | KDE 层 | KDE Plasma 6 专属配置与维护任务 |
| | `~/.config/mise/mise.gnome.toml` | GNOME 层 | GNOME Shell 扩展配置 |
| **Windows 环境** | `~/Documents/{PowerShell,WindowsPowerShell}/Microsoft.PowerShell_profile.ps1` | Windows | PowerShell 5.1 与 7 共用的 `powershell/profile.ps1`（含 `eza`/`bat`/`rg` 别名、`z.lua`、`ssh-copy-id` 与延迟加载的 Oh My Posh） |
| | `~/Documents/{PowerShell,WindowsPowerShell}/Modules/HandyKit` | Windows | 自定义 PowerShell 工具模块（`Set-IPProfile`、`Get-ProgramsWithPorts`、`Add-AutoStartTask`、`Remove-ToRecycleBin` 等） |
| | `~/AppData/Local/Packages/Microsoft.WindowsTerminal_*/LocalState/settings.json` | Windows | Windows Terminal 终端配置与配色 |
| | `~/AppData/Local/clink/oh-my-posh.lua` | Windows | `cmd.exe` 的 Clink + Oh My Posh 提示符集成 |
| | `~/AppData/Roaming/TrafficMonitor/config.ini` | Windows | TrafficMonitor 任务栏网速与硬件监控配置 |
| **KDE Plasma 6（桌面）** | `~/.config/kwinrc` | KDE 层 | KWin 特效、平铺分屏、Xwayland 2x HiDPI 与 Wayland 启动器 |
| | `~/.config/kglobalshortcutsrc` | KDE 层 | 平铺、桌面立方体与概览全局快捷键 |
| **GNOME（桌面）** | `~/.config/burn-my-windows/profiles/*.conf` | GNOME 层 | Burn My Windows 窗口动画配置 |
| **Shell 与提示符** | `~/.zshrc`, `~/.zimrc`, `~/.p10k.zsh` | Linux | Zsh + Zim 框架 + Powerlevel10k 主题，集成 `eza`、`fzf`、`bat` |
| | `~/.config/fish/config.fish` | Linux | Fish Shell 别名与环境初始化 |
| | `~/.bashrc`, `~/.elvish/rc.elv`, `~/.config/starship.toml` | 跨平台 | Bash、Elvish 与 Starship 提示符配置 |
| **终端模拟器** | `~/.config/ghostty/config` | Linux | Ghostty（TokyoNight Moon 主题，JetBrainsMono Nerd Font） |
| | `~/.config/kitty/kitty.conf`, `~/.config/alacritty/alacritty.yml` | Linux | Kitty 与 Alacritty 终端配置 |
| **编辑器** | `~/.config/zed/settings.json` | Linux | Zed 编辑器（VSCode 快捷键，One Dark 主题） |
| **版本控制与 CLI** | `~/.gitconfig`, `~/.gitignore`, `~/.config/git/attributes` | 跨平台 | 由 `.gitconfig.tera` 渲染生成（`delta`、`difftastic`、GPG 签名与别名）及全局 ignore/attributes |
| | `~/.config/jj/config.toml` | NixOS / Linux | Jujutsu（`jj`）配置（`delta` 分页、GPG 签名与快捷别名） |
| | `~/.config/fastfetch/config.jsonc` | Linux | Fastfetch 系统信息展示布局 |
| **输入法（Fcitx5 与 Rime）** | `~/.config/fcitx5/` | Linux | Fcitx5 快捷键、输入法列表、碧月青 UI 与通知屏蔽 |
| | `~/AppData/Roaming/rime/` / `~/.local/share/fcitx5/rime/` | 跨平台 | 统一维护于 `rime/`（小鹤双拼、薄荷拼音、万象语言模型与小狼毫样式） |
| **系统与网络** | `~/.config/fontconfig/fonts.conf` | Linux | Fontconfig 字体渲染、简体中文 CJK 与 Nerd Font 回退链 |
| | `~/.config/environment.d/im.conf` | Linux | 纯净 Wayland 输入法环境变量 |
| | `~/.ssh/config` | 跨平台 | SSH 客户端主机别名配置 |

---

## 🛠️ 日常维护工作流（`mise`）

在 Windows 与非 NixOS Linux 上，日常检查与同步全部通过 `mise` 完成：

```bash
# 检查部署状态与差异
mise dot status
mise dot diff

# 应用最新配置、渲染模板或恢复软链接
mise dot apply

# 强制覆盖冲突文件并部署
mise dot apply --force --yes

# 通过 KWin Wayland 启动器重启 Fcitx5（KDE 任务）
mise run fcitx5:restart
```

---

## ⌨️ 输入法与桌面说明

面向 **NixOS / Arch Linux / Fedora（Wayland - GNOME / KDE Plasma 6）** 与 **Windows 11（小狼毫 Weasel）**：
- **输入法方案**：Fcitx 5 / 小狼毫配合 Rime 引擎（薄荷拼音 / Oh-My-Rime 小鹤双拼方案 + 万象语言模型）。
- **主题**：`mint-dark-green`（`fcitx5-theme-mint` 碧月青），在 NixOS 上由 Home Manager 声明式部署到 `~/.local/share/fcitx5/themes/`。
- **字体栈**：
  - `Inter` / `Source Serif 4` / `Noto CJK SC`：系统界面与正文主力字体栈。
  - `Sarasa Term SC`：等宽终端与 Nerd Font 的中文回退字体，避免混用日韩或繁体字形。
  - `MiSans`：Fcitx5 与小狼毫候选框主力字体。
  - `JetBrainsMono Nerd Font`：用于 Ghostty、Zed 与 Windows Terminal。
  - `MesloLGS NF`：用于 Kitty、Alacritty 与 Powerlevel10k。
- **Wayland 协议**：在 KDE Plasma 6 与 GNOME Wayland 会话下直接使用原生 `text-input-v3` 协议，避免旧版 `QT_IM_MODULE` 环境变量引发的输入冲突。
