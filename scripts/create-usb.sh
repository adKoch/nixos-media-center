#!/usr/bin/env bash
set -euo pipefail

# Create bootable USB with NixOS and embedded configuration

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <usb-device>"
    echo "Example: $0 /dev/sdb"
    exit 1
fi

USB_DEVICE="$1"

if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root (use sudo)"
   exit 1
fi

if [[ ! -b "$USB_DEVICE" ]]; then
    echo "❌ Device $USB_DEVICE not found"
    exit 1
fi

echo "🎬 Creating NixOS Media Center USB installer"
echo "==========================================="
echo "Target device: $USB_DEVICE"
echo ""

# Check if NixOS ISO exists
if [[ ! -f "build/media-center.iso" ]]; then
    echo "❌ NixOS ISO not found. Run 'task create-iso' first"
    exit 1
fi

echo "⚠️  WARNING: This will completely erase $USB_DEVICE"
lsblk $USB_DEVICE
echo ""
read -p "Continue? (yes/no): " CONFIRM

if [[ "$CONFIRM" != "yes" ]]; then
    echo "Operation cancelled"
    exit 0
fi

echo "💾 Writing NixOS ISO to USB device..."
dd if=build/media-center.iso of=$USB_DEVICE bs=4M status=progress oflag=sync

echo "📋 Mounting USB to add configuration..."
# Create temporary mount point
MOUNT_POINT=$(mktemp -d)

# Mount the USB
mount "${USB_DEVICE}1" "$MOUNT_POINT" 2>/dev/null || mount "${USB_DEVICE}" "$MOUNT_POINT"

# Create config directory on USB
mkdir -p "$MOUNT_POINT/config"

# Copy configuration files
cp -r nixos/* "$MOUNT_POINT/config/"
cp scripts/install.sh "$MOUNT_POINT/"
chmod +x "$MOUNT_POINT/install.sh"

# Create simple README for the USB
cat > "$MOUNT_POINT/README.txt" << EOF
NixOS Media Center Installation USB

To install:
1. Boot from this USB stick
2. Copy config to /tmp: cp -r /run/media/nixos/*/config /tmp/
3. Run installation: sudo ./install.sh

The installer will guide you through the process.
EOF

# Unmount
umount "$MOUNT_POINT"
rmdir "$MOUNT_POINT"

echo ""
echo "✅ USB creation complete!"
echo ""
echo "📝 Instructions:"
echo "1. Boot the target system from this USB"
echo "2. In the live environment, run:"
echo "   sudo cp -r /run/media/nixos/*/config /tmp/"
echo "   sudo ./install.sh"
echo ""
echo "The installation script will handle the rest automatically."