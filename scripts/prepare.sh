#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root/openwrt"
mkdir -p dl .ccache

# Official OpenClash takes precedence over the duplicate in LuCI.
# All other feeds follow the exact upstream checkout.
{
  printf '%s\n' 'src-git openclash https://github.com/vernesong/OpenClash.git'
  awk '$2 != "openclash"' feeds.conf.default
} > feeds.conf
./scripts/feeds update -a

# Temporary workaround for immortalwrt/packages#2022.
rust_makefile=feeds/packages/lang/rust/Makefile
if grep -Fq 'llvm.download-ci-llvm=true' "$rust_makefile"; then
  sed -i 's/llvm\.download-ci-llvm=true/llvm.download-ci-llvm=false/g' "$rust_makefile"
  grep -Fq 'llvm.download-ci-llvm=false' "$rust_makefile"
  echo "Rust: building LLVM locally"
elif grep -Fq 'llvm.download-ci-llvm=false' "$rust_makefile"; then
  echo "Rust: upstream already disables CI LLVM downloads"
else
  echo "::warning::Rust LLVM setting changed upstream; review issue #2022"
fi

./scripts/feeds install -a
test -f package/feeds/openclash/luci-app-openclash/Makefile
test "$(realpath package/feeds/openclash/luci-app-openclash)" = "$(realpath feeds/openclash/luci-app-openclash)"
test ! -e package/feeds/luci/luci-app-openclash

VANTAGE_TAG=$(curl -fsSL --retry 3 https://api.github.com/repos/anothaDev/luci-theme-vantage/releases/latest \
  | jq -er 'select(.draft == false and .prerelease == false) | .tag_name | strings | select(length > 0)')
test -n "$VANTAGE_TAG"
git clone --depth 1 --branch "$VANTAGE_TAG" https://github.com/anothaDev/luci-theme-vantage.git package/vantage

python3 "$root/scripts/merge-config.py" defconfig/mt7981-ax3000.config "$root/config/custom.config" .config
mkdir -p files/etc/uci-defaults
for name in 94-g-dock-lan 95-g-dock-hostname zzzz-vantage-theme; do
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
  printf 'Vantage release: %s\n' "$VANTAGE_TAG"
  printf 'Vantage commit: %s\n' "$(git -C package/vantage rev-parse HEAD)"
  printf 'OpenClash source: vernesong/OpenClash\n'
  grep -E '^PKG_VERSION[:?]?=' feeds/openclash/luci-app-openclash/Makefile || true
  grep -E '^CONFIG_MTK_MT_WIFI_(DRIVER_VERSION_.*=y|FIRMWARE_PATH_MT7981=)' .config || true
  grep -F 'llvm.download-ci-llvm=' "$rust_makefile" || true
} | tee "$root/build-metadata.txt"
make download -j"$(nproc)"
df -h .
