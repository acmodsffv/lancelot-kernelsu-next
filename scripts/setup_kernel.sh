#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK_DIR="${1:-$PWD/kernel_workspace}"
KERNEL_DIR="$WORK_DIR/android-kernel"

KSUN_REPO="https://github.com/hestudio-community/KernelSU-Next.git"
KSUN_COMMIT="1e19a8dbf5ac59f731113f1a5673f36808bf532f"

mkdir -p "$WORK_DIR"

if [ ! -d "$KERNEL_DIR/.git" ]; then
  echo "[+] Cloning crDroid 15.0 mt6768 kernel..."
  git clone --depth=1 -b 15.0 https://github.com/crdroidandroid/android_kernel_xiaomi_mt6768.git "$KERNEL_DIR"
fi

cd "$KERNEL_DIR"

echo "[+] Cloning KernelSU-Next (legacy @ $KSUN_COMMIT)..."
rm -rf KernelSU-Next
git clone "$KSUN_REPO" -b legacy KernelSU-Next
git -C KernelSU-Next checkout "$KSUN_COMMIT"

echo "[+] Wiring drivers/kernelsu..."
ln -sf "../KernelSU-Next/kernel" drivers/kernelsu
grep -q 'drivers/kernelsu/Kconfig' drivers/Kconfig || \
  sed -i '/^endmenu$/i source "drivers/kernelsu/Kconfig"' drivers/Kconfig
grep -q 'kernelsu/' drivers/Makefile || \
  printf '\nobj-$(CONFIG_KSU) += kernelsu/\n' >> drivers/Makefile

echo "[+] Installing SUSFS v2.3.0 core files..."
cp -f "$REPO_ROOT/susfs/fs/susfs.c" fs/susfs.c
cp -f "$REPO_ROOT/susfs/include/linux/susfs.h" include/linux/susfs.h
cp -f "$REPO_ROOT/susfs/include/linux/susfs_def.h" include/linux/susfs_def.h

echo "[+] Applying patches..."
for p in "$REPO_ROOT"/patches/*.patch; do
  echo "    Applying $(basename "$p")"
  git apply --whitespace=nowarn "$p"
done

DEFCONFIG="arch/arm64/configs/lancelot_defconfig"
echo "[+] Updating $DEFCONFIG..."
sed -i 's/^CONFIG_LOCALVERSION=.*/CONFIG_LOCALVERSION="-proton-ksun"/' "$DEFCONFIG"
cat >> "$DEFCONFIG" <<'EOF'

# KernelSU-Next + SUSFS v2.3.0 (non-GKI 4.14 manual hooks)
CONFIG_KSU=y
CONFIG_KSU_MANUAL_HOOK=y
# CONFIG_KSU_KPROBES_HOOK is not set
# CONFIG_KPROBES is not set
CONFIG_OVERLAY_FS=y
CONFIG_OVERLAY_FS_REDIRECT_DIR=y
CONFIG_OVERLAY_FS_INDEX=y
CONFIG_KALLSYMS=y
CONFIG_KALLSYMS_ALL=y
CONFIG_KSU_SUSFS=y
CONFIG_KSU_SUSFS_SUS_PATH=y
CONFIG_KSU_SUSFS_SUS_MOUNT=y
CONFIG_KSU_SUSFS_SUS_KSTAT=y
CONFIG_KSU_SUSFS_SPOOF_UNAME=y
CONFIG_KSU_SUSFS_ENABLE_LOG=y
CONFIG_KSU_SUSFS_HIDE_KSU_SUSFS_SYMBOLS=y
CONFIG_KSU_SUSFS_SPOOF_CMDLINE_OR_BOOTCONFIG=y
CONFIG_KSU_SUSFS_OPEN_REDIRECT=y
CONFIG_KSU_SUSFS_SUS_MAP=y
EOF

echo "[+] Kernel tree setup complete at $KERNEL_DIR"
