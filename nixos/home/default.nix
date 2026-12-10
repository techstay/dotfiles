{ pkgs, username, ... }:

let
  repoRoot = ../..;
  renderTeraLinux = text:
    let
      parts = pkgs.lib.splitString "{%- if os() == \"windows\" %}\n" text;
      head = builtins.head parts;
      rest = builtins.tail parts;
      takeElse = seg:
        let
          elseParts = pkgs.lib.splitString "{%- else %}\n" seg;
          afterElse = builtins.elemAt elseParts 1;
          endParts = pkgs.lib.splitString "\n{%- endif %}" afterElse;
        in (builtins.elemAt endParts 0) + (builtins.elemAt endParts 1);
    in head + builtins.concatStringsSep "" (map takeElse rest);
in {
  imports = [
    ./gnome-dconf.nix
  ];

  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "26.11";

  # Sharp-cornered Bibata Original cursor across Wayland, XWayland & GTK
  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Original-Classic";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  # Home-level dotfiles mounted directly from this repository (single source of truth)
  home.file = {
    ".zshrc".source = repoRoot + "/.zshrc";
    ".zimrc".source = repoRoot + "/.zimrc";
    ".p10k.zsh".source = repoRoot + "/.p10k.zsh";
    ".gitconfig".text = renderTeraLinux (builtins.readFile (repoRoot + "/.gitconfig.tera"));
    ".ssh/config".source = repoRoot + "/.ssh/config";
  };

  # XDG config files
  xdg.configFile = {
    "ghostty/config".source = repoRoot + "/.config/ghostty/config";
    "kitty/kitty.conf".source = repoRoot + "/.config/kitty/kitty.conf";
    "alacritty/alacritty.yml".source = repoRoot + "/.config/alacritty/alacritty.yml";
    "zed/settings.json".source = repoRoot + "/.config/zed/settings.json";
    "fish/config.fish".source = repoRoot + "/.config/fish/config.fish";
    "fastfetch/config.jsonc".source = repoRoot + "/.config/fastfetch/config.jsonc";
    "fontconfig/fonts.conf".source = repoRoot + "/.config/fontconfig/fonts.conf";
    "jj/config.toml".source = repoRoot + "/.config/jj/config.toml";
    "burn-my-windows/profiles/1748634062383024.conf".source =
      repoRoot + "/.config/burn-my-windows/profiles/1748634062383024.conf";

    # Fcitx5 user configs
    "fcitx5/config".source = repoRoot + "/.config/fcitx5/config";
    "fcitx5/profile".source = repoRoot + "/.config/fcitx5/profile";
    "fcitx5/conf/classicui.conf".source = repoRoot + "/.config/fcitx5/conf/classicui.conf";
    "fcitx5/conf/notifications.conf".source = repoRoot + "/.config/fcitx5/conf/notifications.conf";
  };

  # XDG data files: Rime custom schemas + Mint Dark Green (碧月青) fcitx5 theme
  xdg.dataFile = {
    "fcitx5/rime/default.custom.yaml".source =
      repoRoot + "/rime/default.custom.yaml";
    "fcitx5/rime/double_pinyin_flypy.custom.yaml".source =
      repoRoot + "/rime/double_pinyin_flypy.custom.yaml";
    "fcitx5/rime/rime_mint.custom.yaml".source =
      repoRoot + "/rime/rime_mint.custom.yaml";
    "fcitx5/rime/rime_mint_flypy.custom.yaml".source =
      repoRoot + "/rime/rime_mint_flypy.custom.yaml";
    "fcitx5/rime/weasel.custom.yaml".source =
      repoRoot + "/rime/weasel.custom.yaml";

    # Declarative Mint Dark Green theme (icons sourced directly from nixpkgs fcitx5)
    "fcitx5/themes/mint-dark-green/arrow.svg".source =
      "${pkgs.fcitx5}/share/fcitx5/themes/default-dark/arrow.svg";
    "fcitx5/themes/mint-dark-green/next.svg".source =
      "${pkgs.fcitx5}/share/fcitx5/themes/default-dark/next.svg";
    "fcitx5/themes/mint-dark-green/prev.svg".source =
      "${pkgs.fcitx5}/share/fcitx5/themes/default-dark/prev.svg";
    "fcitx5/themes/mint-dark-green/radio.svg".source =
      "${pkgs.fcitx5}/share/fcitx5/themes/default-dark/radio.svg";
    "fcitx5/themes/mint-dark-green/theme.conf".text = ''
      [Metadata]
      Name=碧月青 (Mint Dark Green)
      Version=1
      Author=Mintimate
      Description=碧月青配色方案 (Mint Dark Green Theme)
      ScaleWithDPI=True

      [InputPanel]
      NormalColor=#E8E8E8
      HighlightCandidateColor=#FFFFFF
      HighlightColor=#1CC883
      HighlightBackgroundColor=#1CC883
      PageButtonAlignment=Last Candidate

      [InputPanel/TextMargin]
      Left=10
      Right=10
      Top=8
      Bottom=8

      [InputPanel/ContentMargin]
      Left=6
      Right=6
      Top=6
      Bottom=6

      [InputPanel/Background]
      Color=#323232
      BorderColor=#444444
      BorderWidth=2

      [InputPanel/Background/Margin]
      Left=4
      Right=4
      Top=4
      Bottom=4

      [InputPanel/Highlight]
      Color=#1CC883

      [InputPanel/Highlight/Margin]
      Left=8
      Right=8
      Top=6
      Bottom=6

      [InputPanel/PrevPage]
      Image=prev.svg

      [InputPanel/NextPage]
      Image=next.svg

      [Menu]
      NormalColor=#E8E8E8
      HighlightCandidateColor=#FFFFFF

      [Menu/Background]
      Color=#323232
      BorderColor=#444444
      BorderWidth=2

      [Menu/Highlight]
      Color=#1CC883
    '';
  };
}
