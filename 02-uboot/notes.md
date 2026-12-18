# Module 02 - U-Boot Build from Source

## 1. Objective

Build U-Boot from upstream source code for the Raspberry Pi 4
Model B, prepare a bootable SD card and verify its operation
on physical hardware through a serial console.

## 2. Development Environment

| Component | Description |
|---|---|
| Host operating system | Ubuntu 24.04.3 LTS |
| Host architecture | x86_64 |
| Target board | Raspberry Pi 4 Model B |
| Target architecture | AArch64 / ARM64 |
| SoC | Broadcom BCM2711 |
| CPU | Quad-core ARM Cortex-A72 |
| Target RAM | 2 GB |
| Cross-compiler | GCC 13.3.0 |
| GNU Binutils | 2.42 |
| GNU Make | 4.3 |
| Device Tree Compiler | 1.7.0 |
| Python | 3.12.3 |
| Git | 2.43.0 |
| SD card | 64 GB |
| Serial terminal | MobaXterm |
| SD image flashing tool | Balena Etcher |

## 3. U-Boot Source Code

Repository:

https://source.denx.de/u-boot/u-boot.git

Release: v2024.10

Commit:

    f919c3a889f0ec7d63a48b5d0ed064386b0980bd

The repository was downloaded using:

```bash
git clone --depth=1 --branch v2024.10 \
    https://source.denx.de/u-boot/u-boot.git
```

### Full Clone vs Shallow Clone

A full clone downloads the complete repository history,
allowing developers to inspect previous commits, investigate
regressions and work with different versions.

A shallow clone downloads a limited commit history, reducing
download time and disk usage.

Since this assignment requires building a specific U-Boot
release, a shallow clone is sufficient.

## 4. Board Configuration

The following documentation was consulted:

- doc/board/broadcom/raspberrypi.rst
- doc/build/gcc.rst
- configs/rpi_arm64_defconfig

The selected configuration is:

    rpi_arm64_defconfig

This configuration supports multiple 64-bit Raspberry Pi
models, including the Raspberry Pi 4 Model B.

Relevant configuration options:

    CONFIG_ARM=y
    CONFIG_ARM64=y
    CONFIG_POSITION_INDEPENDENT=y
    CONFIG_ARCH_BCM283X=y
    CONFIG_TARGET_RPI_ARM64=y
    CONFIG_DEFAULT_DEVICE_TREE="bcm2711-rpi-4-b"
    CONFIG_OF_BOARD=y

The configuration uses the Device Tree supplied by the
board firmware.

## 5. Cross-Compilation

The target processor implements the ARMv8-A architecture.
A 64-bit AArch64 cross-compiler was selected.

The cross-compilation environment was configured using:

```bash
export CROSS_COMPILE=aarch64-linux-gnu-
export ARCH=arm64
```

The build was performed outside the source directory:

```bash
make O=build rpi_arm64_defconfig
make O=build -j$(nproc)
```

Using an out-of-tree build keeps generated files separate
from the original source code.

The O=build option must be used consistently during
configuration and compilation.

The -j option enables parallel compilation using the
available host CPU cores.

Build exit status: 0

## 6. Generated Boot Binaries

| File | Size |
|---|---:|
| u-boot.bin | 634376 bytes |
| bcm2711-rpi-4-b.dtb | 36792 bytes |

The generated U-Boot ELF executable was verified using:

- file
- aarch64-linux-gnu-readelf
- aarch64-linux-gnu-objdump

The ELF verification confirmed:

- ELF64 format
- Little-endian architecture
- AArch64 machine type
- Statically linked executable
- Position-independent executable

The raw U-Boot binary was also compared with
u-boot-nodtb.bin using cmp.

The comparison was successful.

## 7. Device Tree

The Device Tree describes the hardware configuration
of the target board.

The selected Device Tree is:

    bcm2711-rpi-4-b.dtb

Device Tree filenames identify the Broadcom SoC and
the corresponding Raspberry Pi board model and variant.

Examples:

| Board | Device Tree |
|---|---|
| Raspberry Pi 4 Model B | bcm2711-rpi-4-b.dtb |
| Raspberry Pi 2 Model B | bcm2836-rpi-2-b.dtb |

The generated Device Tree was inspected using fdtget.

