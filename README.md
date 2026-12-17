# Pitch Black Recovery for Redmi Pad Pro (RUAN + DIZI — unified)

Pitch Black Recovery (PBRP) device/recovery resources for the **Redmi Pad Pro**
(Wi-Fi, `dizi`) and **Redmi Pad Pro 5G** (5G, `ruan`) — and their POCO Pad
rebrands. Both are the same Qualcomm **SM7435** ("parrot") hardware with or
without a 5G modem, so this is a **unified recovery**: one build serves both
variants.

| | |
|---|---|
| **Device** | Redmi Pad Pro / POCO Pad (`dizi`, WiFi) · Redmi Pad Pro 5G / POCO Pad 5G (`ruan`, 5G) |
| **Platform** | Qualcomm SM7435-AB Snapdragon 7s Gen 2 (`parrot`) |
| **Display** | 12.1" LCD, 2560×1600 (WQXGA), 120 Hz, native orientation |
| **Recovery** | Pitch Black Recovery (PBRP), OmniROM base |
| **Kernel** | Linux 6.6 ([noble6/kernel_xiaomi_ruan-6.6](https://github.com/noble6/kernel_xiaomi_ruan-6.6)) · toffee variant ([toffee_kernel_xiaomi_ruan](https://github.com/noble6/toffee_kernel_xiaomi_ruan)) |
| **Device trees** | [device_xiaomi_ruan-6.6](https://github.com/noble6/device_xiaomi_ruan-6.6) · [device_xiaomi_ruan-kernel-6.6](https://github.com/noble6/device_xiaomi_ruan-kernel-6.6) · [vendor_xiaomi_ruan-6.6](https://github.com/noble6/vendor_xiaomi_ruan-6.6) |
| **Recovery** | PitchBlack Recovery Project ([manifest_pb](https://github.com/PitchBlackRecoveryProject/manifest_pb), `android-12.1` = PBRP 4.0) |
| **Kernel reference** | [Clyra-Flip](https://github.com/isiddharthsarkar/Clyra-Flip) (alternate kernel/tooling reference) |

## Unified RUAN / DIZI support

There is a single product, **pbrp_ruan_dizi**, and one recovery image. At
runtime `recovery/root/system/bin/set-device-codename.sh` sets
`ro.product.device` / `ro.build.product` to `ruan` (5G) or `dizi` (WiFi) based
on the installed firmware, so AnyKernel3 and ROM zips flash cleanly on either
variant from the very same image.

Lunch targets:

```
lunch pbrp_ruan_dizi-eng     # unified build (recommended)
lunch pbrp_ruan_dizi-userdebug
lunch pbrp_ruan-eng          # alias — same image, ruan identity
lunch pbrp_dizi-eng          # alias — same image, dizi identity
```

## Device sources used

Synced via `.repo/local_manifests/pbrp-ruan-dizi.xml`:

- `device/xiaomi/ruan-kernel` → https://github.com/noble6/device_xiaomi_ruan-kernel-6.6 (branch `axion`, prebuilt 6.6 kernel Image/dtbo)

Cloned on-demand to a temp directory by `scripts/fetch-prebuilts.sh`
(never synced into the tree — their LineageOS `*.bp` files conflict with
PBRP's Soong build):

- `vendor_xiaomi_ruan-6.6` → https://github.com/noble6/vendor_xiaomi_ruan-6.6 (branch `axion`, vendor firmware/modules)

Upstream references for the prebuilt kernel and hardware config (not cloned
or synced; the built kernel Image ships in the ruan-kernel tree above):

- https://github.com/noble6/kernel_xiaomi_ruan-6.6 (branch `axion`)
- https://github.com/noble6/toffee_kernel_xiaomi_ruan (branch `main`)
- https://github.com/noble6/device_xiaomi_ruan-6.6 (branch `axion`)
- https://github.com/isiddharthsarkar/Clyra-Flip (alternate kernel reference)

The unified device tree lives at `device/xiaomi/ruan_dizi/` in this repo.

## Build

### Requirements (Linux build host)
```
repo, openjdk-17-jdk, git, clang, bison, flex, build-essential,
zip, zlib1g-dev, libncurses5-dev, libxml2-utils, xsltproc, python3
```
(Do not enable ccache: the Android Soong build system explicitly
disallows it in the compiler PATH and the build fails if it is used.)

### Steps
```bash
# 1. Initialize the PBRP manifest (android-12.1 = PBRP 4.x)
#    The local manifest in .repo/local_manifests/ of this repo is preserved
#    by repo init and picked up automatically -- do not copy it onto itself.
repo init -u https://github.com/PitchBlackRecoveryProject/manifest_pb.git -b android-12.1 --depth=1

# 2. Sync all sources (uses -j4)
repo sync -c -j4 --force-sync --no-clone-bundle --no-tags

# 3. Stage kernel/modules/firmware prebuilts + download Magisk.apk
#    into the device tree
bash scripts/fetch-prebuilts.sh

# 4. Environment + lunch
source build/envsetup.sh
lunch pbrp_ruan_dizi-eng

# 5. Build with clang at -j4 (as requested)
mka recoveryimage -j4
```

The recovery image is produced at
`out/target/product/ruan_dizi/recovery.img` and can be flashed to the
recovery partition. Use `scripts/package-pbrp-zip.sh` to bundle it with
all addons into the flashable zip.

### CI / GitHub Actions

`.github/workflows/build.yml` builds the tree on every push/dispatch:

- Initializes the PBRP manifest (`PBRP_BRANCH`, default `android-12.1` = PBRP 4.0)
- `repo sync -j4` (local manifest in `.repo/local_manifests/` is preserved by `repo init` and picked up automatically)
- Stages prebuilts via `scripts/fetch-prebuilts.sh`
- Compiles with **clang** at **`-j4`** (`J_VAL=-j4`)
- Packages both **recovery.img** and a **flashable .zip** following PBRP's
  official naming convention:
  `PBRP-<device>-<version>-<date>-<time>-UNOFFICIAL.zip`
  (e.g. `PBRP-RUAN-DIZI-4.0-20261217-143022-UNOFFICIAL.zip`)
- Uploads both `.img` and `.zip` as workflow artifacts

`.github/workflows/publish-release.yml` runs automatically when a build
succeeds (`workflow_run`) and creates a GitHub **Release** on the Releases
page:

- Downloads the build artifacts via the `gh` CLI
- Parses version + build timestamp from the artifact filename
- Creates a release tagged `PBRP-<version>-<build_time>` (prerelease,
  UNOFFICIAL) — e.g. `PBRP-4.0-20261217-143022`
- Uploads both the `.zip` (primary) and `.img` as release assets

Every successful build gets its **own release entry** on the Releases page.
Multiple same-day builds with the same version never collide because the
build timestamp (`YYYYMMDD_HHMMSS`) is embedded in both the filename and
the tag. Old releases are never overwritten (`RECREATE=false`).

Trigger either workflow manually from the **Actions** tab (`Run workflow`)
choosing the PBRP branch, product (`pbrp_ruan_dizi` / `pbrp_ruan` /
`pbrp_dizi`) and PBRP version (default `4.0`).

`.github/workflows/validate.yml` runs on push/PR: checks required files,
parses the manifest XML and workflow YAML, and shellchecks the scripts.

## Repository layout

```
.
├── .repo/local_manifests/pbrp-ruan-dizi.xml   # repo sync sources (kernel/vendor/device)
├── docs/about.html                            # about section
├── .github/workflows/
│   ├── build.yml                              # clang -j4 CI build
│   ├── publish-release.yml                    # auto-publish to Releases page
│   └── validate.yml                           # tree validation
├── ci/
│   ├── config.sh                              # shared build defaults
│   └── build-pbrp.sh                          # lunch + mka clang -j4
├── scripts/
│   ├── fetch-prebuilts.sh                     # stages kernel + modules
│   └── package-pbrp-zip.sh                    # packages flashable .zip
├── deps.lock                                  # pinned upstream revisions
├── .gitignore
└── device/xiaomi/ruan_dizi/                   # unified device tree
    ├── AndroidProducts.mk                     # pbrp_ruan_dizi / ruan / dizi lunch targets
    ├── BoardConfig.mk                         # board, display, partitions, modules
    ├── device.mk                              # product glue (inherits omni common)
    ├── pbrp_ruan_dizi.mk                      # unified product settings
    ├── pbrp_ruan.mk                           # ruan alias product
    ├── pbrp_dizi.mk                           # dizi alias product
    ├── vendorsetup.sh                         # PBRP build variables
    ├── system.prop / vendor.prop
    ├── recovery/root/                         # ramdisk (fstab, init, scripts)
    └── recovery/addons/                       # flashable addons (Magisk, etc.)
        └── Magisk/                            # Magisk addon zip
```

## Notes

- The build targets **PBRP 4.0** (`android-12.1` manifest branch).
  Version `4.0` is used in the flashable zip filename per PBRP convention.
- The build is configured for a **clang -j4** compile (`J_VAL=-j4`) per
  request. Adjust `J_VAL` in the workflow dispatch or `ci/config.sh` for
  larger runners.
- A prebuilt kernel must be staged (`scripts/fetch-prebuilts.sh`) before
  building; `BoardConfig.mk` warns if `prebuilt/kernel` is missing.
- Two artifacts are produced per build:
  1. `recovery.img` — raw recovery image (flash via fastboot)
  2. `PBRP-<device>-4.0-<date>-<time>-UNOFFICIAL.zip` — flashable zip
     containing recovery.img + ALL addons bundled (flash once, everything installs)

- Addons bundled in the flashable zip (flashed automatically when you flash
  the zip — no need to flash each one separately):
  - **Remove Lockscreen** — removes lockscreen password/PIN/pattern (bundled script)
  - **Magisk** — root access (Magisk.apk installed to /data/magisk.apk)
  - **ADB Enabler** — enables ADB debugging in recovery
  - **Disable Force Encrypt** — patches fstab to disable forced encryption on /data
  - **Lagfix / Trim** — runs the recovery's fstrim on /data and /cache
  - **Clear Dalvik Cache** — deletes Dalvik/ART cache (rebuilt on next boot; standalone addon, bundled via the Speed Up step)
  - **Reset Battery Stats** — deletes batterystats for relearn from full charge
  - **Fix Contexts** — restores SELinux contexts on /data/system
  - **Media Rescan** — deletes media store databases to force a rescan
  - **Remove FRP** — wipes the FRP partition header if present (own devices only)
  - **Speed Up** — by Siddharth_Sarkar: wipes cache & Dalvik cache, clears caches/junk and prunes old backups (keeps 3 newest; includes the Clear Dalvik action)

- Individual addon updater-scripts are also kept in
  `device/xiaomi/ruan_dizi/recovery/addons/<addon_name>/` for reference or
  standalone flashing if needed.
- This tree targets PBRP `android-12.1`. For Android 14-based PBRP lines,
  switch `PBRP_BRANCH` and review `PRODUCT_SHIPPING_API_LEVEL` in `device.mk`.
