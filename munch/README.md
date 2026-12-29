# Building Orion Kernel for POCO F4 (`munch`)

Build the kernel, both device trees, and the flashable AnyKernel3 zip:

```bash
git clone --depth 1 -b main https://github.com/Cypher-Emm/orion-kernel-munch.git
cd orion-kernel-munch
munch/build.sh
```

The zip is `out/OrionKernel-<version>-munch.zip`. It contains `Image`, `dtb`, and `dtbo.img`, and automatically detects HyperOS/MIUI vs AOSP panel dimensions at runtime.

**These three belong together.** Do not mix them with images from another kernel. Back up `boot`, `vendor_boot`, and `dtbo` before flashing.

## Requirements

- `clang` and `lld` (CI builds use Clang 23)
- `git`, `make`, `python3`, `bc`, `flex`, `bison`, `pahole` v1.30, and OpenSSL / libelf headers
- About 10 GB of free disk space

## Settings

| Variable | Meaning |
|---|---|
| `CC="ccache clang"` | build with ccache |
| `JOBS=8` | number of parallel jobs |
| `AK3=DIR` | local AnyKernel3 clone containing the commit named in `build.sh` |
| `KBUILD_BUILD_USER` / `HOST` | override compile identity (default: `Orion` / `OrionKernel`) |
| `KBUILD_BUILD_TIMESTAMP` | override build date string (default: current UTC time) |
| `KBUILD_BUILD_VERSION` | override build number (default: `1`) |
| `KPTOOLS=FILE KPIMG=FILE` | optional KernelPatch (`kptools` + `kpimg`) patching |

The first argument is the output directory, `out` by default.

## Building by hand

The configuration is `gki_defconfig` + `munch-camera.fragment` + `munch.fragment`, merged by `scripts/kconfig/merge_config.sh`. A build with `gki_defconfig` alone will not boot on this phone.

| File in the zip | Source |
|---|---|
| `Image` | `arch/arm64/boot/Image` |
| `dtb` | `sm8250-xiaomi-munch-base.dtb` |
| `dtbo.img` | `sm8250-xiaomi-munch-overlay.dtbo`, packed by `munch/mkdtboimg.py` |

`sm8250-xiaomi-munch.dtb` is both parts merged. Do not flash it.

Based on the build system originally written by **[olzhas0986](https://github.com/olzhas0986/kernel_munch-6.18)**. Licensed under GPL-2.0.
