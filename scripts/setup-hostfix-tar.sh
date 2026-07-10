#!/bin/bash
# Ubuntu 24.04's current tar (1.35+dfsg-3ubuntu0.2) uses directory-fd syscalls
# that pseudo-native cannot intercept, so every do_package fails with
# "got *at() syscall for unknown directory". Stage the earlier 1.35+dfsg-3build1
# build, which run-build.sh puts ahead of /usr/bin on PATH.
set -euo pipefail

TREE="${LYNX_TREE:-$HOME/imx-yocto}"
DEST="$TREE/hostfix"
DEB_URL="http://archive.ubuntu.com/ubuntu/pool/main/t/tar/tar_1.35+dfsg-3build1_amd64.deb"
DEB_SHA256="015b65ef176021c1846ec8b6152167d5d266c1949ec30ee3367e95fa2b2ead27"
DEB="$DEST/$(basename "$DEB_URL")"

mkdir -p "$DEST/bin"

if [ ! -f "$DEB" ]; then
    echo "fetching $DEB_URL"
    curl -fsSL -o "$DEB" "$DEB_URL"
fi

echo "$DEB_SHA256  $DEB" | sha256sum -c -

rm -rf "$DEST/extracted"
mkdir -p "$DEST/extracted"
dpkg-deb -x "$DEB" "$DEST/extracted"
install -m 0755 "$DEST/extracted/usr/bin/tar" "$DEST/bin/tar"

echo "staged: $DEST/bin/tar"
"$DEST/bin/tar" --version | head -1
