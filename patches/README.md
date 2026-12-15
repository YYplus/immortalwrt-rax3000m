# Upstream workarounds

No active local workarounds.

## Resolved: Rust LLVM CI artifact downloads

ImmortalWrt fixed the HTTP 404 failure in [packages#2022](https://github.com/immortalwrt/packages/issues/2022) on 2026-12-15. The official `openwrt-25.12` branch now disables CI LLVM downloads in [a04f631](https://github.com/immortalwrt/packages/commit/a04f6318f301dbab75eecb840ffa39086278a448). The temporary local Makefile replacement has been removed; builds use the upstream Rust configuration unchanged.

Historical evidence:
- [Rust 1.96.1 build failure](https://github.com/YYplus/immortalwrt-mt798x-25.12/actions/runs/49216727420)
- [Successful build with the former workaround](https://github.com/YYplus/immortalwrt-mt798x-25.12/actions/runs/49227799087)
