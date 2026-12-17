# PBRP Addons for Redmi Pad Pro (ruan_dizi)

All addons below are **bundled into the single flashable zip**
(`PBRP-<device>-4.0-<date>-<time>-UNOFFICIAL.zip`) and are flashed
automatically when you flash that zip — you do not flash them one by one.
The per-addon directories below hold the reference `updater-script` for
each addon (also usable as standalone zips).

| Addon | Directory | Bundled action |
|-------|-----------|----------------|
| **Remove Lockscreen** | `Remove_Lockscreen/` | Runs the bundled `remove_lockscreen_pass.sh` (from `recovery/root/system/bin/`) to clear lockscreen credentials in `/data/system`. |
| **Magisk** | `Magisk/` | Copies `Magisk.apk` (staged by `scripts/fetch-prebuilts.sh`) to `/data/magisk.apk`. Install it from your file manager. |
| **ADB Enabler** | `Adb_Enabler/` | Sets ADB/debuggable properties for recovery debugging. |
| **Disable Force Encrypt** | `Disable_ForceEncrypt/` | Patches `/etc/recovery.fstab` with the recovery's toybox/busybox `sed` to strip the FBE v2 force-encrypt flags. |
| **Lagfix / Trim** | `Lagfix/` | Runs the recovery's own `fstrim` on `/data` and `/cache`. |
| **Clear Dalvik Cache** | `ClearDalvik/` | Deletes `/data/dalvik-cache` and `/cache/dalvik-cache` (rebuilt on next boot). |
| **Reset Battery Stats** | `ResetBatteryStats/` | Deletes `batterystats.bin` so Android relearns usage from a full charge. |
| **Fix Contexts** | `FixContexts/` | Runs `restorecon -R /data/system` to restore default SELinux contexts. |
| **Media Rescan** | `MediaRescan/` | Deletes media store databases (not media files) to force a media rescan. |
| **Remove FRP** | `RemoveFRP/` | Zeroes the `frp` partition header if present (own/authorised devices only). |
| **Speed Up** | `SpeedUp/` | By Siddharth_Sarkar: wipes cache & Dalvik cache, then clears system/app caches and junk folders, prunes old SwiftBackup/MIUI backups (keeps 3 newest). Payload: `SpeedUp/Script/clearall.sh`, log at `/Download/Speed-Up-by-Siddharth_Sarkar.log`. In the bundled zip the standalone Clear Dalvik step is folded into this step. |

Notes:

- The bundled `updater-script` (`recovery/addons/updater-script`) flashes
  `recovery.img` first, then applies every addon above in one flash.
- No BusyBox binary or host "NDK tools" tarball is bundled: busybox.net
  publishes no aarch64 build at the previously used URL, host tools are
  x86_64 and cannot run on the arm64 device, and every recovery already
  ships toybox/busybox/fstrim.
- `scripts/package-pbrp-zip.sh` fails the packaging step if
  `addons/Magisk.apk` is missing, because the updater-script extracts it
  unconditionally (`package_extract_file` would abort the flash).
