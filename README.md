# Orion Kernel — POCO F4 (`munch`)

**Orion Kernel** is a custom **Linux 6.18 (Android Common Kernel)** build for the **POCO F4 / Redmi K40S (`munch` / `munchin`, SM8250)**, maintained as a standalone repository under GPL-2.0.

## Features

- **Linux 6.18 (ACK)** (`6.18.71-Orion`) built with **LLVM/Clang 23** and `pahole v1.30`
- **Single Universal Zip:** Auto-detects HyperOS/MIUI vs AOSP panel dimensions at runtime (includes Telegram swipe-to-reply / gesture fix on HyperOS)
- **Widevine L1:** `CONFIG_MUNCH_SECURE_PLAYBACK=y` enabled for secure playback and HDCP 2.3
- **Root & Hiding:** Integrated **BakaSU** (multi-manager support: BakaSU, noroiSU, BjiiSu, KOWSU, KernelSU) + **SuSFS v2.4.0**
- **Security / SELinux:** Enforces Android netlink boundary permissions (`nlmsg_readpriv` / `nlmsg_getneigh`) when `netlink_xperm` is disabled
- **HyperOS & Performance:** `millet`, `process_reclaim`, `msm_performance`, `NoMount`, `schedutil` tuning, and clean Orion build identity/timestamp

## Branches

- **`main`** — stable production releases (manual workflow publishes a GitHub Release with changelog)
- **`test`** — testing branch (manual workflow uploads downloadable **artifacts only**, no GitHub Release)

## Downloads & Companion Module

- **Kernel zips:** [Releases](https://github.com/Cypher-Emm/orion-kernel-munch/releases)
- **Companion WebUI tweaks module:** [Cypher-Emm/orion-kernel-tweaks](https://github.com/Cypher-Emm/orion-kernel-tweaks)

## Flashing Notes

1. Back up your current **`boot`**, **`vendor_boot`**, and **`dtbo`** partitions first — the `Image`, `dtb`, and `dtbo.img` in each zip belong together.
2. Flash the zip in recovery and reboot.
3. **HyperOS 1 (Android 14) users:** To prevent the *"internal problem with your device"* boot popup, add a `<kernel version="6.18.0" level="5">` (`CONFIG_MMU=y`) entry to `/system/etc/vintf/compatibility_matrix.5.xml` via a KernelSU module or ROM patch.

## Building

- **GitHub Actions (phone-friendly):** **Actions → Build Orion Kernel 6.18 → Run workflow**
  - Choose `main` (publishes Release) or `test` (artifact only).
- **Locally:** see [`munch/README.md`](munch/README.md).

## Credits & Acknowledgments

- **[olzhas0986](https://github.com/olzhas0986/kernel_munch-6.18)** — primary credit for the Linux 6.18 (ACK) POCO F4 (`munch`) port, Widevine L1 secure playback stack, runtime HyperOS/AOSP detection, and build system
- **[simonpunk](https://gitlab.com/simonpunk/susfs4ksu)** — SuSFS
- **BakaSU / KernelSU** contributors
- **[osm0sis](https://github.com/osm0sis/AnyKernel3)** — AnyKernel3
- **Linux Kernel, Android Common Kernel, Qualcomm, and Xiaomi** contributors

## License

Distributed under the **GNU General Public License v2.0 (GPL-2.0)**. See [`COPYING`](COPYING).
