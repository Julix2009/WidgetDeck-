#!/usr/bin/env bash
# One-shot JSON for the drives widget: [{dev, fs, size, used, avail, mount}] in bytes. One entry per device (bind mounts and btrfs
# subvolumes of the same device appear once, with the shortest mount point). Pseudo file systems are left out; the widget filters the rest.
export LC_ALL=C
timeout 10 df -B1 --output=source,fstype,size,used,avail,target 2>/dev/null | tail -n +2 | jq -Rsc '
    split("\n") | map(select(length > 0) | capture("^(?<dev>\\S+)\\s+(?<fs>\\S+)\\s+(?<size>\\d+)\\s+(?<used>\\d+)\\s+(?<avail>\\d+)\\s+(?<mount>.+)$"))
    | map(select(.fs | IN("tmpfs", "devtmpfs", "squashfs", "overlay", "efivarfs", "ramfs", "proc", "sysfs") | not))
    | map(.size |= tonumber | .used |= tonumber | .avail |= tonumber) | map(select(.size > 0))
    | sort_by(.mount | length) | unique_by(.dev) | sort_by(.mount)'
