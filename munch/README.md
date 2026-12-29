# Building Orion Kernel for POCO F4 (`munch`)

Build the kernel, both device trees, and the flashable AnyKernel3 zip:

```bash
git clone --depth 1 -b main https://github.com/Cypher-Emm/orion-kernel-munch.git
cd orion-kernel-munch

# HyperOS / MIUI zip (0.1 mm panel dimension scaling enabled)
VARIANT=hyperos munch/build.sh

# AOSP zip (standard mm panel dimensions)
VARIANT=aosp munch/build.sh
```

Output zips:
- `out/OrionKernel-<version>-munch-HyperOS.zip`
- `out/OrionKernel-<version>-munch-AOSP.zip`

Each zip contains `Image`, `dtb`, and `dtbo.img`. **These three belong together.** Do not mix them with images from another kernel. Back up `boot`, `vendor_boot`, and `dtbo` before flashing.

## Requirements

- `clang` and `lld` (CI builds use Clang 23)
- `git`, `make`, `python3`, `bc`, `flex`, `bison`, `pahole` v1.30, and OpenSSL / libelf headers
- About 10 GB of free disk space

## Environment Variables

| Variable | Meaning |
|---|---|
| `VARIANT=hyperos\|aosp` | Target ROM variant (`hyperos` default) |
| `CC="ccache clang"` | Build with ccache |
| `JOBS=8` | Parallel make jobs |
| `AK3=DIR` | Local AnyKernel3 clone containing the commit in `munch/build.sh` |
| `KPTOOLS=FILE KPIMG=FILE` | Optional KernelPatch (`kptools` + `kpimg`) patching |

First positional argument is the output directory (`out` by default).

Based on the build system originally written by **[olzhas0986](https://github.com/olzhas0986/kernel_munch-6.18)**. Licensed under GPL-2.0.