Results:

    Model: Raspberry Pi 4 Model B
    Compatible: raspberrypi,4-model-b brcm,bcm2711
    Device Tree version: 17

Physical inspection through U-Boot also confirmed four
CPU nodes compatible with arm,cortex-a72.

## 8. Raspberry Pi Firmware

Repository:

https://github.com/raspberrypi/firmware.git

Branch: master

Commit:

    65b6a5a78b5b8e9e9f1832ade0bb8749bca72c98

The repository was downloaded using:

```bash
git clone --depth=1 --single-branch --branch master \
    https://github.com/raspberrypi/firmware.git
```

The following firmware files were selected:

- start4.elf
- fixup4.dat
- overlays/disable-bt.dtbo

### Raspberry Pi Boot Firmware Differences

Earlier Raspberry Pi models conventionally load
bootcode.bin from the SD card before loading the
remaining firmware.

The Raspberry Pi 4 uses an EEPROM-based bootloader.
Therefore, bootcode.bin is not required for this setup.

The Raspberry Pi 4 uses BCM2711-specific firmware files,
including start4.elf and fixup4.dat.

Earlier models normally use start.elf and fixup.dat.

## 9. Boot Configuration

The following config.txt file was created:

```ini
enable_uart=1
kernel=u-boot.bin
arm_64bit=1
dtoverlay=disable-bt
```

Configuration parameters:

| Parameter | Purpose |
|---|---|
| enable_uart=1 | Enables the UART interface |
| kernel=u-boot.bin | Selects U-Boot as the boot executable |
| arm_64bit=1 | Requests 64-bit execution |
| dtoverlay=disable-bt | Requests disabling onboard Bluetooth |

For a 32-bit configuration, arm_64bit=1 would be
removed or replaced with arm_64bit=0.

### UART Observation

Although the disable-bt overlay was included, the
active serial driver reported by U-Boot was:

    serial_bcm283x_mu

The active serial device was:

    serial@7e215040

This corresponds to the mini UART rather than the PL011.

The exact reason why the expected UART reassignment
did not occur was not investigated further.

The serial console operated successfully at 115200 baud.

## 10. Bootable SD Image

Instead of formatting a physical SD card directly
under Linux, a RAW disk image was generated.

Image characteristics:

| Parameter | Value |
|---|---|
| Image filename | uboot-rpi4b.img |
| Image size | 256 MiB |
| Partition table | MBR / DOS |
| Sector size | 512 bytes |
| Partition start sector | 2048 |
| Partition end sector | 524287 |
| Partition size | 255 MiB |
| Filesystem | FAT32 |
| Volume label | UBOOT |

The image was created using:

- truncate
- parted
- losetup
- mkfs.vfat
- mount
- cp
- sync
- umount

The image was transferred to Windows and flashed
to a physical microSD card using Balena Etcher.

The original image SHA256 is recorded in:

    sd-image.sha256

## 11. Boot Files

The FAT32 partition contains:

    boot-files/
    |-- bcm2711-rpi-4-b.dtb
    |-- config.txt
    |-- fixup4.dat
    |-- start4.elf
    |-- u-boot.bin
    `-- overlays/
        `-- disable-bt.dtbo

All six files passed SHA256 verification.

## 12. Automated Image Generation

The create-sd-image.sh script was developed to
regenerate the bootable RAW image automatically.

Required Ubuntu packages:

```bash
sudo apt install parted dosfstools util-linux udev
```

Example:

```bash
./create-sd-image.sh \
    "$HOME/Yocto/images/uboot-rpi4b-new.img"
```

The output image must not already exist.

The script:

- Verifies the source boot files.
- Creates a 256 MiB RAW image.
- Creates an MBR partition table.
- Creates a FAT32 partition.
- Copies the boot files.
- Verifies the copied files using SHA256.
- Releases the temporary loop device.
- Calculates the image SHA256.

The script was successfully tested on December 18, 2026.

All six source and destination files passed SHA256
verification.

Script exit status: 0

The regenerated image has the same partition layout
and boot file contents as the original image.

The complete image checksums differ because filesystem
metadata and disk identifiers may vary.

Physical boot testing was performed on the original
image, not on the regenerated test image.

## 13. Physical Hardware Setup

