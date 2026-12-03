
# Homework 01 - Cross-Compiled C Application and Shared Library

## 1. Development Environment

- Host OS: Ubuntu 24.04.3 LTS
- Host architecture: x86_64
- Target architecture: AArch64 (ARM64) Linux
- Cross-compiler: aarch64-linux-gnu-gcc 13.3.0
- Binutils: GNU Binutils 2.42
- Build system: GNU Make 4.3

## 2. Project Description

This project demonstrates cross-compilation and dynamic linking
using a small C application and a shared library.

The main application calls print_message(), which is implemented
in libmessage.so.

Expected output:

    Hello from a shared library!

## 3. Build Instructions

Select the cross-compilation toolchain:

    export CROSS_COMPILE=aarch64-linux-gnu-

Clean and build the project:

    make clean
    make

The build generates:

- hello: AArch64 executable
- libmessage.so: AArch64 shared library

The complete build output is recorded in build.log.

## 4. Position-Independent Code

The shared library object is compiled using -fPIC.

This option generates position-independent code, allowing the
shared library to be loaded at different virtual memory addresses
without requiring fixed code addresses.

The -shared option creates the shared library.

## 5. Cross-Compilation

The executable and shared library are compiled for AArch64 Linux.

A successful compilation does not mean that the executable can
run directly on the x86_64 development host.

The generated machine instructions target a different CPU
architecture.

The file command confirms that both artifacts use AArch64 ELF.

## 6. Dynamic Linking

The executable is linked against libmessage.so using:

    -L. -lmessage

ELF inspection confirms:

- hello contains a NEEDED entry for libmessage.so.
- print_message is undefined (UND) in hello.
- print_message is defined in libmessage.so.
- libmessage.so depends on libc.so.6.

The compiler optimized the printf() call in message.c into
puts(), which is provided by the standard C library (libc.so.6).

## 7. Runtime Library Search Path

The project uses an $ORIGIN-based RUNPATH.

The linker option is:

    -Wl,-rpath,'$ORIGIN'

$ORIGIN refers to the directory containing the executable.

This allows the dynamic loader to locate libmessage.so when
both files are placed in the same directory.

No absolute path from the development host is embedded.

The target must also provide a compatible AArch64 dynamic
loader and C runtime.

## 8. Verification

The following tools were used:

- file: verifies ELF architecture and file type.
- readelf -d: inspects dynamic dependencies and RUNPATH.
- readelf --dyn-syms: inspects dynamic symbols.

The verification results are saved in verification.log.

## 9. Hardware Execution

Not performed.

Running on ARM64 hardware is optional according to the
assignment instructions. Cross-compilation and host-side
ELF verification complete the required checkpoints.

## 10. Problems Encountered

The AArch64 cross-compiler and binutils were initially missing
from the Ubuntu development host.

They were installed using:

    sudo apt install gcc-aarch64-linux-gnu binutils-aarch64-linux-gnu

The project then compiled successfully with exit status 0.
