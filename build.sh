#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK_DIR="${WORK_DIR:-$ROOT/work}"
OUT_DIR="${OUT_DIR:-$ROOT/out}"
SOURCE_DIR="${SOURCE_DIR:-$WORK_DIR/Xiaomi_Kernel_OpenSource}"
SOURCE_REPO="https://github.com/MiCode/Xiaomi_Kernel_OpenSource.git"
SOURCE_BRANCH="dandelion-q-oss"
DEFCONFIG="angelica_defconfig"
JOBS="${JOBS:-2}"

for tool in git make; do
    command -v "$tool" >/dev/null 2>&1 || {
        echo "Missing required tool: $tool" >&2
        exit 1
    }
done

# Prefer the GNU cross-compiler on Linux. On Termux, use Clang/LLVM
# because the Debian aarch64-linux-gnu GCC package is not available there.
if command -v aarch64-linux-gnu-gcc >/dev/null 2>&1; then
    TOOLCHAIN=(CROSS_COMPILE=aarch64-linux-gnu-)
    echo "Using GNU AArch64 cross-compiler."
elif command -v clang >/dev/null 2>&1 && command -v ld.lld >/dev/null 2>&1; then
    TOOLCHAIN=(CC="clang --target=aarch64-linux-gnu" HOSTCC=clang HOSTCXX=clang++ LD=ld.lld AR=llvm-ar NM=llvm-nm OBJCOPY=llvm-objcopy OBJDUMP=llvm-objdump STRIP=llvm-strip)
    echo "Using Clang/LLVM AArch64 cross-compilation."
else
    echo "No supported AArch64 toolchain found." >&2
    echo "Debian/Ubuntu: install gcc-aarch64-linux-gnu." >&2
    echo "Termux: pkg install clang lld llvm make git bc bison flex openssl libelf python perl" >&2
    exit 1
fi

mkdir -p "$WORK_DIR" "$OUT_DIR"

if [[ ! -d "$SOURCE_DIR/.git" ]]; then
    git clone --depth=1 --branch "$SOURCE_BRANCH" "$SOURCE_REPO" "$SOURCE_DIR"
else
    git -C "$SOURCE_DIR" fetch --depth=1 origin "$SOURCE_BRANCH"
    git -C "$SOURCE_DIR" checkout -f FETCH_HEAD
fi

cd "$SOURCE_DIR"
if ! grep -qE '^VERSION = 4$' Makefile ||
   ! grep -qE '^PATCHLEVEL = 9$' Makefile ||
   ! grep -qE '^SUBLEVEL = 190$' Makefile; then
    echo "Unexpected upstream kernel version; expected 4.9.190 baseline." >&2
    exit 1
fi

if [[ ! -f "arch/arm64/configs/$DEFCONFIG" ]]; then
    echo "Missing device defconfig: arch/arm64/configs/$DEFCONFIG" >&2
    exit 1
fi

make O="$OUT_DIR" ARCH=arm64 "${TOOLCHAIN[@]}" "$DEFCONFIG"
make O="$OUT_DIR" ARCH=arm64 "${TOOLCHAIN[@]}" -j"$JOBS"

IMAGE="$OUT_DIR/arch/arm64/boot/Image.gz"
if [[ ! -s "$IMAGE" ]]; then
    IMAGE="$OUT_DIR/arch/arm64/boot/Image"
fi
if [[ ! -s "$IMAGE" ]]; then
    echo "Build finished but no arm64 Image/Image.gz was produced." >&2
    exit 1
fi

echo "Kernel image built: $IMAGE"
if command -v file >/dev/null 2>&1; then
    file "$IMAGE"
fi
echo "This is an experimental build artifact, not a verified flashable boot image."
