#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root/openwrt"
mkdir -p dl .ccache

# Use one SSID when MTK creates the default 2.4 GHz and 5 GHz interfaces.
wifi_defaults=package/mtk/applications/mtwifi-cfg-ucode/files/lib/wifi/mtwifi.uc
sed -Ei 's/ssid: "ImmortalWrt-(2\.4G|5G)"/ssid: "G-DOCK_20E0"/g' "$wifi_defaults"
[[ $(grep -Fc 'ssid: "G-DOCK_20E0"' "$wifi_defaults") == 2 ]] || {
  echo "::error::Check upstream MTK SSID defaults"
  exit 1
}

# Official OpenClash takes precedence over the duplicate in LuCI.
# All other feeds follow the exact upstream checkout.
{
  printf '%s\n' 'src-git openclash https://github.com/vernesong/OpenClash.git'
  awk '$2 != "openclash"' feeds.conf.default
} > feeds.conf
./scripts/feeds update -a

./scripts/feeds install -a
test -f package/feeds/openclash/luci-app-openclash/Makefile
test "$(realpath package/feeds/openclash/luci-app-openclash)" = "$(realpath feeds/openclash/luci-app-openclash)"
test ! -e package/feeds/luci/luci-app-openclash

CARBON_TAG=$(curl -fsSL --retry 3 https://api.github.com/repos/mrjoechen/luci-theme-carbon/releases/latest \
  | jq -er 'select(.draft == false and .prerelease == false) | .tag_name | strings | select(length > 0)')
test -n "$CARBON_TAG"
git clone --depth 1 --branch "$CARBON_TAG" https://github.com/mrjoechen/luci-theme-carbon.git package/luci-theme-carbon

python3 "$root/scripts/merge-config.py" defconfig/mt7981-ax3000.config "$root/config/custom.config" .config
mkdir -p files/etc/uci-defaults
for name in 94-g-dock-lan 95-g-dock-hostname; do
  install -m 0755 "$root/files/etc/uci-defaults/$name" "files/etc/uci-defaults/$name"
done
make defconfig
bash "$root/scripts/validate.sh" config

# Record actual inputs before compilation.
{
  printf 'Build repository: %s\n' "$(git -C "$root" rev-parse HEAD)"
  printf 'Upstream source: %s\n' "$(git rev-parse HEAD)"
  for feed in feeds/*; do
    if [[ -d "$feed/.git" ]]; then
      printf 'Feed %s: %s\n' "${feed##*/}" "$(git -C "$feed" rev-parse HEAD)"
    fi
  done
  printf 'Carbon release: %s\n' "$CARBON_TAG"
  printf 'Carbon commit: %s\n' "$(git -C package/luci-theme-carbon rev-parse HEAD)"
  printf 'OpenClash source: vernesong/OpenClash\n'
  grep -E '^PKG_VERSION[:?]?=' feeds/openclash/luci-app-openclash/Makefile || true
  grep -E '^CONFIG_MTK_MT_WIFI_(DRIVER_VERSION_.*=y|FIRMWARE_PATH_MT7981=)' .config || true
} | tee "$root/build-metadata.txt"
make download -j"$(nproc)"
df -h .
