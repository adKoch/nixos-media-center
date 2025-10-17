# NixOS Media Center Requirements

## Hardware Target
- Mini PC for media center use

## Operating System
- NixOS with automated setup
- Most automated installation possible

## Installation Method
- USB stick with NixOS minimal installer + pre-built config
- Copy config directory to USB, boot and run single install command
- Minimal manual intervention required

## Software Stack
- **Firefox** - Auto-launch on startup for web browsing and streaming
- **Kodi** - For local movie playback
- Minimal window manager (no full desktop environment)
- Hardware acceleration for video playback
- Audio output configuration

## Security Model
- **Limited privilege media user** for kiosk operation
- Media user cannot access system functions or shell
- Separate admin access for system maintenance
- Read-only access to media directories
- Restricted home directory permissions

## User Experience
- Auto-login to media user on boot
- Firefox launches automatically
- Keyboard shortcut to switch to Kodi
- Remote control/wireless keyboard support
- No desktop environment overhead

## Power Management
- Media center power state tied to TV power state via HDMI connection
- Automatically wake/boot when TV is turned on (HDMI hotplug detection)
- Automatically suspend/shutdown when TV is turned off (HDMI disconnect)
- HDMI-CEC integration for enhanced TV control and power detection

## Installation Flow
1. Boot from USB stick
2. Run single install script
3. System automatically configures and reboots
4. Ready-to-use media center