The Raspberry Pi 4 Model B was connected to a Windows
computer using a 3.3 V TTL USB-to-UART adapter.

UART wiring:

| Raspberry Pi pin | Signal | USB-UART adapter |
|---|---|---|
| Pin 6 | GND | GND |
| Pin 8 | GPIO14 / TX | RX |
| Pin 10 | GPIO15 / RX | TX |

The Raspberry Pi was powered separately through USB-C.

Serial settings:

    Baud rate: 115200
    Data bits: 8
    Parity: None
    Stop bits: 1
    Flow control: None

## 14. Physical Boot Verification

U-Boot successfully started on the Raspberry Pi 4
Model B and provided an interactive serial console.

Reported version:

    U-Boot 2024.10 (Dec 17 2026 - 13:46:32 +0100)

Interactive prompt:

    U-Boot>

The following hardware information was verified:

- Raspberry Pi 4 Model B
- ARM64 build
- Broadcom BCM2711
- Four Cortex-A72 CPU nodes in the Device Tree
- 2 GB nominal RAM
- SD card access
- UART console
- Driver model
- FAT and EXT4 filesystem support

## 15. SD Card Verification

The physical SD card was detected as MMC device 1.

    mmc@7e340000: 1 (SD)

Reported characteristics:

| Parameter | Value |
|---|---|
| Nominal capacity | 64 GB |
| Reported capacity | 59.6 GiB |
| SD version | 3.0 |
| Bus speed | 50 MHz |
| Bus width | 4-bit |
| Partition table | DOS / MBR |
| Partition | mmc 1:1 |
| Filesystem | FAT32 |
| Volume label | UBOOT |

All six boot files were located on the SD card.

## 16. CRC32 Integrity Verification

The original boot binaries were checked on the Ubuntu
host using Python zlib.crc32.

The same files were loaded from the physical SD card
into Raspberry Pi memory and checked using the
U-Boot crc32 command.

| File | Host CRC32 | Target CRC32 | Result |
|---|---|---|---|
| u-boot.bin | d47b0cf6 | d47b0cf6 | PASS |
| bcm2711-rpi-4-b.dtb | 645bf541 | 645bf541 | PASS |

Both files produced matching CRC32 values.

This provides an additional integrity check between
the host-generated binaries and the physical SD card.

## 17. Verification Results

| Test | Result |
|---|---|
| U-Boot source checkout | PASS |
| ARM64 configuration | PASS |
| Cross-compilation | PASS |
| ELF architecture verification | PASS |
| Raw binary verification | PASS |
| Device Tree verification | PASS |
| Firmware preparation | PASS |
| Boot file SHA256 verification | PASS |
| RAW SD image creation | PASS |
| Automated image generation | PASS |
| Physical Raspberry Pi boot | PASS |
| Interactive UART console | PASS |
| MMC and partition access | PASS |
| FAT32 filesystem access | PASS |
| U-Boot CRC32 comparison | PASS |
| Device Tree CRC32 comparison | PASS |

Overall technical result: PASS

## 18. Questions and Observations

The following points were identified during the assignment:

- The O=build option must be retained for an out-of-tree
  build during both configuration and compilation.

- The raw U-Boot binary may be incorrectly identified
  by generic file-signature detection tools. The ELF
  executable and binary comparison provide more useful
  verification in this case.

- The Raspberry Pi 4 EEPROM bootloader eliminates the
  need for bootcode.bin in this configuration.

- The disable-bt overlay did not produce the expected
  PL011 UART selection. Further investigation would
  require checking firmware overlay application and
  Device Tree compatibility.

- Regenerated FAT32 disk images may have different
  SHA256 values despite containing identical boot files.

- The hash command was not available in the selected
  U-Boot configuration. CRC32 was used instead.

## 19. Delivery Files

| File | Description |
|---|---|
| notes.md | Assignment documentation |
| build.log | U-Boot compilation output |
| verification.log | Host and target verification results |
| verification-commands.txt | Verification procedure |
| serial-console.log | Compiled transcript of serial console excerpts |
| u-boot.config | Generated U-Boot configuration |
| boot-files/ | Required boot files |
| boot-files.sha256 | Boot file SHA256 checksums |
| boot-files.crc32 | Boot file CRC32 checksums |
| sd-image.sha256 | Original RAW image checksum |
| create-sd-image.sh | Automated image generation script |
| image-generation.log | Image regeneration test output |
| LICENCE.broadcom | Broadcom firmware licence |

