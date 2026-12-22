#!/usr/bin/env bash
set -euo pipefail

LOS_ROOT="${1:-los20}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ ! -d "$LOS_ROOT/.repo" ]]; then
  echo "HATA: '$LOS_ROOT' geçerli bir LineageOS repo kökü değil (.repo bulunamadı)." >&2
  echo "Kullanım: $0 [los20_yolu] [--reverse]" >&2
  exit 1
fi

REVERSE=""
if [[ "${2:-}" == "--reverse" ]]; then
  REVERSE="--reverse"
fi

# Sıralı depo -> yama dosyası listesi
declare -a PATCHES=(
  "bionic:bionic.patch"
  "build/make:build_make.patch"
  "build/soong:build_soong.patch"
  "external/wpa_supplicant_8:external_wpa_supplicant_8.patch"
  "frameworks/av:frameworks_av.patch"
  "frameworks/base:frameworks_base.patch"
  "frameworks/libs/net:frameworks_libs_net.patch"
  "frameworks/native:frameworks_native.patch"
  "frameworks/opt/telephony:frameworks_opt_telephony.patch"
  "hardware/interfaces:hardware_interfaces.patch"
  "hardware/libhardware:hardware_libhardware.patch"
  "packages/apps/Camera2:packages_apps_Camera2.patch"
  "packages/apps/FMRadio:packages_apps_FMRadio.patch"
  "packages/apps/Settings:packages_apps_Settings.patch"
  "packages/modules/Bluetooth:packages_modules_Bluetooth.patch"
  "packages/modules/Connectivity:packages_modules_Connectivity.patch"
  "packages/modules/NetworkStack:packages_modules_NetworkStack.patch"
  "packages/modules/adb:packages_modules_adb.patch"
  "platform_testing:platform_testing.patch"
  "system/bpf:system_bpf.patch"
  "system/core:system_core.patch"
  "system/libhidl:system_libhidl.patch"
  "system/logging:system_logging.patch"
  "system/media:system_media.patch"
  "system/netd:system_netd.patch"
  "system/security:system_security.patch"
  "vendor/lineage:vendor_lineage.patch"
)

for entry in "${PATCHES[@]}"; do
  repo_rel="${entry%%:*}"
  patch_file="$SCRIPT_DIR/${entry##*:}"
  target_dir="$LOS_ROOT/$repo_rel"

  if [[ ! -d "$target_dir" ]]; then
    echo "ATLANDI: $repo_rel dizini bulunamadı." >&2
    continue
  fi
  if [[ ! -s "$patch_file" ]]; then
    echo "ATLANDI: $patch_file boş veya yok." >&2
    continue
  fi

  echo "==> $repo_rel ($patch_file)"
  if git -C "$target_dir" apply --check $REVERSE "$patch_file" 2>/dev/null; then
    git -C "$target_dir" apply $REVERSE "$patch_file"
    echo "    OK (${REVERSE:-uygulandı})"
  else
    if [[ -z "$REVERSE" ]] && git -C "$target_dir" apply --check --reverse "$patch_file" 2>/dev/null; then
      echo "    ZATEN UYGULANMIŞ (atlandı)"
    else
      echo "    UYARI: $repo_rel için yama çakışması!" >&2
      exit 1
    fi
  fi
done

# Çekirdek (kernel) yaması opsiyonel
KERNEL_DIR="$LOS_ROOT/kernel/lenovo/p70"
if [[ ! -d "$KERNEL_DIR/.git" && -d "$(dirname "$LOS_ROOT")/kernel/.git" ]]; then
  KERNEL_DIR="$(dirname "$LOS_ROOT")/kernel"
fi
if [[ -d "$KERNEL_DIR/.git" && -s "$SCRIPT_DIR/kernel.patch" ]]; then
  echo "==> kernel ($SCRIPT_DIR/kernel.patch)"
  if git -C "$KERNEL_DIR" apply --check $REVERSE "$SCRIPT_DIR/kernel.patch" 2>/dev/null; then
    git -C "$KERNEL_DIR" apply $REVERSE "$SCRIPT_DIR/kernel.patch"
    echo "    OK (${REVERSE:-uygulandı})"
  elif [[ -z "$REVERSE" ]] && git -C "$KERNEL_DIR" apply --check --reverse "$SCRIPT_DIR/kernel.patch" 2>/dev/null; then
    echo "    ZATEN UYGULANMIŞ (atlandı)"
  else
    echo "    UYARI: kernel için yama çakışması!" >&2
  fi
fi

echo "Tamamlandı."
