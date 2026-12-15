#!/usr/bin/env bash
set -euo pipefail

KERNEL_DIR="${1:?Usage: $0 <kernel_dir> <out_dir> <conf_file>}"
OUT_DIR="${2:?Missing out_dir}"
CONF_FILE="${3:?Missing conf_file}"

HZ_RATE="${HZ_RATE:-300}"
LTO_MODE="${LTO_MODE:-thin}"
KERNEL_NAME="${KERNEL_NAME:--ChopinGaming}"

CFG="$OUT_DIR/.config"
SC="$KERNEL_DIR/scripts/config"

if [ ! -f "$CFG" ]; then
  echo "ERROR: $CFG not found. Run defconfig first." >&2
  exit 1
fi

# shellcheck disable=SC1090
source "$CONF_FILE"

kconfig_exists() {
  local sym="${1#CONFIG_}"
  grep -rqE "^(menu)?config ${sym}([[:space:]]|$)" "$KERNEL_DIR" --include="Kconfig*" 2>/dev/null
}

echo "=== [1/5] Set Localversion: $KERNEL_NAME ==="
"$SC" --file "$CFG" --set-str LOCALVERSION "$KERNEL_NAME"
"$SC" --file "$CFG" --disable LOCALVERSION_AUTO

echo "=== [2/5] Enable Required & Performance Symbols ==="
for sym in $ENABLE_REQUIRED $ENABLE_PERF; do
  if kconfig_exists "$sym"; then
    "$SC" --file "$CFG" --enable "$sym"
    echo "  [ON ] $sym"
  else
    echo "  [SKIP - tidak ada di Kconfig source] $sym"
  fi
done

echo "=== [3/5] Disable Debug & Tracer Overhead ==="
for sym in $DISABLE_OVERHEAD; do
  if kconfig_exists "$sym"; then
    "$SC" --file "$CFG" --disable "$sym"
    echo "  [OFF] $sym"
  fi
done

echo "=== [4/5] Configure Timer HZ=$HZ_RATE & LTO=$LTO_MODE ==="
"$SC" --file "$CFG" --disable HZ_100 --disable HZ_250 --disable HZ_300 --disable HZ_1000
case "$HZ_RATE" in
  250)  "$SC" --file "$CFG" --enable HZ_250 ;;
  300)  "$SC" --file "$CFG" --enable HZ_300 ;;
  1000) "$SC" --file "$CFG" --enable HZ_1000 ;;
  *)    "$SC" --file "$CFG" --enable HZ_300 ;;
esac

case "$LTO_MODE" in
  thin)
    if kconfig_exists CONFIG_LTO_CLANG; then
      "$SC" --file "$CFG" --enable LTO --enable LTO_CLANG
      kconfig_exists CONFIG_THINLTO && "$SC" --file "$CFG" --enable THINLTO
      kconfig_exists CONFIG_LTO_CLANG_THIN && "$SC" --file "$CFG" --enable LTO_CLANG_THIN
    fi
    ;;
  full)
    if kconfig_exists CONFIG_LTO_CLANG; then
      "$SC" --file "$CFG" --enable LTO --enable LTO_CLANG
      kconfig_exists CONFIG_THINLTO && "$SC" --file "$CFG" --disable THINLTO
      kconfig_exists CONFIG_LTO_CLANG_FULL && "$SC" --file "$CFG" --enable LTO_CLANG_FULL
    fi
    ;;
  none)
    "$SC" --file "$CFG" --disable LTO --disable LTO_CLANG --disable THINLTO
    kconfig_exists CONFIG_LTO_NONE && "$SC" --file "$CFG" --enable LTO_NONE
    ;;
esac

echo "=== [5/5] Pick Best Available Default TCP Congestion ==="
if kconfig_exists CONFIG_TCP_CONG_BBR3; then
  "$SC" --file "$CFG" --enable DEFAULT_BBR3 --set-str DEFAULT_TCP_CONG "bbr3"
  echo "  [TCP] default = bbr3"
elif kconfig_exists CONFIG_TCP_CONG_BBR2; then
  "$SC" --file "$CFG" --enable DEFAULT_BBR2 --set-str DEFAULT_TCP_CONG "bbr2"
  echo "  [TCP] default = bbr2"
elif kconfig_exists CONFIG_TCP_CONG_BBR; then
  "$SC" --file "$CFG" --enable DEFAULT_BBR --set-str DEFAULT_TCP_CONG "bbr"
  echo "  [TCP] default = bbr"
elif kconfig_exists CONFIG_TCP_CONG_WESTWOOD; then
  "$SC" --file "$CFG" --enable DEFAULT_WESTWOOD --set-str DEFAULT_TCP_CONG "westwood"
  echo "  [TCP] default = westwood"
fi

echo "Gaming config overrides applied cleanly."
