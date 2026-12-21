# Module 03 - The Linux Kernel

**Author:** Javier Mainar

## Objective

Cross-compile a custom Linux kernel for the Raspberry Pi 4,
boot it on physical hardware using a previously compiled
U-Boot bootloader, and verify that the running kernel matches
the locally built kernel.

## Hardware

- Raspberry Pi 4 Model B Rev 1.2
- Broadcom BCM2711
- Quad-core ARM Cortex-A72
- 2 GB RAM
- 64 GB microSD card
- USB-to-TTL serial adapter (3.3 V)
- Gigabit Ethernet

## Build environment

- Ubuntu 24.04.3 LTS (x86_64)
- GCC AArch64 cross-compiler 13.3.0
- GNU Binutils 2.42
- GNU Make 4.3

## Software versions

| Component | Version |
|---|---|
| U-Boot | 2024.10 |
| Linux kernel | 6.18.68 |
| Custom kernel release | 6.18.68-v8-javier-mainar |
| Architecture | AArch64 |
| Root filesystem | Debian 13.8 (Trixie) ARM64 |
| Init system | systemd 257.13 |
| Kernel configuration | bcm2711_defconfig |

## Kernel source

Repository:

https://github.com/raspberrypi/linux.git

Exact source commit:

04e2f7d34355570454fa70d8d35d8da85e7307f4

The Raspberry Pi downstream kernel was selected for its
board-specific configuration and hardware support.

The selected commit corresponds to the Raspberry Pi firmware
used in this project. The assignment document did not specify
an individually assigned kernel branch or tag.

No tracked kernel source files were modified.

## Boot architecture

Raspberry Pi EEPROM bootloader
    -> Raspberry Pi firmware
    -> Custom U-Boot
    -> Custom Linux kernel
    -> EXT4 root filesystem
    -> systemd
    -> Serial login

## Storage layout

A 4 GiB disk image was prepared with an MBR partition table.

| Partition | Filesystem | Size | Purpose |
|---|---|---|---|
| 1 | FAT32 | 512 MiB | Firmware, U-Boot, kernel and DTB |
| 2 | EXT4 | Approximately 3.5 GiB | Debian root filesystem |

## Kernel customization

The original local version suffix was preserved and extended:

    CONFIG_LOCALVERSION="-v8-javier-mainar"

The running kernel reports:

    6.18.68-v8-javier-mainar

## Runtime verification

The kernel was successfully booted on physical hardware.

The following checks passed:

- Custom kernel version.
- AArch64 architecture.
- Root filesystem mounted successfully.
- Serial login through PL011 (ttyAMA0).
- Four CPU cores available.
- 1938 installed kernel modules.
- Kernel module loading and unloading.
- Matching module vermagic.
- Matching build and runtime kernel configurations.
- Matching boot artifact SHA256 checksums.
- Ethernet, DHCP and DNS connectivity.
- Systemd operational with no failed services.

## UART boot performance benchmark

Three independent boots were measured at each baud rate.

| Baud rate | Test 1 | Test 2 | Test 3 | Mean |
|---|---:|---:|---:|---:|
| 115200 | 7.839 s | 7.201 s | 7.216 s | 7.419 s |
| 9600 | 43.480 s | 43.340 s | 43.376 s | 43.399 s |

Reducing the console baud rate increased the measured mean
Linux startup time by 35.980 seconds, approximately 5.85 times.

Measurements exclude the EEPROM, firmware and U-Boot stages.

The final restoration boot at 115200 baud took 7.493 seconds
and is not included in the benchmark averages.

See boot-timing.csv and boot-timing.log for the raw measurements
and statistical analysis.

## Rebuilding the kernel

Run:

    ./build-kernel.sh

The script requires the exact source commit and the AArch64
cross-compilation toolchain.

## Evidence

- uname.log
- proc-version.log
- proc-cmdline.log
- Image.sha256
- kernel.config
- running-kernel.config
- runtime-verification.log
- build.log
- verification.log
- boot-timing.csv
- boot-timing.log
- serial console records

The serial records were collected from actual terminal output.
Some records are excerpts rather than uninterrupted original
serial captures.

## Known limitations

- Wi-Fi firmware and regulatory database are not installed.
- Bluetooth is intentionally disabled to enable PL011.
- Graphics and PCIe functionality were not validated.
- The system has no battery-backed RTC or configured NTP service.
- Manual U-Boot boot commands are used.
- The individually assigned kernel revision was not available.
- The first benchmark boot may include first-boot initialization.

These limitations do not prevent successful kernel boot,
serial login or Ethernet operation.

## Licensing

Linux and U-Boot retain their upstream licensing terms.
Raspberry Pi firmware retains its original licensing terms.

See the licenses directory and corresponding source
distribution information.

## Result

Custom Linux kernel successfully built, deployed and verified
on a physical Raspberry Pi 4.

UART performance bonus successfully completed.

## Additional documentation

- [Technical notes](notes.md)
- [Kernel build script](build-kernel.sh)
- [Root filesystem construction](rootfs-instructions.md)
- [Manual boot instructions](boot-instructions.md)
- [Verification commands](verification-commands.txt)
- [Corresponding source information](source-info/README.md)
- [UART benchmark data](boot-timing.csv)
- [UART benchmark analysis](boot-timing.log)
- [Runtime verification](runtime-verification.log)
- [Serial evidence notes](serial-logs-notes.txt)

## Course submission

- Module: 03 - The Linux Kernel
- Branch: course-2026
- Tag: hw03-kernel
