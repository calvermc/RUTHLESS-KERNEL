# RUTHLESS KERNEL

Experimental kernel development for Xiaomi Redmi 9C (codename: `angelica`, MediaTek MT6765).

## Verified starting point

The official Xiaomi source branch `MiCode/Xiaomi_Kernel_OpenSource:dandelion-q-oss` identifies Redmi 9C, Redmi 9A and POCO C3 as its target devices. Its top-level Makefile reports Linux **4.9.190**, and it contains `arch/arm64/configs/angelica_defconfig`.

This repository does not yet contain a Linux 5.4 port. The 4.9.190 tree is the device-specific baseline for establishing a reproducible build and studying the platform dependencies.

## Build the baseline

On Debian/Ubuntu:

```sh
sudo apt update
sudo apt install -y git build-essential bc bison flex libssl-dev gcc-aarch64-linux-gnu
git clone https://github.com/calvermc/RUTHLESS-KERNEL.git
cd RUTHLESS-KERNEL
chmod +x build.sh
./build.sh
```

On Termux (Android), use packages instead of apt/sudo:

```sh
pkg update && pkg upgrade
pkg install git clang lld llvm make bc bison flex openssl libelf python perl
 git clone https://github.com/calvermc/RUTHLESS-KERNEL.git
cd RUTHLESS-KERNEL
chmod +x build.sh
JOBS=1 ./build.sh
```

Termux uses Clang/LLVM in the build script. Building a large 4.9 kernel on a phone can be slow and may run out of RAM or storage; keep at least several GB of free storage and start with `JOBS=1`. The script checks the upstream branch, kernel version and device defconfig before compiling. Output is placed in `out/`.

## Linux 5.4 port status

A genuine 5.4 port requires more than changing version strings. It needs a compatible MTK platform/BSP integration, device tree and bindings, drivers, modules, vendor interfaces, and boot-image integration. Each component must be ported and tested. No 5.4 bootability is claimed until verified on the device.

## Safety

Build output is experimental and is **not** a verified flashable boot image. Do not flash it until the boot image/DTBO packaging, recovery path, and device-specific hardware tests have been validated.
