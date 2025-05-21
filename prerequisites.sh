#!/bin/bash
# Script to build a 42Debian ISO with 42 specific packages using live-build
# Run this on a Debian system matching the target distribution (e.g., Bookworm)

# Exit on error
set -e

# variables
ARCH=amd64
# VERSION=
# RELEASE=
# REPO_MIRROR=
# desktop environment
DESKTOPENV=ubiquity-frontend-kde
# DESKTOPENV=ubiquity-frontend-gtk
bkup=.bkup

sudo apt-get update && sudo apt-get install -y \
    debootstrap live-build make git xorriso

# alternatively, download the package and run
# sudo dpkg -i debootstrap_$VERSION.deb

# creates a directory called work, with a chroot directory.
mkdir -p work/chroot
cd work
mkdir -p ${bkup}
# The debootstrap command installs a bare Ubuntu system into work/chroot.
sudo debootstrap --arch=${ARCH} ${RELEASE} chroot

# bind your /dev to the chroot as well (not just devpts). Otherwise, grube-probe will error out and you won't be able to finish the installations. Replace /path/to/chroot/dev with your respective chroot.
sudo mount --bind /dev chroot/dev

# system files for internet in the chroot.
sudo cp /etc/hosts chroot/etc/hosts
sudo cp /etc/resolv.conf chroot/etc/resolv.conf
sudo cp /etc/apt/sources.list chroot/etc/apt/sources.list

# Note: If you are bootstrapping a release of Ubuntu other then the release you are currently running you should substitute the 'sudo cp /etc/apt/sources.list chroot/etc/apt/sources.list' command with the following.
# sudo sed s/<Release-You-Are-On>/<Release-You-Are-Bootstrapping>/ < /etc/apt/sources.list > chroot/etc/apt/sources.list
# sudo sed s/precise/oneiric/ < /etc/apt/sources.list > chroot/etc/apt/sources.list


# Important: Make a backup copy of /sbin/initctl this next step will delete this file. There is a problem with 10.04 upstart package not containing /sbin/initctl.distrib and even after you update upstart the directions for leaving the chroot do not seem to restore this file.
echo -e "Making backup for /sbin/initctl in ${bkup} "
sudo cp -pRP /sbin/initctl ${bkup}
sudo chroot chroot

mount none -t proc /proc
mount none -t sysfs /sys
mount none -t devpts /dev/pts
export HOME=/root
export LC_ALL=C
sudo apt-key adv --keyserver keyserver.ubuntu.com --recv-keys 12345678  #Substitute "12345678" with the PPA's OpenPGP ID.
apt-get update
apt-get install --yes dbus
dbus-uuidgen > /var/lib/dbus/machine-id
dpkg-divert --local --rename --add /sbin/initctl

# There is a current (for Karmic, Lucid, ..., Precise) issue with services running in a chroot: https://bugs.launchpad.net/ubuntu/+source/upstart/+bug/430224.
# A workaround is to link /sbin/initctl to /bin/true.
ln -s /bin/true /sbin/initctl

sudo apt-get --yes upgrade && apt-get install --yes \
    ubuntu-standard casper lupin-casper \
    discover laptop-detect os-prober linux-generic

sudo apt-get install --no-install-recommends network-manager

# Before Maverick, discover named to discover1. Adjust the preceding lines
# accordingly. If you make Lucid Lynx (10.04) base Live system you need install 
# grub2 plymouth-x11 packages:
sudo apt-get install --yes ${DESKTOPENV} grub2 plymouth-x11

# Cleanup the ChRoot Environment
rm /var/lib/dbus/machine-id

# If the following command does not restore this file, then restore from the 
# backup copy.
rm /sbin/initctl
dpkg-divert --rename --remove /sbin/initctl

# Remove upgraded, old linux-kernels if more than one
echo -e "Removing upgraded, old linux-kernels if more than one"
ls /boot/vmlinuz-2.6.**-**-generic > list.txt
sum=$(cat list.txt | grep '[^ ]' | wc -l)

if [ $sum -gt 1 ]; then
dpkg -l 'linux-*' | sed '/^ii/!d;/'"$(uname -r | sed "s/\(.*\)-\([^0-9]\+\)/\1/")"'/d;s/^[^ ]* [^ ]* \([^ ]*\).*/\1/;/[0-9]/!d' | xargs sudo apt-get -y purge
echo -e "Upgraded, old linux-kernels removed"
fi

rm list.txt
####### Removed upgraded, old linux-kernels if more than one END ########

# normal cleanup
apt-get clean

rm -rf /tmp/*

rm /etc/resolv.conf

umount -lf /proc
umount -lf /sys
umount -lf /dev/pts
exit



