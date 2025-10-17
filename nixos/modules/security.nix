{ config, pkgs, ... }:

{
  # Admin user for system maintenance
  users.users.admin = {
    isNormalUser = true;
    description = "System Administrator";
    extraGroups = [ "wheel" "networkmanager" ];
    shell = pkgs.bash;
  };

  # Restrict media user privileges
  users.users.media = {
    extraGroups = [ "audio" "video" ];
  };

  # Security configuration
  security.sudo.enable = true;
  security.sudo.wheelNeedsPassword = true;

  # Disable unnecessary services
  services.openssh.enable = false;
  
  # Firewall
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ ];
    allowedUDPPorts = [ ];
  };

  # Restrict media user home directory
  system.activationScripts.mediaHomeSecurity = ''
    chmod 750 /home/media
    chown media:users /home/media
  '';
}