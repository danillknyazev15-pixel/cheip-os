#!/bin/sh
# Build what the Motorola Moto G6 (motorola-ali, SDM450) needs besides the
# shared system: lk2nd for the boot partition (install.json). The kernel
# lives inside the rootfs image (extlinux from pmOS_boot), so pmbootstrap
# export has no boot.img for this device - this script puts lk2nd there.
#   build.sh <pmaports-dir> <repo-dir>
# Needs git, make and an ARM toolchain; installs the toolchain when it is
# missing (CI has none, a porter's machine usually does). No vendor files.
set -eu
REPO_ROOT="$(cd "$2" && pwd)"
OUT="$REPO_ROOT/out"
mkdir -p "$OUT"

command -v arm-none-eabi-gcc >/dev/null 2>&1 || {
    sudo apt-get update -qq
    sudo apt-get install -y -qq gcc-arm-none-eabi device-tree-compiler
}

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# The same lk2nd as .github/workflows/lk2nd-ali.yml: msm8916-mainline with
# the cheip-sd patch (SD write for the web installer, WinUSB for WebUSB)
# and the ali match, so one image serves the installer and the flash docs.
git clone --depth 1 https://github.com/msm8916-mainline/lk2nd "$WORK/lk2nd"
cd "$WORK/lk2nd"
git apply "$REPO_ROOT/lk/cheip-sd.patch"
make TOOLCHAIN_PREFIX=arm-none-eabi- lk2nd-msm8953 \
     LK2ND_COMPATIBLE="motorola,ali" \
     LK2ND_DTB_HINT="sdm450-motorola-ali" \
     LK2ND_RAMOOPS_DEFAULT="1" \
     CHEIP_FASTBOOT_WINDOW=6000 \
     -j"$(nproc)"
cp build-lk2nd-msm8953/lk2nd.img "$OUT/boot.img"
