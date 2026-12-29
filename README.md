# Orion Kernel — POCO F4 (`munch`)

**Orion Kernel** is a custom **Linux 6.18 (Android Common Kernel)** build for the **POCO F4 / Redmi K40S (`munch` / `munchin`, SM8250)**, maintained as a standalone repository with full commit history and GPL-2.0 compliance.

## Features

- **Linux 6.18 (ACK)** (`6.18.71-Orion`) built with **LLVM/Clang 23** and `pahole v1.30`
- **Dual ROM Variants (same codebase, separate zips):**
  - **HyperOS / MIUI zip** (`OrionKernel-*-HyperOS-*.zip`) — enables 0.1 mm panel dimension scaling (`CONFIG_QCOM_SDE_PANEL_DIM_TENTHS_MM=y`) required by MIUI/HyperOS HWC (fixes gesture thresholds such as Telegram swipe-to-reply)
  - **AOSP zip** (`OrionKernel-*-AOSP-*.zip`) — keeps standard mm panel dimensions for AOSP-based ROMs
- **Root & Hiding:** Integrated **BakaSU** (with multi-manager support: BakaSU, noroiSU, BjiiSu, official KernelSU, KOWX712/KernelSU) + **SuSFS v2.4.0** (tracepoint hook disabled)
- **True Bypass Charging:** Built-in `/sys/class/power_supply/battery/bypass_charging` (`0`/`1`) with automatic safety cutoffs (unplug, ≤15% SoC, >48°C)
- **Battery & Idle:** `RCU_LAZY` enabled by default + `WQ_POWER_EFFICIENT_DEFAULT=y`, `BBR` + `FQ`, `MGLRU`, `lz4` ZRAM, `TEO` cpuidle
- **Security / SELinux:** Enforces Android netlink boundary permissions (`nlmsg_readpriv` / `nlmsg_getneigh`) without `netlink_xperm`
- **Compatibility:** HyperOS 1 / Android 14 fixes (`brightness_clone`, `pidfs` `EPOLLIN`, firmware SELinux fallback, SM8250 DT node naming, touch sensitivity tables)

## Branches

- **`main`** — stable production releases (every manual workflow run on `main` publishes a GitHub Release with both zips and changelog)
- **`test`** — testing branch (workflow runs produce downloadable **artifacts only**, no GitHub Release)

## Downloads & Companion Module

- **Kernel zips:** [Releases](https://github.com/Cypher-Emm/orion-kernel-munch/releases)
- **Companion WebUI tweaks module:** [Cypher-Emm/orion-kernel-tweaks](https://github.com/Cypher-Emm/orion-kernel-tweaks) (bootloader lock spoof, fast modem recovery, live bypass charging, charge limit, and optional tuning — zero idle CPU)

## Flashing Notes

1. Back up your current **`boot`**, **`vendor_boot`**, and **`dtbo`** partitions first — the `Image`, `dtb`, and `dtbo.img` in each zip belong together.
2. Flash the matching zip (**HyperOS** or **AOSP**) via recovery or kernel flasher and reboot.
3. **HyperOS 1 (Android 14) users:** To prevent the *"internal problem with your device"* boot popup, add a `<kernel version="6.18.0" level="5">` (`CONFIG_MMU=y`) entry to `/system/etc/vintf/compatibility_matrix.5.xml` via a KernelSU module or ROM patch.

## Building

- **GitHub Actions (recommended, phone-friendly):** **Actions → Build Orion Kernel → Run workflow**
  - Select branch (`main` for a Release, `test` for artifact-only testing), variant (`both`, `HyperOS`, or `AOSP`), and semantic release tag (e.g. `v1.0.0`).
- **Locally:** see [`munch/README.md`](munch/README.md).

## Credits & Acknowledgments

- **[olzhas0986](https://github.com/olzhas0986/kernel_munch-6.18)** — primary credit for the Linux 6.18 (ACK) bring-up on POCO F4 (`munch`), `munch/build.sh`, DT/display/audio/power drivers, and HyperOS 1 compatibility fixes
- **[dikarazan2-bit](https://github.com/dikarazan2-bit/kernel_munch-6.18)** — BakaSU + SuSFS v2.4.0 integration reference
- **[Luckyfr1945](https://github.com/Luckyfr1945/ki-kernel-for-munch)** — MIUI/HyperOS `dsi_panel.c` 0.1 mm panel dimension fix
- **[Hyakei](https://github.com/Hyakei/kernel_munch-6.18)** — SM8250 DT node naming fix
- **[simonpunk](https://gitlab.com/simonpunk/susfs4ksu)** — SuSFS
- **[BakaSU](https://github.com/tiann/KernelSU)** / **KernelSU** contributors
- **[osm0sis](https://github.com/osm0sis/AnyKernel3)** — AnyKernel3
- **Linux Kernel, Android Common Kernel, Qualcomm, and Xiaomi** contributors

## License

This kernel is distributed under the **GNU General Public License v2.0 (GPL-2.0)**. See [`COPYING`](COPYING) for full terms. Full commit history and original author attributions are preserved in Git.
