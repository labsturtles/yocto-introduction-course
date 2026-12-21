# Raspberry Pi 4 - Manual Linux Boot

## Serial connection

Use a 3.3 V USB-to-TTL adapter.

| Raspberry Pi pin | Function | USB-TTL adapter |
|---|---|---|
| 6 | GND | GND |
| 8 | GPIO14 TX | RX |
| 10 | GPIO15 RX | TX |

Do not connect the adapter power output.

Serial terminal configuration:

- Baud rate: 115200
- Data bits: 8
- Parity: None
- Stop bits: 1
- Flow control: None

## Boot partition

The FAT32 partition contains:

    Image
    u-boot.bin
    bcm2711-rpi-4-b.dtb
    start4.elf
    fixup4.dat
    config.txt
    overlays/disable-bt.dtbo

## U-Boot commands

Interrupt automatic boot.

    version
    mmc list
    mmc dev 0
    mmc rescan
    mmc part

Load and verify the kernel:

    fatload mmc 0:1 ${kernel_addr_r} Image
    setenv kernel_size ${filesize}
    crc32 ${kernel_addr_r} ${kernel_size}

Expected kernel size:

    29182464 bytes

Expected CRC32:

    349e5fbe

Inspect the original Linux Device Tree:

    fatload mmc 0:1 ${fdt_addr_r} bcm2711-rpi-4-b.dtb
    crc32 ${fdt_addr_r} ${filesize}
    fdt addr ${fdt_addr_r}
    fdt print / model

Expected original Device Tree CRC32:

    8561ce0c

Select the firmware-processed Device Tree:

    fdt addr ${fdt_addr}
    fdt print /aliases serial0
    setenv fdt_high

Configure Linux:

    setenv bootargs console=ttyAMA0,115200 root=PARTUUID=34ec5d80-02 rootfstype=ext4 rootwait rw loglevel=7

Boot the kernel:

    booti ${kernel_addr_r} - ${fdt_addr}

Do not use saveenv.

The PARTUUID and MMC device number correspond to the
SD image created for this assignment. Verify these
values when using a different image.

## Expected result

    Debian GNU/Linux 13 rpi4-yocto ttyAMA0

After login:

    uname -a
    cat /proc/version
    cat /proc/cmdline

Expected kernel release:

    6.18.68-v8-javier-mainar

## UART benchmark

Repeat the boot with:

    console=ttyAMA0,9600

Keep all other boot arguments unchanged.

Change the serial terminal to 9600 baud when Linux starts.

Measure startup time:

    stty -F /dev/ttyAMA0 speed
    systemd-analyze time
    systemctl is-system-running
    systemctl --failed --no-pager

Restore the normal 115200 baud configuration after
completing the experiment.
