{ pkgs, ... }:

{
  # GNOME Desktop Environment
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # X11 keymap
  services.xserver.xkb = {
    layout = "cn";
    variant = "";
  };

  # Printing & Audio (PipeWire)
  services.printing.enable = true;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Input Method (fcitx5 + Rime, Wayland native)
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.waylandFrontend = true;
    fcitx5.addons = with pkgs; [
      fcitx5-rime
      fcitx5-gtk
    ];
  };

  environment.sessionVariables = {
    XMODIFIERS = "@im=fcitx";
    SDL_IM_MODULE = "fcitx";
    GLFW_IM_MODULE = "ibus";
  };

  programs.firefox.enable = true;

  # Desktop apps, themes, icons & GNOME Shell extensions
  environment.systemPackages = with pkgs; [
    ghostty
    librime

    # Themes, Icons & GNOME customization tools
    whitesur-gtk-theme
    tela-icon-theme
    bibata-cursors
    numix-gtk-theme
    numix-icon-theme-circle
    gnome-tweaks
    gnome-extension-manager
    gnome-shell-extensions
    dconf-editor
    sassc

    # GNOME Shell Extensions (user-theme, apps-menu, places-menu are in gnome-shell-extensions)
    gnomeExtensions.dash-to-dock
    gnomeExtensions.just-perfection
    gnomeExtensions.appindicator
    gnomeExtensions.blur-my-shell
    gnomeExtensions.caffeine
    gnomeExtensions.vitals
    gnomeExtensions.logo-menu
    gnomeExtensions.burn-my-windows
    gnomeExtensions.compiz-windows-effect
    gnomeExtensions.compiz-alike-magic-lamp-effect
    gnomeExtensions.desktop-cube
  ];
}
