#!/bin/bash
# Script to build a 42Debian ISO with 42 specific packages using live-build
# Run this on a Debian system matching the target distribution (e.g., Bookworm)

# Exit on error
set -e

# Variables
BUILD_DIR=./42deb-live-build
DISTRIBUTION=bookworm
ISO_NAME=42-debian-${DISTRIBUTION}
REPO_MIRROR="http://deb.debian.org/debian"

# Step 1: Install live-build and dependencies
echo "Installing live-build and required tools..."
sudo apt update
sudo apt install -y live-build make git xorriso

# Step 2: Set up build directory
echo "Setting up build directory at ${BUILD_DIR}..."
mkdir -p ${BUILD_DIR}
cd ${BUILD_DIR}

# Step 3: Initialize live-build configuration
echo "Configuring live-build for ${DISTRIBUTION}..."
sudo lb config \
    --architecture amd64 \
    --distribution ${DISTRIBUTION} \
    --debian-installer live \
    --archive-areas "main contrib" \
    --mirror-bootstrap ${REPO_MIRROR} \
    --mirror-chroot ${REPO_MIRROR} \
    --mirror-binary ${REPO_MIRROR} \
    --iso-application "42 Debian" \
    --iso-publisher "myousaf-ebinjama" \
    --iso-volume "42Debian ${DISTRIBUTION} $(date +%Y%m%d)"

# Step 4: Create package list
echo "Creating package list for the live system..."
mkdir -p config/package-lists
cat << EOF > config/package-lists/42deb.list.chroot
# Core utilities
vim
nano
curl
wget
git
python3
python3-pip
sudo
neofetch
debian-archive-keyring
zsh
make

# Educational software
gimp
vlc
firefox-esr

# Development tools
build-essential
clang
clangd
gcc
g++
valgrind

# Networking and admin tools
openssh-client
openssh-server
network-manager
htop
net-tools
ufw

# Live system essentials
live-boot
live-config
live-config-systemd
EOF

# Step 5: Optionally include custom .deb packages
# Place any custom .deb files in config/packages.chroot/
# Example: mkdir -p config/packages.chroot
# cp /path/to/custom-package.deb config/packages.chroot/

# Step 6: Add custom configurations (e.g., wallpapers, configs)
echo "Adding custom configurations..."
mkdir -p config/includes.chroot/etc/skel
# Example: Add a custom welcome message
cat << EOF > config/includes.chroot/etc/skel/.bashrc
# Custom bash prompt for university
PS1='\[\e[1;32m\][\u@UniDebian \W]\$\[\e[m\] '
echo "Welcome to 42Debian!"
EOF

# Step 7: Build the ISO
echo "Building the ISO (this may take a while)..."
sudo lb build

# Step 8: Rename and verify the output
if [ -f binary.hybrid.iso ]; then
    mv binary.hybrid.iso ${ISO_NAME}.iso
    echo "ISO created: ${ISO_NAME}.iso"
    md5sum ${ISO_NAME}.iso > ${ISO_NAME}.iso.md5
    echo "MD5 checksum saved to ${ISO_NAME}.iso.md5"
else
    echo "Build failed. Check logs in ${BUILD_DIR}."
    exit 1
fi

# Step 9: Clean up (optional)
# sudo lb clean --purge
# echo "Cleaned build directory."

echo "Build complete! ISO is ready at ${BUILD_DIR}/${ISO_NAME}.iso"
