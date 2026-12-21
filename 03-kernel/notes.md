# Module 03 - The Linux Kernel

Author: Javier Mainar

## 1. Kernel source selection

The Raspberry Pi downstream Linux kernel was selected
instead of the mainline kernel because it provides
board-specific configurations, drivers and Device Tree
support for the Raspberry Pi 4.

Repository:
https://github.com/raspberrypi/linux.git

Source commit:
04e2f7d34355570454fa70d8d35d8da85e7307f4

Kernel version: 6.18.68

The assignment did not provide an individually assigned
kernel revision in the available document. The selected
commit matches the Raspberry Pi firmware used in Module 02.

No tracked kernel source files were modified.

## 2. Kernel configuration

The initial configuration was generated using:

    make O=build ARCH=arm64 bcm2711_defconfig

The generated .config contains the selected kernel
configuration options.

The menuconfig interface was used to inspect and modify
the kernel configuration.

The original local version suffix was preserved:

    CONFIG_LOCALVERSION="-v8"

It was extended with a personal identifier:

    CONFIG_LOCALVERSION="-v8-javier-mainar"

The final kernel release is:

    6.18.68-v8-javier-mainar

Both the original and modified configurations are included
in the delivery.

## 3. Cross-compilation

The kernel was built on an Ubuntu 24.04.3 LTS x86_64 host.

Architecture: arm64
Cross-compiler: aarch64-linux-gnu-gcc 13.3.0
GNU Binutils: 2.42
Parallel build jobs: 12

The build generated the following artifacts:

- ARM64 Linux Image.
- AArch64 vmlinux ELF executable.
- Raspberry Pi 4 Device Tree.
- 1938 kernel modules.

The build completed successfully.

## 4. Root filesystem and storage

A minimal Debian 13.8 ARM64 root filesystem was created
using debootstrap and QEMU user-mode emulation.

The SD card image contains two partitions:

- FAT32 BOOT partition, 512 MiB.
- EXT4 ROOTFS partition, approximately 3.5 GiB.

FAT32 is required for the Raspberry Pi firmware boot files.
EXT4 provides the Linux root filesystem.

The root filesystem includes systemd, udev, kmod,
network configuration utilities and basic system tools.

Kernel modules were installed using modules_install and
INSTALL_MOD_PATH.

Module dependencies were generated using depmod.

All 1938 installed modules passed the kernel release
vermagic verification.

## 5. Physical hardware boot

The kernel was booted on a physical Raspberry Pi 4
Model B Rev 1.2 with 2 GB RAM.

The custom U-Boot 2024.10 bootloader from Module 02
was reused.

The kernel Image was loaded manually from the FAT32
partition using U-Boot.

The Linux Device Tree was inspected separately.
The firmware-processed Device Tree was selected for
the final boot to preserve board-specific fixups and
the disable-bt overlay.

Linux was started using the booti command without
an initramfs.

The root filesystem was mounted successfully and
systemd provided a login prompt on ttyAMA0.

## 6. Problems encountered and solutions

### Unexpected kernel version suffix

An additional plus character appeared in the generated
kernel release.

Explicit LOCALVERSION= was used consistently to prevent
the unwanted suffix.

### Stale generated kernel release

After modifying CONFIG_LOCALVERSION, the generated
kernel release initially retained the previous value.

Running make prepare regenerated the required files.

### Root filesystem ownership

The initial root filesystem directory was owned by
the host user.

Its ownership was corrected to root:root with mode 755.

The affected systemd packages were reconfigured
successfully.

### Locale warnings

The minimal Debian installation produced locale warnings.

C.UTF-8 was configured as the system locale.

### MMC device numbering

The SD card device number changed compared with Module 02.

The correct device was identified using mmc list,
mmc dev and mmc part.

The final boot used MMC device 0.

### Device Tree overlay compatibility

The U-Boot Device Tree from Module 02 did not contain
all symbols required by the disable-bt overlay.

The Linux-generated Raspberry Pi Device Tree provided
the required symbols.

The overlay was verified offline using fdtoverlay.

