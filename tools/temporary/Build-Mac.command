#!/bin/bash
# SPDX-License-Identifier: AGPL-3.0-or-later
set -euo pipefail

repo="$(cd "$(dirname "$0")/../.." && pwd)"
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

if [[ "$(uname -s)" != Darwin ]]; then
    echo "Ce script est prévu pour macOS." >&2
    exit 2
fi
if [[ "$(uname -m)" != arm64 ]]; then
    echo "Ce script cible Apple Silicon arm64." >&2
    exit 2
fi
if ! command -v brew >/dev/null 2>&1; then
    echo "Homebrew manque : https://brew.sh" >&2
    exit 1
fi
developer_dir=$(xcode-select -p 2>/dev/null || true)
if [[ -d "/Applications/Xcode.app/Contents/Developer" ]]; then
    if [[ "$developer_dir" != "/Applications/Xcode.app/Contents/Developer" ]]; then
        sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
    fi
    sudo xcodebuild -runFirstLaunch
    developer_dir=/Applications/Xcode.app/Contents/Developer
fi
if [[ -z "$developer_dir" || "$developer_dir" == "/Library/Developer/CommandLineTools" ]] || ! command -v xcodebuild >/dev/null 2>&1; then
    echo "Xcode complet manque. Installe-le depuis l’App Store, puis relance ce script." >&2
    exit 1
fi

brew install rust ffmpeg pkg-config llvm python
export LIBCLANG_PATH="$(brew --prefix llvm)/lib"
export MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-13.0}"

cd "$repo"
cargo build --release --locked

binary="$repo/target/release/eyepiece-pc"
[[ -x "$binary" ]] || { echo "Binaire absent : $binary" >&2; exit 1; }
echo "Binaire compilé : $binary"
echo "Lance ensuite :"
echo "  cd $repo/tools/temporary && bash Bureau.command --fps 30"
