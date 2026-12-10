{ pkgs, username, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Host identity
  networking.hostName = "nixos";

  # Bootloader (systemd-boot, 1s timeout)
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 1;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # VMware Workstation Guest integration
  virtualisation.vmware.guest.enable = true;

  # GDM auto-login for personal VM
  services.displayManager.autoLogin.enable = true;
  services.displayManager.autoLogin.user = username;
  systemd.services."getty@tty1".enable = false;
  systemd.services."autovt@tty1".enable = false;

  # Disable sleep/suspend/hibernate inside VM to prevent black-screen lockups
  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  # Passwordless sudo for wheel (personal VM)
  security.sudo.wheelNeedsPassword = false;

  # Do not change after initial install
  system.stateVersion = "26.11";
}
