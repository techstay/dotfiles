{ pkgs, username, ... }:

{
  # Networking & mDNS (nixos.local)
  networking.networkmanager.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    settings.publish = {
      "disable-publishing" = false;
      "publish-addresses" = true;
    };
  };

  # Timezone & Locale
  time.timeZone = "Asia/Shanghai";
  i18n.defaultLocale = "zh_CN.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "zh_CN.UTF-8";
    LC_IDENTIFICATION = "zh_CN.UTF-8";
    LC_MEASUREMENT = "zh_CN.UTF-8";
    LC_MONETARY = "zh_CN.UTF-8";
    LC_NAME = "zh_CN.UTF-8";
    LC_NUMERIC = "zh_CN.UTF-8";
    LC_PAPER = "zh_CN.UTF-8";
    LC_TELEPHONE = "zh_CN.UTF-8";
    LC_TIME = "zh_CN.UTF-8";
  };

  # Session environment variables
  environment.sessionVariables = {
    LANG = "zh_CN.UTF-8";
    LANGUAGE = "zh_CN:zh";
    MISE_ENV = "gnome";
  };

  # Nix settings: China mirrors, Flakes, auto-optimise & GC
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    substituters = [
      "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
      "https://mirrors.ustc.edu.cn/nix-channels/store"
      "https://cache.nixos.org/"
    ];
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nixpkgs.config.allowUnfree = true;

  # Remote access, Shells, GnuPG & dynamic binary compatibility
  services.openssh.enable = true;
  programs.zsh = {
    enable = true;
    enableCompletion = false;
    promptInit = "";
  };
  programs.fish.enable = true;
  programs.nix-ld.enable = true;
  programs.nh = {
    enable = true;
    flake = "/home/${username}/.dotfiles";
  };
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = false;
  };

  # User account
  users.users.${username} = {
    isNormalUser = true;
    description = username;
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPddRsYWTu/LebIWYHB3jVslbtD6VaLd+szzatNEEfER techstay@proton.me"
    ];
  };

  # Fonts (packages managed by NixOS; fontconfig rules unified in ~/.config/fontconfig/fonts.conf)
  fonts = {
    packages = with pkgs; [
      inter
      source-serif
      sarasa-gothic
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      nerd-fonts.jetbrains-mono
      nerd-fonts.meslo-lg
    ];
    fontconfig = {
      enable = true;
      defaultFonts = {
        sansSerif = [ ];
        serif = [ ];
        monospace = [ ];
        emoji = [ ];
      };
    };
  };

  # Essential CLI & development packages
  environment.systemPackages = with pkgs; [
    # VCS & editors
    git
    jujutsu
    lazygit
    delta
    neovim
    vim
    nano
    tmux
    gnupg

    # Modern CLI utilities
    eza
    fzf
    fd
    ripgrep
    bat
    dust
    fastfetch
    bottom
    htop
    btop
    tealdeer
    starship
    zoxide
    tree
    jq

    # Network, archives & system utilities
    curl
    wget
    nmap
    unzip
    zip
    p7zip
    pciutils
    usbutils
    file
    which

    # Base development toolchains
    gcc
    gnumake
    pkg-config
    python3
    uv
    nodejs_24
    pnpm
    lua
    go
    shellcheck
    shfmt
    mise

    # Nix helper & fun CLI toys
    nix-output-monitor
    nvd
    cava
    cmatrix
    asciiquarium-transparent
    lolcat
    sl
    cbonsai
    pipes-rs
  ];
}
