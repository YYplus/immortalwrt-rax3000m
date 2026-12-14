# Temporary upstream workaround

Rust LLVM CI downloads fail with HTTP 404 (immortalwrt/packages#2022), including Rust 1.96.1. The narrowly scoped replacement in scripts/prepare.sh disables download-ci-llvm when upstream still enables it. Keep it until a verified upstream fix. Do not remove it merely because the Rust version changes.

Evidence: https://github.com/YYplus/immortalwrt-mt798x-25.12/actions/runs/49216727420
Successful build with workaround: https://github.com/YYplus/immortalwrt-mt798x-25.12/actions/runs/49227799087
