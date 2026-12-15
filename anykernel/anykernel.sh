### AnyKernel3 Ramdisk Mod Script — Poco X3 GT (chopin) Linux 4.19
## osm0sis @ xda-developers

properties() { '
kernel.string=Rossa Gaming Kernel 4.19 (chopin / Infinity-X 4.3)
do.devicecheck=1
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=0
device.name1=chopin
device.name2=chopin_global
device.name3=chopin_in
supported.versions=16 - 17
supported.patchlevels=
supported.vendorpatchlevels=
'; }

# Shell variables (chopin A/B dynamic partitions)
BLOCK=boot;
IS_SLOT_DEVICE=1;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

# Import functions/variables and setup patching environment
. tools/ak3-core.sh;

# Repack kernel + dtb while keeping Infinity-X 4.3 Android 17 ramdisk/recovery untouched
split_boot;
flash_boot;
