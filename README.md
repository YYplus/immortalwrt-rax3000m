# G-DOCK / RAX3000M firmware

Independent build configuration for CMCC RAX3000M (eMMC/NAND), based on [chasey-dev/immortalwrt-mt798x-rebase](https://github.com/chasey-dev/immortalwrt-mt798x-rebase), branch `25.12`.

## Build policy

- Scheduled daily at 00:00 UTC. Scheduled builds run only when the upstream **main source revision** differs from the last successfully published revision. Manual builds always run.
- Fetch and check out the exact detected revision. Inherit its MT7981 AX3000 template and select only CMCC RAX3000M. Apply only `config/custom.config`, not a frozen full config.
- Inherit upstream feed definitions; update feeds during each build. Prefer the official OpenClash source over the duplicate LuCI package; exclude the unhosted OpenClash APK feed at runtime.
- Vantage: latest stable GitHub Release at build time; theme, dashboard and Chinese translations. Wi-Fi driver, firmware, kernel and toolchain follow the upstream template.
- Use upstream Rust configuration, native ccache and source download cache.
- Verify required configuration and manifest entries, device profile, sysupgrade/recovery images and checksums before upload. Publish the Release before updating `.last_sync_commit`.
- Record actual source, feed and Vantage revisions in `build-metadata.txt` and Release notes.

## Defaults and features

G-DOCK hostname; 192.168.15.1/24 LAN on default installations; Vantage default theme; Simplified Chinese; OpenClash, disk management, USB storage, HNAT, MTK EQoS and UPnP. Preserve current user-specific network settings when possible.

## Build and test

Use [Actions](https://github.com/YYplus/immortalwrt-rax3000m/actions/workflows/build.yml) to run manually. Cache storage is repository-local; the first build starts cold. The initial builds and firmware validation have passed. The maintainer has tested the firmware on a physical G-DOCK RAX3000M and reports stable operation. This repository is now the active firmware build project.

APK package repositories are upstream binary repositories, not an exact match for every custom build. Do not blindly upgrade kernel or kmods, and avoid bulk package upgrades. For routine firmware upgrades use the matching RAX3000M sysupgrade image, not bootloader files. Back up settings first.

The previous repository (`YYplus/immortalwrt-mt798x-25.12`) has been deleted and superseded by this repository.
