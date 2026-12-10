{ lib, username, ... }:

let
  inherit (lib.hm.gvariant) mkUint32;
in {
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      gtk-theme = "WhiteSur-Light";
      icon-theme = "Tela";
      cursor-theme = "Bibata-Original-Classic";
      cursor-size = 24;
      scaling-factor = mkUint32 2;
    };

    "org/gnome/desktop/wm/preferences" = {
      button-layout = "appmenu:minimize,maximize,close";
    };

    "org/gnome/desktop/session" = {
      idle-delay = mkUint32 0;
    };

    "org/gnome/desktop/screensaver" = {
      lock-enabled = false;
    };

    "org/gnome/desktop/lockdown" = {
      disable-log-out = false;
    };

    "org/gnome/shell" = {
      always-show-log-out = true;
      disable-user-extensions = false;
      enabled-extensions = [
        "user-theme@gnome-shell-extensions.gcampax.github.com"
        "apps-menu@gnome-shell-extensions.gcampax.github.com"
        "places-menu@gnome-shell-extensions.gcampax.github.com"
        "dash-to-dock@micxgx.gmail.com"
        "just-perfection-desktop@just-perfection"
        "appindicatorsupport@rgcjonas.gmail.com"
        "blur-my-shell@aunetx"
        "caffeine@patapon.info"
        "Vitals@CoreCoding.com"
        "logomenu@aryan_k"
        "burn-my-windows@schneegans.github.com"
        "compiz-windows-effect@hermes83.github.com"
        "compiz-alike-magic-lamp-effect@hermes83.github.com"
        "desktop-cube@schneegans.github.com"
      ];
    };

    "org/gnome/shell/extensions/user-theme" = {
      name = "WhiteSur-Light";
    };

    "org/gnome/shell/extensions/dash-to-dock" = {
      dock-position = "BOTTOM";
      autohide = true;
      dock-fixed = false;
      extend-height = false;
      height-fraction = 0.9;
      click-action = "minimize-or-overview";
    };

    "org/gnome/shell/extensions/burn-my-windows" = {
      active-profile = "/home/${username}/.config/burn-my-windows/profiles/1748634062383024.conf";
    };
  };
}
