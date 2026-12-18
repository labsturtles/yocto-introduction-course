#!/usr/bin/env bash

# Module 02 - U-Boot Build from Source
# Raspberry Pi 4 Model B - Bootable SD image generator

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BOOT_DIR="$SCRIPT_DIR/boot-files"
CHECKSUM_FILE="$SCRIPT_DIR/boot-files.sha256"

IMAGE="${1:-$SCRIPT_DIR/uboot-rpi4b.img}"
IMAGE_SIZE="256M"
VOLUME_LABEL="UBOOT"

LOOP_DEV=""
MOUNT_DIR=""

cleanup() {
    if [[ -n "$MOUNT_DIR" ]]; then
        if mountpoint -q "$MOUNT_DIR"; then
            sudo umount "$MOUNT_DIR" || true
        fi
    fi

    if [[ -n "$LOOP_DEV" ]]; then
        sudo losetup -d "$LOOP_DEV" || true
    fi

    if [[ -n "$MOUNT_DIR" ]]; then
        rmdir "$MOUNT_DIR" 2>/dev/null || true
    fi
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

echo "=== Raspberry Pi 4B U-Boot SD Image Generator ==="

# Check required tools.
for tool in parted mkfs.vfat losetup mount umount \
            mountpoint truncate sha256sum sudo \
            mktemp lsblk sync udevadm; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "ERROR: Required tool not found: $tool"
        exit 1
    fi
done

# Check input files.
if [[ ! -d "$BOOT_DIR" || ! -f "$CHECKSUM_FILE" ]]; then
    echo "ERROR: Boot files or checksum manifest missing."
    exit 1
fi

# Prevent accidental overwrite.
if [[ -e "$IMAGE" || -L "$IMAGE" ]]; then
    echo "ERROR: Image already exists: $IMAGE"
    exit 1
fi

echo "=== Verifying source boot files ==="

(
    cd "$BOOT_DIR"
    sha256sum -c "$CHECKSUM_FILE"
)

sudo -v

echo "=== Creating RAW disk image ==="

mkdir -p "$(dirname "$IMAGE")"
(
    set -o noclobber
    : > "$IMAGE"
)
truncate -s "$IMAGE_SIZE" "$IMAGE"

echo "=== Creating MBR partition table ==="

parted "$IMAGE" --script \
    mklabel msdos \
    mkpart primary fat32 1MiB 100%

parted "$IMAGE" unit s print

echo "=== Attaching loop device ==="

LOOP_DEV="$(sudo losetup --find --show --partscan "$IMAGE")"
PARTITION="${LOOP_DEV}p1"

sudo udevadm settle

for attempt in {1..10}; do
    [[ -b "$PARTITION" ]] && break
    sleep 1
done

if [[ ! -b "$PARTITION" ]]; then
    echo "ERROR: Loop partition not found."
    exit 1
fi

echo "Loop device: $LOOP_DEV"
echo "Partition: $PARTITION"

lsblk "$LOOP_DEV"

echo "=== Formatting FAT32 partition ==="

sudo mkfs.vfat -F 32 -n "$VOLUME_LABEL" "$PARTITION"

echo "=== Mounting partition ==="

MOUNT_DIR="$(mktemp -d)"
sudo mount "$PARTITION" "$MOUNT_DIR"

echo "=== Copying boot files ==="

sudo cp -r "$BOOT_DIR/." "$MOUNT_DIR/"
sync

echo "=== Verifying copied files ==="

(
    cd "$MOUNT_DIR"
    sha256sum -c "$CHECKSUM_FILE"
)

echo "=== Unmounting and releasing loop device ==="

sync
sudo umount "$MOUNT_DIR"
sudo losetup -d "$LOOP_DEV"

LOOP_DEV=""

rmdir "$MOUNT_DIR"
MOUNT_DIR=""

echo "=== Generated image ==="

ls -lh "$IMAGE"
parted "$IMAGE" unit s print

echo "=== Image SHA256 ==="

sha256sum "$IMAGE"

echo "=== SD image generation completed successfully ==="
