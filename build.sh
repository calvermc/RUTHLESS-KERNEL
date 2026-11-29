#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK_DIR="${WORK_DIR:-$ROOT/work}"
OUT_DIR="${OUT_DIR:-$ROOT/out}"
SOURCE_DIR="${SOURCE_DIR:-$WORK_DIR/Xiaomi_Kernel_OpenSource}"
SOURCE_REPO="https://github.com/MiCode/Xiaomi_Kernel_OpenSource.git"
SOURCE_BRANCH="dandelion-q-oss"
DEFCONFIG="angelica_defconfig"
JOBS="${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)}"

for tool in git make aarch64-linux-gnu-gcc; do
    command -v "$tool" >/dev/null 2>&1 || {
        echo "Missing required tool: $tool" >&2
        echo "On Debian/Ubuntu install: git build-essential bc bison flex libssl-dev gcc-aarch64-linux-gnu" >&2
        exit 1
    }
done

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

make O="$OUT_DIR" ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- "$DEFCONFIG"
make O="$OUT_DIR" ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j"$JOBS"

IMAGE="$OUT_DIR/arch/arm64/boot/Image.gz"
if [[ ! -s "$IMAGE" ]]; then
    IMAGE="$OUT_DIR/arch/arm64/boot/Image"
fi
if [[ ! -s "$IMAGE" ]]; then
    echo "Build finished but no arm64 Image/Image.gz was produced." >&2
    exit 1
fi

echo "Kernel image built: $IMAGE"
file "$IMAGE" || true
echo "This is an experimental build artifact, not a verified flashable boot image."
