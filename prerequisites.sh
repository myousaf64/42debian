#!/bin/bash

# Script to build a custom Debian-based Live ISO with persistent storage
# Based on https://help.ubuntu.com/community/LiveCDCustomizationFromScratch

# Exit on error
set -e

# Configuration variables
DISTRO_NAME="42debaian"
RELEASE="bookworm"  # Debian 12 stable, change to desired release (e.g., bullseye, sid)
WORK_DIR="./livecdtmp"
CHROOT_DIR="$WORK_DIR/chroot"
ISO_DIR="$WORK_DIR/iso"
SQUASHFS_DIR="$WORK_DIR/squashfs"
WALLPAPER_PATH="$(pwd)/42wallpaper.jpg"  # Path to your wallpaper
CUSTOM_PACKAGES="xfce4 xfce4-goodies firefox-esr vim gimp"
ISO_OUTPUT="./$DISTRO_NAME.iso"

# Ensure root privileges
if [ "$(id -u)" != "0" ]; then
    echo "This script must be run as root. Use sudo."
    exit 1
fi

# Install required tools
echo "Installing necessary tools..."
apt-get update
apt-get install -y debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin mtools

# Create working directories
echo "Setting up working directories..."
mkdir -p "$CHROOT_DIR" "$ISO_DIR/boot/grub" "$SQUASHFS_DIR"

# Bootstrap base Debian system
echo "Bootstrapping Debian $RELEASE..."
debootstrap --arch=amd64 "$RELEASE" "$CHROOT_DIR" http://deb.debian.org/debian

# Copy custom wallpaper
if [ -f "$WALLPAPER_PATH" ]; then
    echo "Copying custom wallpaper..."
    mkdir -p "$CHROOT_DIR/usr/share/backgrounds"
    cp "$WALLPAPER_PATH" "$CHROOT_DIR/usr/share/backgrounds/custom_wallpaper.jpg"
else
    echo "Warning: Wallpaper file not found at $WALLPAPER_PATH"
fi

# Mount necessary filesystems
echo "Mounting filesystems for chroot..."
mount --bind /dev "$CHROOT_DIR/dev"
mount --bind /proc "$CHROOT_DIR/proc"
mount --bind /sys "$CHROOT_DIR/sys"

# Copy resolv.conf for internet access in chroot
cp /etc/resolv.conf "$CHROOT_DIR/etc/resolv.conf"

# Chroot and configure system
echo "Entering chroot to configure system..."
chroot "$CHROOT_DIR" /bin/bash << 'EOF'
set -e

# Update package lists
apt-get update

# Install custom packages
apt-get install -y linux-image-amd64 grub2 $CUSTOM_PACKAGES

# Set up locale
echo "en_US.UTF-8 UTF-8" > /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/default/locale

# Set up timezone
echo "America/New_York" > /etc/timezone
dpkg-reconfigure -f noninteractive tzdata

# Configure XFCE wallpaper
mkdir -p /etc/xfce4/xfconf/xfce-perchannel-xml
cat << 'EOT' > /etc/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-desktop" version="1.0">
  <property name="backdrop" type="empty">
    <property name="screen0" type="empty">
      <property name="monitor0" type="empty">
        <property name="image-path" type="string" value="/usr/share/backgrounds/custom_wallpaper.jpg"/>
        <property name="image-style" type="int" value="5"/> <!-- 5 = stretched -->
      </property>
    </property>
  </property>
</channel>
EOT

# Set up GRUB
echo "GRUB_TIMEOUT=5" >> /etc/default/grub
update-grub

# Install casper for persistence
apt-get install -y casper

# Clean up
apt-get clean
rm -rf /tmp/*

exit
EOF

# Unmount filesystems
echo "Unmounting filesystems..."
umount "$CHROOT_DIR/dev" "$CHROOT_DIR/proc" "$CHROOT_DIR/sys"

# Create squashfs filesystem
echo "Creating squashfs filesystem..."
mksquashfs "$CHROOT_DIR" "$SQUASHFS_DIR/filesystem.squashfs" -comp xz

# Set up ISO structure
echo "Setting up ISO structure..."
mkdir -p "$ISO_DIR/casper" "$ISO_DIR/isolinux"
cp "$CHROOT_DIR/boot/vmlinuz-"* "$ISO_DIR/casper/vmlinuz"
cp "$CHROOT_DIR/boot/initrd.img-"* "$ISO_DIR/casper/initrd.gz"

# Copy GRUB configuration
cat << 'EOF' > "$ISO_DIR/boot/grub/grub.cfg"
set default="0"
set timeout=5

menuentry "Start $DISTRO_NAME (persistent)" {
    linux /casper/vmlinuz boot=casper persistent quiet splash --
    initrd /casper/initrd.gz
}

menuentry "Start $DISTRO_NAME (live)" {
    linux /casper/vmlinuz boot=casper quiet splash --
    initrd /casper/initrd.gz
}
EOF

# Create GRUB configuration for isolinux (BIOS)
cat << 'EOF' > "$ISO_DIR/isolinux/isolinux.cfg"
include /boot/grub/grub.cfg
EOF

# Create manifest
chroot "$CHROOT_DIR" dpkg-query -W --showformat='${Package} ${Version}\n' > "$ISO_DIR/casper/filesystem.manifest"

# Create ISO
echo "Creating ISO image..."
grub-mkrescue -o "$ISO_OUTPUT" "$ISO_DIR" -- -volid "$DISTRO_NAME"

# Clean up
echo "Cleaning up..."
rm -rf "$WORK_DIR"

echo "Custom ISO created at $ISO_OUTPUT"
echo "To create a persistent USB, use a tool like mkusb or Rufus with a casper-rw partition."
exit 0
