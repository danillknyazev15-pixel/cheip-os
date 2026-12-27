# Motorola Moto G6 (`motorola-ali`, XT1925)

Cheip OS port for the Motorola Moto G6 (2018, `qcom-msm8953` / SDM450).

## Working Hardware
- **Boot:** Standalone boot via `lk2nd` flashed to `boot` (built by
  `.github/workflows/lk2nd-ali.yml`, `LK2ND_COMPATIBLE=motorola,ali`,
  DTB hint `sdm450-motorola-ali`), Cheip OS (`pmOS_boot` + `pmOS_root`
  as an MBR disk image) on `userdata`.
- **Display:** 1080x2160 IPS through MIPI DSI, mainline `msm_dpu`/MDP5
  (`qcom,msm8953-mdp5`), fb `msmdrmfb`, `card0-DSI-1 status: connected`.
  The console login prompt shows; a native KMS compositor has the same
  connector and mode to work with.
- **Touchscreen:** FocalTech `ft5x06` (`generic ft5x06 (01)` in
  `/proc/bus/input/devices`, event1).
- **Keys:** `gpio-keys` (volume), `pm8941_pwrkey` (power), `pm8941_resin`.
- **Battery:** `qcom-battery` reports capacity and status
  (`99%, Not charging` seen over USB); `qcom-smbchg-usb` reports the USB
  supply.
- **USB:** gadget CDC NCM on `usb0` (phone `172.16.42.1`, DHCP for the PC
  is `172.16.42.2`), `sshd` on by default. The image carries no `adbd`:
  adb does not apply, ssh is the way in.
- **GPU:** Adreno 506, kernel-side `/dev/dri/renderD128` present
  (`msm.ko`). Mesa userspace ships with the shell image and was not in
  the console-only test image, so GL is untested until then.

## Not working yet
Backlight control, Wi-Fi (`wlan0` registers but was never brought up),
Bluetooth, audio, modem (calls/SMS/data), camera, sensors (two IIO
devices register, untested), auto-rotation, charging while plugged in
(seen only at 99%), suspend. None of these are blocking for the shell:
it reads what the hardware offers at run time.

## Kernel (`kernel/`)
No device patches yet: the generic `linux-postmarketos-qcom-msm8953`
from pmaports boots the phone as it is. Anything that changes goes here
as a numbered patch, one change per boot.

## Boot chain
`MBM-2.1 (unlocked)` → `lk2nd` (boot partition) → `extlinux.conf` from
`pmOS_boot` → kernel + initramfs → `pmOS_root` on userdata. The userdata
image is an MBR disk (`partition_type=msdos`, `boot_filesystem=ext2`
from `device-qcom-msm8953`'s deviceinfo), so lk2nd finds the kernel the
same way it does on the other msm8953 devices.

## Install

The phone has no usable microSD path: `lk2nd` goes to `boot`, Cheip OS
goes to `userdata` (userdata is erased).

### 1. Back up the stock boot partition (once)
From TWRP / rooted Android via ADB:
```sh
adb shell su -c "dd if=/dev/block/bootdevice/by-name/boot of=/sdcard/stock-boot.img"
adb pull /sdcard/stock-boot.img
```

### 2. Flash lk2nd + Cheip OS
```sh
fastboot flash boot motorola-ali-boot.img
fastboot reboot            # hold Volume Down to stay in lk2nd fastboot
fastboot flash userdata motorola-ali.img
fastboot reboot
```
`motorola-ali.img` may be flashed from either fastboot (MBM accepts the
sparse image; lk2nd's own fastboot does too).

### 3. Get in
The phone is on the cable as `172.16.42.1`:
```sh
ssh user@172.16.42.1       # key auth after the first password login
```

### Restore stock boot
Enter the Motorola bootloader (Power + Volume Down) and:
```sh
fastboot flash boot stock-boot.img
fastboot reboot
```
(Restoring Android also requires reflashing/formatting `userdata`.)
