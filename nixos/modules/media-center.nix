{ config, pkgs, ... }:

{
  # X11 and window manager
  services.xserver = {
    enable = true;
    displayManager = {
      lightdm.enable = true;
      autoLogin = {
        enable = true;
        user = "media";
      };
    };
    windowManager.i3 = {
      enable = true;
      package = pkgs.i3-gaps;
    };
  };

  # Media user configuration
  users.users.media = {
    isNormalUser = true;
    description = "Media Center User";
    shell = pkgs.bash;
    home = "/home/media";
  };

  # Auto-start Firefox and configure i3
  environment.etc."i3-config".text = ''
    # i3 config for media center
    set $mod Mod4
    
    # Remove window decorations
    for_window [class=".*"] border none
    
    # Auto-start Firefox
    exec --no-startup-id firefox
    
    # Keybindings
    bindsym $mod+k exec kodi
    bindsym $mod+f exec firefox
    bindsym $mod+q kill
    
    # Volume controls
    bindsym XF86AudioRaiseVolume exec --no-startup-id pactl set-sink-volume @DEFAULT_SINK@ +5%
    bindsym XF86AudioLowerVolume exec --no-startup-id pactl set-sink-volume @DEFAULT_SINK@ -5%
    bindsym XF86AudioMute exec --no-startup-id pactl set-sink-mute @DEFAULT_SINK@ toggle
  '';

  # Copy i3 config to media user
  system.activationScripts.mediaI3Config = ''
    mkdir -p /home/media/.config/i3
    cp /etc/i3-config /home/media/.config/i3/config
    chown -R media:users /home/media/.config
  '';
}