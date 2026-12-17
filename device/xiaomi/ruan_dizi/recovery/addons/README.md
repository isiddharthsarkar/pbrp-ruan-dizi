# PBRP Addons for Redmi Pad Pro (ruan_dizi)

The following addons are available in `device/xiaomi/ruan_dizi/recovery/addons/`
and can be flashed from within PBRP's **Addons** menu:

| Addon | Path | Description |
|-------|------|-------------|
| **Magisk** | `recovery/addons/Magisk/` | Installs Magisk APK to `/data/magisk.apk` for root access. Install the APK from your file manager after flashing. |
| **Disable Force Encrypt** | `recovery/addons/Disable_ForceEncrypt/` | Disables forced encryption on `/data` so custom ROMs can boot without encryption issues. |
| **ADB Enabler** | `recovery/addons/Adb_Enabler/` | Enables ADB in recovery by setting `persist.service.adb.enable`, `ro.debuggable`, and related properties. |
| **Lagfix / Trim** | `recovery/addons/Lagfix/` | Runs `fstrim` on `/data` and `/cache` to reclaim unused blocks and improve storage performance. |
| **Remove Lockscreen** | `recovery/addons/Remove_Lockscreen/` | Removes the lockscreen password/PIN/pattern from the current system. |
| **NDK Tools** | `recovery/addons/NDK_Tools/` | Installs useful NDK/recovery utilities (`fstrim`, `buffff`, `e2fsck`, etc.) to `/tmp/`. |

## Packaging Addons

Each addon directory contains an `updater-script` (Android recovery update binary script).
To package an addon into a flashable zip:

```bash
cd device/xiaomi/ruan_dizi/recovery/addons/<addon_name>
zip -r <addon_name>.zip META-INF/  # if META-INF exists
# or:
zip -r <addon_name>.zip updater-script
```

PBRP's Addons menu can flash these zips directly from recovery.

## Main Recovery Flasher

`recovery/addons/updater-script` — flashes the main `recovery.img` to the recovery
partition. This is used by the build's flashable zip (`PBRP-<device>-4.0-...-UNOFFICIAL.zip`).
