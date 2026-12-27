#!/usr/bin/env bash
set -euo pipefail
# Run from the upstream build directory.
required_packages=(
  luci-app-openclash luci-theme-carbon
  luci-app-diskman luci-i18n-diskman-zh-cn
  kmod-mt_wifi kmod-mediatek_hnat mtwifi-cfg-ucode
  luci-app-mtwifi-cfg luci-app-turboacc-mtk luci-app-eqos-mtk
  luci-app-upnp miniupnpd-nftables apk-openssl dnsmasq-full firewall4
  kmod-usb-storage kmod-fs-ext4 kmod-fs-btrfs kmod-fs-exfat kmod-fs-ntfs3
  default-settings-chn
)
case "${1:-}" in
  config)
    if grep -Eq '^CONFIG_PACKAGE_luci-(app|theme|i18n)-vantage[^=]*=[ym]$' .config; then
      echo "::error::Unexpected Vantage package selected"
      exit 1
    fi
    for option in CONFIG_TARGET_mediatek_filogic_DEVICE_cmcc_rax3000m CONFIG_CCACHE CONFIG_USE_APK CONFIG_SIGNATURE_CHECK; do
      grep -Fxq "$option=y" .config || { echo "::error::Missing $option=y"; exit 1; }
    done
    for pkg in "${required_packages[@]}"; do
      grep -Fxq "CONFIG_PACKAGE_$pkg=y" .config || { echo "::error::Required package not selected: $pkg"; exit 1; }
    done
    if grep -Eq '^CONFIG_PACKAGE_swconfig=[ym]$|^CONFIG_FEED_openclash=[ym]$|^CONFIG_FEED_video=[ym]$' .config; then
      echo "::error::Unexpected legacy switch or unhosted runtime feed enabled"
      exit 1
    fi
    ;;
  firmware)
    out=bin/targets/mediatek/filogic
    prefix=immortalwrt-mediatek-filogic-cmcc_rax3000m
    manifest="$out/$prefix.manifest"
    for name in "$prefix-squashfs-sysupgrade.itb" "$prefix-initramfs-recovery.itb" "$prefix.manifest" config.buildinfo feeds.buildinfo version.buildinfo profiles.json sha256sums; do
      test -s "$out/$name" || { echo "::error::Missing firmware artifact: $name"; exit 1; }
    done
    for pkg in "${required_packages[@]}"; do
      awk -v p="$pkg" '$1 == p {found=1} END {exit !found}' "$manifest" ||
        { echo "::error::Required package missing from manifest: $pkg"; exit 1; }
    done
    if grep -Eq '^luci-(app|theme|i18n)-vantage' "$manifest"; then
      echo "::error::Unexpected Vantage package in firmware"
      exit 1
    fi
    if awk '$1 == "swconfig" {found=1} END {exit !found}' "$manifest"; then
      echo "::error::Legacy swconfig was included"
      exit 1
    fi
    jq -e '.profiles | keys == ["cmcc_rax3000m"]' "$out/profiles.json" >/dev/null
    (cd "$out" && sha256sum -c sha256sums)
    echo "RAX3000M firmware and manifest validated"
    ;;
  *) echo "usage: validate.sh config|firmware" >&2; exit 2 ;;
esac
