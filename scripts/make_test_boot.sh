#!/usr/bin/env bash
# Helper Lokal (Mac) — Bungkus Image.gz hasil GitHub Actions ke boot.img Infinity-X 4.3 asli
# Tujuan: Agar kernel bisa dites AMAN di RAM dulu pakai `fastboot boot test_boot_gaming.img`
# (Tanpa menyentuh partisi permanen — sangat penting untuk HP tanpa tombol volume!)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
ROOT_DIR="$(cd "$PROJECT_DIR/.." && pwd)"

STOCK_BOOT="$ROOT_DIR/08_Boot_Recovery_Images/boot-infinity-4.3-stock-4.19.img"
IMAGE_GZ="${1:?Usage: $0 <path-ke-Image.gz-hasil-github> [path-ke-dtb-opsional]}"
CUSTOM_DTB="${2:-$PROJECT_DIR/reference/dtb_evergarden_4.19.dtb}"
OUT_BOOT="$PROJECT_DIR/out_local/test_boot_gaming.img"

if ! command -v magiskboot >/dev/null 2>&1; then
  echo "ERROR: 'magiskboot' tidak ditemukan di PATH macOS."
  echo "Alternatif cepat: langsung flash AnyKernel3.zip di Recovery setelah backup, atau install magiskboot macOS dulu."
  exit 1
fi

[ -f "$STOCK_BOOT" ] || { echo "ERROR: Stock boot tidak ditemukan: $STOCK_BOOT" >&2; exit 1; }
[ -f "$IMAGE_GZ" ] || { echo "ERROR: Image.gz tidak ditemukan: $IMAGE_GZ" >&2; exit 1; }

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$(dirname "$OUT_BOOT")"
cd "$WORK"
cp "$STOCK_BOOT" boot.img
magiskboot unpack boot.img
cp "$IMAGE_GZ" kernel
if [ -f "$CUSTOM_DTB" ]; then
  cp "$CUSTOM_DTB" kernel_dtb
fi
magiskboot repack boot.img "$OUT_BOOT"

echo ""
echo "SUKSES! File uji aman dibuat di:"
echo "  $OUT_BOOT"
echo ""
echo "Cara uji AMAN (sementara di RAM, TIDAK flash permanen):"
echo "  adb reboot bootloader"
echo "  fastboot boot \"$OUT_BOOT\""
echo "Jika gagal boot -> tahan tombol Power paksa restart, HP otomatis kembali ke kernel asli."
