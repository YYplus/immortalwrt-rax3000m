#!/usr/bin/env python3
"""Generate a single-device config from the live upstream template and overlay."""
import re
import sys
from pathlib import Path

DEVICE = "cmcc_rax3000m"
MULTI = f"CONFIG_TARGET_DEVICE_mediatek_filogic_DEVICE_{DEVICE}"
SINGLE = f"CONFIG_TARGET_mediatek_filogic_DEVICE_{DEVICE}"
ASSIGNMENT = re.compile(r"^(CONFIG_[^=\s]+)=.*$")
DISABLED = re.compile(r"^# (CONFIG_\S+) is not set$")

def key(line):
    m = ASSIGNMENT.fullmatch(line) or DISABLED.fullmatch(line)
    return m.group(1) if m else None

def merge(template, overlay):
    lines = template.splitlines()
    if f"{MULTI}=y" not in lines and f"{SINGLE}=y" not in lines:
        raise SystemExit("RAX3000M missing from upstream template; review upstream changes")
    config = {}
    for line in lines:
        k = key(line)
        if not k:
            continue
        if k.startswith(("CONFIG_TARGET_DEVICE_", "CONFIG_TARGET_mediatek_filogic_DEVICE_")) or k in (
            "CONFIG_TARGET_MULTI_PROFILE", "CONFIG_TARGET_PER_DEVICE_ROOTFS",
            "CONFIG_TARGET_ALL_PROFILES", "CONFIG_TARGET_PROFILE", "CONFIG_TARGET_DEFAULT_PROFILE",
        ):
            continue
        config[k] = line
    config[SINGLE] = f"{SINGLE}=y"
    for line in overlay.splitlines():
        k = key(line)
        if not k:
            continue
        if k.startswith(("CONFIG_MTK_MT_WIFI_", "CONFIG_TARGET_DEVICE_", "CONFIG_TARGET_mediatek_filogic_DEVICE_")):
            raise SystemExit(f"Local overlay must not pin upstream wireless or device selection: {k}")
        config[k] = line
    return "\n".join(config.values()) + "\n"

if __name__ == "__main__":
    if len(sys.argv) != 4:
        raise SystemExit("usage: merge-config.py UPSTREAM_TEMPLATE LOCAL_OVERLAY OUTPUT")
    template, overlay, output = map(Path, sys.argv[1:])
    output.write_text(merge(template.read_text(), overlay.read_text()))
