#!/bin/bash
# SPDX-License-Identifier: AGPL-3.0-or-later
set -euo pipefail

cd "$(dirname "$0")"
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

if [[ "$(uname -s)" != Darwin ]]; then
    echo "Ce script est prévu pour macOS." >&2
    exit 2
fi

if command -v adb >/dev/null 2>&1; then
    adb version
    exit 0
fi

if command -v brew >/dev/null 2>&1; then
    brew install android-platform-tools
    adb version
    exit 0
fi

download_dir="$HOME/Downloads"
mkdir -p "$download_dir"
temp_dir=$(mktemp -d "${TMPDIR:-/tmp}/eyepiece-adb.XXXXXX")
archive="$temp_dir/platform-tools.zip"
trap 'rm -rf -- "$temp_dir"' EXIT

curl --fail --location --show-error --proto '=https' --tlsv1.2 \
    --output "$archive" \
    https://dl.google.com/android/repository/platform-tools-latest-darwin.zip

python3 - "$archive" <<'PY'
import pathlib
import stat
import sys
import zipfile

archive = pathlib.Path(sys.argv[1])
max_total = 50 * 1024 * 1024
max_entry = 20 * 1024 * 1024
total = 0
with zipfile.ZipFile(archive) as zf:
    infos = zf.infolist()
    if len(infos) > 20:
        raise SystemExit("archive has too many entries")
    for info in infos:
        name = info.filename
        if name.startswith(("/", "\\")) or "../" in name or "..\\" in name:
            raise SystemExit(f"unsafe archive path: {name}")
        parts = pathlib.PurePosixPath(name).parts
        if len(parts) > 10:
            raise SystemExit(f"archive path is too deep: {name}")
        mode = (info.external_attr >> 16) & 0o170000
        if mode in (stat.S_IFLNK, stat.S_IFCHR, stat.S_IFBLK, stat.S_IFIFO):
            raise SystemExit(f"unsafe archive entry type: {name}")
        if info.file_size > max_entry:
            raise SystemExit(f"archive entry is too large: {name}")
        total += info.file_size
    if total > max_total:
        raise SystemExit("archive is too large")
    if "platform-tools/adb" not in zf.namelist():
        raise SystemExit("archive has no platform-tools/adb")
PY

target="$download_dir/platform-tools"
mkdir -p "$target"
unzip -q -o "$archive" -d "$download_dir"
chmod 755 "$target/adb"
export PATH="$target:$PATH"
adb version
echo "ADB installé dans $target"
