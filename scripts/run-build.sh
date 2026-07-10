#!/bin/bash
# Build the Lynx image. Must run inside WSL on an ext4 filesystem --
# Yocto cannot build on a /mnt/<drive> DrvFs mount.
set -euo pipefail

TREE="${LYNX_TREE:-$HOME/imx-yocto}"
BUILD="${LYNX_BUILD:-build-lynx}"
TARGET="${1:-lynx-image}"
HOSTFIX="$TREE/hostfix/bin"

# Ubuntu's tar 1.35+dfsg-3ubuntu0.2 uses *at() syscalls that pseudo-native
# cannot intercept, which breaks do_package. hostfix/bin holds the earlier
# 1.35+dfsg-3build1 build, which works.
if [ -x "$HOSTFIX/tar" ]; then
    PATH="$HOSTFIX:$PATH"
    export PATH
else
    echo "error: $HOSTFIX/tar is missing; do_package will fail under pseudo" >&2
    exit 1
fi

# bitbake only populates its hosttools symlink farm for tools that are not
# already linked, so a stale link from an earlier run silently wins.
STALE="$TREE/$BUILD/tmp/hosttools/tar"
if [ -e "$STALE" ] && [ "$(readlink -f "$STALE")" != "$(readlink -f "$HOSTFIX/tar")" ]; then
    echo "removing stale hosttools tar -> $(readlink -f "$STALE")"
    rm -f "$STALE"
fi

cd "$TREE"
# oe-init-build-env references unset vars (BBSERVER); it is not nounset-clean.
set +u
# shellcheck disable=SC1091
source sources/poky/oe-init-build-env "$BUILD" >/dev/null
set -u

exec bitbake "$TARGET"