Runtime verification confirmed that PL011 was enabled,
the mini UART was disabled and Bluetooth was disabled.

### Initial serial output uncertainty

An initial terminal excerpt ended at Starting kernel.

A later capture confirmed successful Linux startup
without recompiling or modifying the kernel.

The exact reason for the initially incomplete terminal
output was not established.

### U-Boot automatic network boot

When autoboot was not interrupted, U-Boot attempted
PXE and TFTP network boot.

These attempts failed because no boot server was
configured.

Manual loading of the kernel from the SD card succeeded.

### System clock

The Raspberry Pi has no battery-backed RTC and the
minimal Debian system has no configured NTP service.

Consequently, absolute timestamps in runtime logs may
be incorrect.

Relative boot measurements are not affected by this
wall-clock limitation.

### Optional hardware warnings

The kernel reported missing Wi-Fi firmware, missing
regulatory database, framebuffer initialization errors
and a PCIe link-down condition.

These issues were not resolved because the assignment
focuses on kernel boot, serial access and verification.

Ethernet, DHCP and DNS were verified successfully.

### Runtime evidence transfer

SSH and SCP clients were not installed in the target
root filesystem.

The evidence files were compressed using tar and gzip,
then transferred over the local Ethernet network using
Bash TCP redirection and a Netcat receiver.

The initial TCP connection timed out. The receiver
configuration and firewall were investigated.

The transfer subsequently succeeded without installing
additional packages on the Raspberry Pi.

GZIP integrity, file extraction, kernel configuration
and boot artifact checksums were verified on the host.

## 7. Running kernel verification

The following commands confirmed the running kernel:

    uname -a
    cat /proc/version
    cat /proc/cmdline

The running kernel release was:

    6.18.68-v8-javier-mainar

The kernel configuration was extracted using:

    modprobe configs
    zcat /proc/config.gz

The extracted configuration matched the original
build configuration byte for byte.

Kernel configuration SHA256:

fbb2de262ae443f791c39921bae9487b8503dc23123999b14f112c91a9793f0c

Kernel Image SHA256:

9b591e78b2157c69868767281c09a6eeaff78b31e181f978896a308ae162b66c

The Image, U-Boot, Device Tree and disable-bt overlay
checksums matched the original host artifacts.

The configs kernel module was successfully loaded
and unloaded.

## 8. Stretch goal: UART boot performance

Three independent boots were performed at each speed.

115200 baud:
    7.839 s
    7.201 s
    7.216 s

9600 baud:
    43.480 s
    43.340 s
    43.376 s

Mean startup time at 115200 baud: 7.419 s
Mean startup time at 9600 baud: 43.399 s

Additional mean startup time: 35.980 s
Slowdown factor: 5.85
Boot time increase: 484.99 percent

The measurements were obtained using systemd-analyze.

All six boots completed successfully with zero failed
systemd services.

The same kernel release, root filesystem and logging
level were used throughout the experiment.

Most of the measured increase occurred during the
userspace initialization phase.

With 8N1 framing, 9600 baud provides a theoretical
throughput of 960 bytes per second, compared with
11520 bytes per second at 115200 baud.

Slow serial console output can delay system startup.
Production embedded systems can benefit from reduced
console verbosity or higher serial transmission speeds.

The measurements exclude EEPROM, firmware and U-Boot
startup time.

The first test may include first-boot initialization.
No detailed tracing was performed to isolate individual
sources of blocking or logging latency.

The final restoration boot at 115200 baud took 7.493 s
and was excluded from the six benchmark measurements.

## 9. Evidence limitations

The serial logs contain actual terminal output collected
during the experiment.

Some logs are excerpts rather than uninterrupted original
serial captures. Missing lines were not fabricated.

The full initial U-Boot banner is missing from the
available final Linux boot capture.

Sensitive hardware and network identifiers were redacted
where identified.

## 10. Conclusion

A custom ARM64 Linux kernel was successfully compiled,
deployed and booted on a physical Raspberry Pi 4.

The running kernel identity, configuration, modules and
boot artifacts were verified successfully.

The UART performance stretch goal was completed.

The individually assigned kernel revision remains
unconfirmed.
