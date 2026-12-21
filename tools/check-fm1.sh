#!/bin/sh
# Linux x86-64. Build and simulate locally. No device access.
set -eu
cd "$(dirname "$0")/.."
base=290bd39f75600e425d662f7c448562bc080bf5a1
bsp=033f8279df35af942973964fae01872be12759a1
unset AC79_SDK JIELI_TOOLCHAIN
mkdir -p .fm1-dev
cd .fm1-dev
export UV_CACHE_DIR="$PWD/cache"
if [ ! -d fm1-base ]; then
    git clone --no-checkout https://github.com/charlesvestal/fm1-base.git
    git -C fm1-base checkout --detach "$base"
    git -C fm1-base submodule update --init --recursive
fi
cd fm1-base
if [ "$(git rev-parse HEAD)" != "$base" ] ||
   [ "$(git -C bsp rev-parse HEAD)" != "$bsp" ] ||
   [ -n "$(git status --porcelain)" ]; then
    echo "Expected clean pinned fm1-base and BSP checkouts" >&2
    exit 1
fi
tools/setup_toolchain.sh --only jieli,ac79-sdk,python
.venv/bin/python tools/build.py template --host
template/build/host/template_host template/tests/basic.txt template/build/host
.venv/bin/python tools/build.py template --no-ble
sha256sum template/build/template-usb.fwsc
