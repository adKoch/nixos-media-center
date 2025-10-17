{ config, pkgs, ... }:

{
  # HDMI hotplug detection service
  systemd.services.hdmi-power-manager = {
    description = "HDMI Power Management Service";
    wantedBy = [ "multi-user.target" ];
    after = [ "graphical-session.target" ];
    
    serviceConfig = {
      Type = "simple";
      User = "root";
      Restart = "always";
      RestartSec = "5";
    };
    
    script = ''
      #!/bin/bash
      
      # Monitor HDMI connection state
      while true; do
        # Check HDMI connection via xrandr
        if systemctl is-active --quiet graphical-session.target; then
          HDMI_CONNECTED=$(${pkgs.xorg.xrandr}/bin/xrandr | grep "HDMI.*connected" | wc -l)
          
          if [ "$HDMI_CONNECTED" -eq 0 ]; then
            echo "HDMI disconnected, initiating suspend..."
            systemctl suspend
          fi
        fi
        
        sleep 10
      done
    '';
  };

  # CEC integration for TV control
  systemd.services.cec-manager = {
    description = "HDMI-CEC Management Service";
    wantedBy = [ "multi-user.target" ];
    after = [ "multi-user.target" ];
    
    serviceConfig = {
      Type = "simple";
      User = "root";
      Restart = "always";
      RestartSec = "10";
    };
    
    script = ''
      #!/bin/bash
      
      # Wait for CEC adapter
      while [ ! -e /dev/cec0 ]; do
        sleep 2
      done
      
      echo "CEC adapter found, monitoring TV power state..."
      
      # Monitor CEC events
      ${pkgs.cec-utils}/bin/cec-client -d 1 | while read line; do
        if echo "$line" | grep -q "power status changed.*standby"; then
          echo "TV entered standby, suspending system..."
          systemctl suspend
        elif echo "$line" | grep -q "power status changed.*on"; then
          echo "TV powered on, system active..."
        fi
      done
    '';
  };

  # Wake-on-LAN for HDMI hotplug
  services.udev.extraRules = ''
    # HDMI hotplug detection
    ACTION=="change", SUBSYSTEM=="drm", ENV{HOTPLUG}=="1", RUN+="${pkgs.systemd}/bin/systemctl start graphical-session.target"
  '';

  # Power management settings
  powerManagement = {
    enable = true;
    cpuFreqGovernor = "ondemand";
  };

  # Suspend configuration
  systemd.sleep.extraConfig = ''
    HibernateDelaySec=0
    SuspendState=mem
  '';
}