The serial console log was assembled from actual console
excerpts collected during the verification process.

It is not a continuous raw terminal capture. The initial
boot banner is unavailable. Hardware serial numbers and
MAC addresses were redacted for public distribution.

The complete 256 MiB RAW image is not included in the
Git repository. It can be regenerated using the
provided script.

## 20. Conclusion

U-Boot v2024.10 was successfully cross-compiled from
upstream source code for the Raspberry Pi 4 Model B.

A bootable FAT32 SD image was created and flashed to
a physical microSD card.

U-Boot was successfully started on real hardware and
verified through an interactive UART console.

The generated U-Boot binary and Device Tree were
verified using matching host and target CRC32 values.

An automated script was also developed and tested to
regenerate the bootable SD image.

The technical objectives of Module 02 were achieved.

## 21. Additional Investigation: Bluetooth Overlay

### Source Identification

The original Bluetooth overlay was traced to the exact
Raspberry Pi Linux kernel revision recorded in the
firmware repository.

Linux repository:

https://github.com/raspberrypi/linux.git

Kernel version: 6.18.68

Commit:

    04e2f7d34355570454fa70d8d35d8da85e7307f4

The original Device Tree source and its required GPIO
header were downloaded from this revision.

### Overlay Reproducibility

The source requires C preprocessing because it contains
a C-style include directive.

The source was preprocessed using cpp and compiled
using dtc with symbol generation enabled.

The resulting binary was identical to the original
firmware overlay.

| Parameter | Original | Recompiled |
|---|---|---|
| Size | 1073 bytes | 1073 bytes |
| SHA256 comparison | PASS | PASS |
| Binary comparison | PASS | PASS |

SHA256:

    ea69d22dedc607fee75eec57d8a4cc0f0eab93cd75393e61a64c49fbac912d02

The build-overlay.sh script provides an automated
procedure for reproducing the overlay binary.

### Device Tree Compatibility

The disable-bt overlay requires five external symbols.

| Symbol | Available in U-Boot DTB |
|---|---|
| uart0 | Yes |
| uart1 | Yes |
| uart0_pins | No |
| bt | No |
| bt_pins | No |

An offline overlay application test was performed
using fdtoverlay.

The operation failed with:

    FDT_ERR_NOTFOUND

This confirms that the overlay cannot be applied
using libfdt to the original U-Boot-generated DTB.

The missing symbols provide a possible explanation
for the observed use of the mini UART rather than
the PL011 UART.

The exact firmware-side overlay application behavior
was not directly verified.

The original boot files were not modified because
physical U-Boot boot and serial communication were
already successful.

### Source Code and Licences

The delivery includes:

- Original U-Boot v2024.10 source archive.
- Original U-Boot licence files.
- Generated U-Boot build configuration.
- Broadcom firmware redistribution licence.
- Raspberry Pi Bluetooth overlay source code.
- Required GPIO binding header.
- Linux kernel GPL version 2 licence text.
- Overlay compilation script.

The Bluetooth overlay source does not contain an
individual SPDX licence identifier.

The exact source revision and build procedure are
provided for traceability and reproducibility.

The overlay-specific licensing status has not been
independently established.

All original upstream copyright and licence notices
are preserved in the included source files.

## 22. Additional Delivery Files

| File | Description |
|---|---|
| source/u-boot-v2024.10.tar.gz | Original U-Boot source archive |
| source/raspberrypi-linux/ | Original Bluetooth overlay source and GPIO header |
| source.sha256 | Source file SHA256 checksums |
| licenses/u-boot/ | Original U-Boot licence files |
| licenses/raspberrypi-linux/ | Linux kernel licence |
| build-overlay.sh | Automated overlay compilation script |
| overlay-build.log | Overlay compilation and binary comparison results |

The GPIO binding header is dual-licensed under
GPL-2.0 OR BSD-2-Clause.

The overlay build script completed successfully
with exit status 0.

The rebuilt overlay is byte-for-byte identical
to the original firmware overlay.
