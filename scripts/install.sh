#!/usr/bin/env bash
set -euo pipefail

# NixOS Media Center Installation Script
# Run this from a NixOS live USB with the configuration copied to /tmp/config

echo "🎬 NixOS Media Center Installation"
echo "================================="

# Check if running as root
if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root (use sudo)"
   exit 1
fi

# Check if configuration exists
if [[ ! -d "/tmp/config" ]]; then
    echo "❌ Configuration not found at /tmp/config"
    echo "Please copy the configuration directory to /tmp/config first"
    exit 1
fi

echo "📋 Available disks:"
lsblk -d -o NAME,SIZE,MODEL

echo ""
read -p "Enter target disk (e.g., sda, nvme0n1): " DISK
DISK_PATH="/dev/$DISK"

if [[ ! -b "$DISK_PATH" ]]; then
    echo "❌ Disk $DISK_PATH not found"
    exit 1
fi

echo "⚠️  WARNING: This will completely erase $DISK_PATH"
read -p "Continue? (yes/no): " CONFIRM

if [[ "$CONFIRM" != "yes" ]]; then
    echo "Installation cancelled"
    exit 0
fi

echo "🔧 Partitioning disk..."
# Create partition table
parted $DISK_PATH --script -- mklabel gpt

# Create boot partition (1GB)
parted $DISK_PATH --script -- mkpart ESP fat32 1MiB 1GiB
parted $DISK_PATH --script -- set 1 esp on

# Create root partition (remaining space)
parted $DISK_PATH --script -- mkpart primary 1GiB 100%

# Determine partition names
if [[ "$DISK" == nvme* ]]; then
    BOOT_PART="${DISK_PATH}p1"
    ROOT_PART="${DISK_PATH}p2"
else
    BOOT_PART="${DISK_PATH}1"
    ROOT_PART="${DISK_PATH}2"
fi

echo "💾 Formatting partitions..."
# Format boot partition
mkfs.fat -F 32 -n boot $BOOT_PART

# Format root partition
mkfs.ext4 -L nixos $ROOT_PART

echo "📂 Mounting filesystems..."
# Mount root
mount $ROOT_PART /mnt

# Create and mount boot
mkdir -p /mnt/boot
mount $BOOT_PART /mnt/boot

echo "⚙️  Generating hardware configuration..."
nixos-generate-config --root /mnt

# Copy our configuration
echo "📋 Installing configuration..."
cp -r /tmp/config/* /mnt/etc/nixos/

# Update hardware configuration in our structure
cp /mnt/etc/nixos/hardware-configuration.nix /mnt/etc/nixos/nixos/hardware/

# Create symlink for main configuration
ln -sf /mnt/etc/nixos/nixos/configuration.nix /mnt/etc/nixos/configuration.nix

echo "🚀 Installing NixOS..."
nixos-install --flake /mnt/etc/nixos#media-center

echo "🔐 Setting up users..."
echo "Setting password for admin user:"
nixos-enter --command "passwd admin"

echo ""
echo "✅ Installation complete!"
echo ""
echo "📝 Next steps:"
echo "1. Remove the USB drive"
echo "2. Reboot the system"
echo "3. The media center will auto-login and start Firefox"
echo "4. Use Super+K to switch to Kodi"
echo ""
echo "🔧 For maintenance, login as 'admin' user"

read -p "Reboot now? (yes/no): " REBOOT
if [[ "$REBOOT" == "yes" ]]; then
    reboot
fi