#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-only
# Build the kernel for the POCO F4 (munch) and pack the zip for the recovery.
# usage: munch/build.sh [OUTPUT DIRECTORY]      see munch/README.md
set -euo pipefail

cd "$(dirname "$0")/.."
OUT=$(realpath -m "${1:-out}")
CC=${CC:-clang}
JOBS=${JOBS:-$(nproc)}
AK3_URL=https://github.com/osm0sis/AnyKernel3.git
AK3_COMMIT=41f04bdb4ee30a44e429c2c1131d5e8bb32b15f1
DTS=$OUT/arch/arm64/boot/dts/qcom/sm8250-xiaomi-munch
CONFIGS=arch/arm64/configs

for tool in ${CC##* } ld.lld llvm-objcopy python3 git patch bc flex bison; do
	command -v "$tool" > /dev/null || { echo "missing tool: $tool" >&2; exit 1; }
done

export KBUILD_BUILD_USER="${KBUILD_BUILD_USER:-Orion}"
export KBUILD_BUILD_HOST="${KBUILD_BUILD_HOST:-OrionKernel}"
export KBUILD_BUILD_TIMESTAMP="${KBUILD_BUILD_TIMESTAMP:-$(LC_ALL=C date -u)}"
export KBUILD_BUILD_VERSION="${KBUILD_BUILD_VERSION:-1}"

mk() { make O="$OUT" ARCH=arm64 LLVM=1 LOCALVERSION= CC="$CC" -j"$JOBS" "$@"; }

mkdir -p "$OUT"
./scripts/kconfig/merge_config.sh -m -O "$OUT" $CONFIGS/gki_defconfig \
	$CONFIGS/munch.fragment > "$OUT/merge_config.log"
mk olddefconfig
mk Image qcom/sm8250-xiaomi-munch.dtb

ZIP=$OUT/zip
rm -rf "$ZIP"
mkdir -p "$ZIP/tools"

# KernelPatch for KPM modules, optional
if [ -n "${KPTOOLS:-}" ] && [ -n "${KPIMG:-}" ]; then
	"$KPTOOLS" -p -i "$OUT/arch/arm64/boot/Image" -k "$KPIMG" -o "$ZIP/Image"
else
	cp "$OUT/arch/arm64/boot/Image" "$ZIP/Image"
fi
cp "$DTS-base.dtb" "$ZIP/dtb"
python3 munch/mkdtboimg.py "$DTS-overlay.dtbo" "$ZIP/dtbo.img"

AK3=${AK3:-$OUT/AnyKernel3}
[ -d "$AK3" ] || git clone -q "$AK3_URL" "$AK3"
git -C "$AK3" archive "$AK3_COMMIT" META-INF LICENSE tools/ak3-core.sh tools/busybox tools/magiskboot | tar -x -C "$ZIP"

# some recoveries and ROMs leave the device props empty or change them, the zip then stops
# with "Unsupported device": look at more props and at the name in the device tree too
patch -s -p1 -d "$ZIP" <<'PATCH'
--- a/META-INF/com/google/android/update-binary
+++ b/META-INF/com/google/android/update-binary
@@ -291,12 +291,20 @@ abort() {
 }
 do_devicecheck() {
   [ "$(file_getprop anykernel.sh do.devicecheck)" == 1 ] || return 1;
-  local device devicename match product testname vendordevice vendorproduct;
+  local device devicename match product prop testname vendordevice vendorproduct;
   ui_print "Checking device...";
   device=$(getprop ro.product.device 2>/dev/null);
   product=$(getprop ro.build.product 2>/dev/null);
   vendordevice=$(getprop ro.product.vendor.device 2>/dev/null);
   vendorproduct=$(getprop ro.vendor.product.device 2>/dev/null);
+  # munch: some recoveries and ROMs leave these props empty or change them.
+  # The name in the device tree is that of the hardware.
+  for prop in ro.product.odm.device ro.product.system.device ro.product.product.device ro.product.bootimage.device; do
+    device="$device $(getprop $prop 2>/dev/null)";
+  done;
+  for prop in model compatible; do
+    device="$device $(cat /proc/device-tree/$prop 2>/dev/null | tr '\000,' '  ')";
+  done;
   for testname in $(grep '^device.name.*=' anykernel.sh | cut -d= -f2-); do
     for devicename in $device $product $vendordevice $vendorproduct; do
       if [ "$devicename" == "$testname" ]; then
@@ -307,6 +315,7 @@ do_devicecheck() {
     done;
   done;
   if [ ! "$match" ]; then
+    ui_print " " "Found:" $(echo $device $product $vendordevice $vendorproduct | tr ' ' '\n' | sort -u);
     abort " " "Unsupported device. Aborting...";
   fi;
 }
PATCH

# some kernels have data after their gzip stream, magiskboot fails to unpack them:
# try again without decompression instead of stopping with "Splitting image failed"
patch -s -p1 -d "$ZIP" <<'PATCH'
--- a/tools/ak3-core.sh
+++ b/tools/ak3-core.sh
@@ -67,6 +67,7 @@
 # split_boot (dump and split image only)
 split_boot() {
   local splitfail;
+  unset SPLITRAW;
 
   if [ ! -e "$(echo "$BLOCK" | cut -d\  -f1)" ]; then
     abort "Invalid partition. Aborting...";
@@ -131,7 +132,16 @@
   else
     (set -o pipefail; magiskboot unpack -h $BOOTIMG 2>&1 | tee infotmp >&2);
     case $? in
-      1) splitfail=1;;
+      1)
+        # the old kernel may have data after its gzip stream; keep all parts as they are
+        echo "Retrying without decompression..." >&2;
+        rm -rf $SPLITIMG/*;
+        (set -o pipefail; magiskboot unpack -n -h $BOOTIMG 2>&1 | tee infotmp >&2);
+        case $? in
+          1) splitfail=1;;
+        esac;
+        SPLITRAW=1;
+      ;;
     esac;
   fi;
 
@@ -465,6 +475,7 @@
     case $RAMDISK_COMPRESSION in
       none|cpio) nocompflag="-n";;
     esac;
+    [ "$SPLITRAW" ] && nocompflag="-n";
     case $PATCH_VBMETA_FLAG in
       auto|"") [ "$PATCHVBMETAFLAG" ] || export PATCHVBMETAFLAG=false;;
       1) export PATCHVBMETAFLAG=true;;
PATCH

VERSION=$(cat "$OUT/include/config/kernel.release")
sed "s/@VERSION@/$VERSION/" munch/anykernel.sh > "$ZIP/anykernel.sh"

NAME=$OUT/OrionKernel-$VERSION-munch.zip
python3 - "$ZIP" "$NAME" <<'PY'
import os, sys, zipfile
src, name = sys.argv[1:]
with zipfile.ZipFile(name, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for d, dirs, files in os.walk(src):
        dirs.sort()
        for f in sorted(files):
            p = os.path.join(d, f)
            z.write(p, os.path.relpath(p, src))
PY
echo "done: $NAME"
