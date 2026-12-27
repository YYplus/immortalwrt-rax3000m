# G-DOCK / RAX3000M firmware

ImmortalWrt 25.12 for CMCC RAX3000M (eMMC/NAND), based on [chasey-dev's MT7981 AX3000 template](https://github.com/chasey-dev/immortalwrt-mt798x-rebase/blob/25.12/defconfig/mt7981-ax3000.config).

Clean installs use the hostname `G-DOCK`, LAN address `192.168.15.1/24`, Wi-Fi SSID `G-DOCK_20E0` on both 2.4 GHz and 5 GHz, Simplified Chinese and the Carbon theme. The firmware includes OpenClash, USB storage, disk management, HNAT, MTK EQoS and UPnP.

## Upgrades

Back up your settings and use the matching RAX3000M sysupgrade image from [Releases](https://github.com/YYplus/immortalwrt-rax3000m/releases). Avoid bulk APK upgrades, especially for the kernel and kernel modules. Binary feeds can differ from this build.

## Builds

- [Actions](https://github.com/YYplus/immortalwrt-rax3000m/actions/workflows/build.yml) checks the upstream revision daily at 00:00 UTC. Scheduled builds skip unchanged revisions. Manual runs always build.
- Each build selects only RAX3000M and applies [local settings](config/custom.config) to the upstream template. Wireless drivers, firmware, kernel and toolchain follow upstream.
- Builds refresh upstream feeds, use the official OpenClash source and pull the latest stable [Carbon release](https://github.com/mrjoechen/luci-theme-carbon/releases/latest). Carbon handles theme registration and selection.
- The workflow verifies the device profile, package manifest, images and checksums before publishing. Release notes and `build-metadata.txt` record the source revisions.

The maintainer reports stable operation on a physical G-DOCK RAX3000M.
