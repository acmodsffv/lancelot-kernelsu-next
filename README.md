# lancelot KernelSU-Next + SUSFS v2.3.0

Automated GitHub Actions kernel builder for **Xiaomi Redmi 9 (`lancelot`)** running **crDroid 15 (Android 15, Linux 4.14)**.

- **Kernel Base:** `crdroidandroid/android_kernel_xiaomi_mt6768` (`15.0`)
- **Root:** `hestudio-community/KernelSU-Next` (`legacy` branch, `CONFIG_KSU_MANUAL_HOOK=y`)
- **Hiding:** SUSFS `v2.3.0` (`SUS_PATH`, `SUS_MOUNT`, `SUS_KSTAT`, `TRY_UMOUNT`, `SPOOF_UNAME`, `OPEN_REDIRECT`, `SUS_MAP`, `HIDE_KSU_SUSFS_SYMBOLS`)
- **Packaging:** AnyKernel3 flashable zip (`Image.gz-dtb`)

## Flashing Notes
1. Take a backup of `boot` in TWRP first.
2. Restore stock crDroid `boot.img` (or uninstall Magisk completely) so Magisk ramdisk does not conflict with KernelSU-Next.
3. Flash `AnyKernel3-lancelot-KSUN-SUSFS-*.zip` in TWRP.
4. Install official **KernelSU-Next Manager** (`v3.4.2`+) and `susfs4ksu-module` (`v2.x`).
