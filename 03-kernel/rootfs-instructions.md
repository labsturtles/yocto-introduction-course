# Debian ARM64 Root Filesystem

## 1. Host requirements

Ubuntu 24.04.3 LTS x86_64 was used as the build host.

Required tools include:

    sudo apt install debootstrap qemu-user-static \
        binfmt-support debian-archive-keyring \
        rsync parted dosfstools e2fsprogs kmod

## 2. Debian bootstrap

A fresh root filesystem directory was prepared:

    ROOTFS_DIR="$HOME/Yocto/rootfs"
    mkdir -p "$ROOTFS_DIR"

The initial Debian ARM64 filesystem was generated using:

    sudo debootstrap \
        --arch=arm64 \
        --foreign \
        --variant=minbase \
        --keyring=/usr/share/keyrings/debian-archive-keyring.gpg \
        trixie \
        "$ROOTFS_DIR" \
        https://deb.debian.org/debian

QEMU user-mode emulation and binfmt_misc allowed ARM64
executables to run on the x86_64 host.

The second bootstrap stage was executed using:

    sudo chroot "$ROOTFS_DIR" \
        /debootstrap/debootstrap --second-stage

The resulting Debian version was 13.8 (Trixie).

## 3. Root filesystem configuration

The root filesystem directory ownership was corrected:

    sudo chown root:root "$ROOTFS_DIR"
    sudo chmod 755 "$ROOTFS_DIR"

The following virtual filesystems were mounted during
root filesystem configuration:

    sudo mount --rbind /dev "$ROOTFS_DIR/dev"
    sudo mount --make-rslave "$ROOTFS_DIR/dev"

    sudo mount -t proc proc "$ROOTFS_DIR/proc"

    sudo mount --rbind /sys "$ROOTFS_DIR/sys"
    sudo mount --make-rslave "$ROOTFS_DIR/sys"

Host DNS information was temporarily provided for package
installation inside the chroot.

A temporary policy-rc.d script returning exit code 101
prevented services from starting during installation.

The Debian repositories included:

- trixie
- trixie-updates
- trixie-security

## 4. Installed packages

The following packages were installed in addition to
the Debian minbase installation:

    systemd
    systemd-sysv
    systemd-resolved
    udev
    kmod
    iproute2
    iputils-ping
    procps
    util-linux
    e2fsprogs
    dosfstools
    nano
    less
    usbutils
    ethtool

Additional dependencies were resolved by APT.

Installation logs are included in the delivery.

The configuration used:

- Hostname: rpi4-yocto
- Locale: C.UTF-8
- Time zone: Europe/Madrid
- Default target: multi-user.target
- Serial console: ttyAMA0

A root password was configured interactively.
Passwords are not included in the delivery.

## 5. Ethernet configuration

The following file was created:

    /etc/systemd/network/20-wired.network

Its contents were:

    [Match]
    Name=eth* en*

    [Network]
    DHCP=yes

The systemd-networkd and systemd-resolved services
were enabled.

The systemd-networkd-wait-online service was disabled.

The resolver configuration used:

    /etc/resolv.conf
        -> ../run/systemd/resolve/stub-resolv.conf

Ethernet, DHCP and DNS were verified on physical hardware.

## 6. Filesystem table

The target /etc/fstab contains:

    LABEL=ROOTFS /     ext4 defaults 0 1
    LABEL=BOOT   /boot vfat defaults 0 2

## 7. Kernel module installation

The modules were installed from the same kernel build
used to generate Image:

    cd ~/Yocto/linux

    sudo make O=build \
        ARCH=arm64 \
        CROSS_COMPILE=aarch64-linux-gnu- \
        LOCALVERSION= \
        INSTALL_MOD_PATH="$ROOTFS_DIR" \
        modules_install

Module dependencies were generated using:

    sudo depmod -b "$ROOTFS_DIR" \
        6.18.68-v8-javier-mainar

A total of 1938 compressed kernel modules were installed.

All modules passed the kernel release vermagic check.

Host-specific build and source symbolic links were removed
from the target module directory.

## 8. Root filesystem cleanup

Before creating the SD card image:

- The APT package cache was cleaned.
- The temporary policy-rc.d file was removed.
- The machine-id was reset for first-boot initialization.
- The D-Bus machine-id referenced /etc/machine-id.
- All temporary virtual filesystem mounts were unmounted.

The resulting root filesystem occupied approximately
348 MiB before deployment.

## 9. SD card image

A 4 GiB raw disk image with an MBR partition table
was created.

Partition layout:

| Partition | Filesystem | Start | Size |
|---|---|---|---|
| 1 | FAT32 | 1 MiB | 512 MiB |
| 2 | EXT4 | 513 MiB | Remaining space |

Filesystem labels:

    BOOT
    ROOTFS

The boot artifacts were copied to the FAT32 partition.

The root filesystem was copied to the EXT4 partition
using rsync with preservation of ownership, permissions,
hard links, ACLs and extended attributes:

    sudo rsync -aHAXx --numeric-ids \
        "$ROOTFS_DIR/" "$MOUNT_ROOTFS/"

Filesystem checks and SHA256 verification were completed
before transferring the compressed image to Windows.

Balena Etcher was used to write the image to a physical
64 GB microSD card.

The complete disk image and root filesystem are not
included in the Git repository.

## 10. Reproducibility limitations

This document records the construction procedure and
configuration used in the original experiment.

APT repositories can change over time, so repeating the
procedure may install newer package revisions.

The procedure is not a guarantee of byte-identical
root filesystem or disk image reproduction.

The target does not contain Wi-Fi firmware, an SSH server,
an SSH client or an NTP synchronization service.

These components were not required for the assignment.

The completed system was verified using the physical
Raspberry Pi serial console and Ethernet interface.
