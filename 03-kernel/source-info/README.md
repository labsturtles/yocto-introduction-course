# Corresponding Source Information

## Linux kernel

Repository:
https://github.com/raspberrypi/linux.git

Commit:
04e2f7d34355570454fa70d8d35d8da85e7307f4

Version:
6.18.68

Configured release:
6.18.68-v8-javier-mainar

Distributed artifacts:

- boot-files/Image
- boot-files/bcm2711-rpi-4-b.dtb

The kernel configuration and build script are included
in the Module 03 directory.

The source archive is:

    linux-6.18.68-source.tar.gz

SHA256:

    15a8272c5e88158ef1595a7606e28f1d3304b6eb3558bfc771744c27da16659b

The source archive is intended to be distributed through
the GitHub Release associated with hw03-kernel.

## U-Boot

Repository:
https://source.denx.de/u-boot/u-boot.git

Version:
v2024.10

Commit:
f919c3a889f0ec7d63a48b5d0ed064386b0980bd

Distributed artifact:

    boot-files/u-boot.bin

The original U-Boot build and source information are
documented in Module 02 under tag hw02-uboot.

The U-Boot configuration is also included in this
directory.

## Raspberry Pi firmware

Repository:
https://github.com/raspberrypi/firmware.git

Commit:
65b6a5a78b5b8e9e9f1832ade0bb8749bca72c98

Distributed firmware artifacts:

- boot-files/start4.elf
- boot-files/fixup4.dat

These files were reused from Module 02.

The Broadcom firmware license is included in the
licenses directory.

## Device Tree overlay

Artifact:

    boot-files/overlays/disable-bt.dtbo

The overlay source corresponds to the Raspberry Pi Linux
source commit used in this module.

Source location:

    arch/arm/boot/dts/overlays/disable-bt-overlay.dts

The overlay source and its reconstruction procedure were
also documented in Module 02.

## License information

Upstream copyright notices and license terms are retained.

The corresponding Linux source, configuration and build
instructions are provided separately from the binary
artifacts where appropriate.

Firmware redistribution remains subject to the original
Broadcom license conditions.
