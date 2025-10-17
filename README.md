# NixOS Media Center

Automated NixOS media center setup with TV power integration.

## Features

- **Firefox** auto-launches for streaming
- **Kodi** for local media (Super+K to switch)
- **HDMI power management** - syncs with TV power state
- **Minimal security** - locked-down media user, separate admin access
- **One-command installation** from USB

## Quick Start

```bash
# Create installation USB
sudo task create-usb USB_DEVICE=/dev/sdX

# Boot target system from USB and run:
sudo cp -r /run/media/nixos/*/config /tmp/
sudo ./install.sh
```

## Development

```bash
# Enter development environment
nix develop

# Check configuration
task check

# Build system
task build
```

## Firefox Extensions

- uBlock Origin - ad blocking
- Return YouTube Dislikes - YouTube enhancement  
- YouTube Shorts Block - removes shorts

## TV Integration

System automatically:
- Suspends when TV turns off (HDMI disconnect)
- Wakes when TV turns on (HDMI hotplug)
- Uses HDMI-CEC for enhanced TV control

## Users

- `media` - auto-login kiosk user (limited privileges)
- `admin` - system maintenance access