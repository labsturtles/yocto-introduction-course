#!/usr/bin/env bash

set -euo pipefail

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

KERNEL_DIR="${1:-$HOME/Yocto/linux}"
KERNEL_DIR="$(cd "$KERNEL_DIR" && pwd)"
BUILD_DIR="$KERNEL_DIR/build"

EXPECTED_COMMIT="04e2f7d34355570454fa70d8d35d8da85e7307f4"
EXPECTED_RELEASE="6.18.68-v8-javier-mainar"

export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-

JOBS="${JOBS:-$(nproc)}"

echo "=== Module 03 - The Linux Kernel ==="

cd "$KERNEL_DIR"

ACTUAL_COMMIT="$(git rev-parse HEAD)"

if [ "$ACTUAL_COMMIT" != "$EXPECTED_COMMIT" ]; then
    echo "ERROR: Unexpected kernel source commit"
    exit 1
fi

if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
    echo "ERROR: Kernel source contains tracked modifications"
    exit 1
fi

mkdir -p "$BUILD_DIR"

cp "$MODULE_DIR/kernel.config" "$BUILD_DIR/.config"

make O="$BUILD_DIR" LOCALVERSION= olddefconfig

make O="$BUILD_DIR" LOCALVERSION= prepare

KERNEL_RELEASE="$(make -s O="$BUILD_DIR" LOCALVERSION= kernelrelease)"

echo "Kernel release: $KERNEL_RELEASE"

if [ "$KERNEL_RELEASE" != "$EXPECTED_RELEASE" ]; then
    echo "ERROR: Unexpected kernel release"
    exit 1
fi

make O="$BUILD_DIR" LOCALVERSION= \
    -j"$JOBS" Image dtbs modules

echo "=== BUILD ARTIFACTS ==="

file "$BUILD_DIR/arch/arm64/boot/Image"

ls -lh \
    "$BUILD_DIR/arch/arm64/boot/Image" \
    "$BUILD_DIR/arch/arm64/boot/dts/broadcom/bcm2711-rpi-4-b.dtb" \
    "$BUILD_DIR/vmlinux"

sha256sum "$BUILD_DIR/arch/arm64/boot/Image"

echo "BUILD_RESULT=PASS"
