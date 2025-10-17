# NixOS Media Center Configuration
{ config, pkgs, inputs, ... }:

{
  imports = [
    ./hardware/hardware-configuration.nix
    ./modules/media-center.nix
    ./modules/power-management.nix
    ./modules/security.nix
  ];

  # Boot configuration
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Network configuration
  networking.hostName = "media-center";
  networking.networkmanager.enable = true;

  # Localization
  time.timeZone = "Europe/London";
  i18n.defaultLocale = "en_GB.UTF-8";

  # Graphics and hardware acceleration
  hardware.opengl = {
    enable = true;
    driSupport = true;
    driSupport32Bit = true;
  };

  # Audio
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # System packages
  environment.systemPackages = with pkgs; [
    firefox
    kodi
    cec-utils
    usbutils
    pciutils
  ];

  # System version
  system.stateVersion = "25.05";
}