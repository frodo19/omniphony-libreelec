#!/usr/bin/env bash
# Builds omniphony-x86_64-libreelec.tar.gz for LibreELEC on x86_64 from the exact upstream commits named below.
#
#   ./build.sh                 clones into ./work, writes ./out/omniphony-x86_64-libreelec.tar.gz and ./out/SHA256SUMS
#   WORK=/path ./build.sh      use the checkouts in /path/Omniphony and /path/harletty-bridge (cloned when missing)
#   OUT=/path ./build.sh       write the result there
#
# Needs: git, a Rust toolchain (rustc/cargo 1.97 was used; Omniphony wants 1.89 or later), gcc, strip, tar, sha256sum,
# and the libraries the Omniphony engine builds against (see BUILD.md).
set -euo pipefail

OMNIPHONY_COMMIT=c155c5e6914a7e4a99e27d37930891b8ab250c76
HARLETTY_COMMIT=434420c0e2bd31d1bd230305fa21513b6ea35c78

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
work=${WORK:-$here/work}
out=${OUT:-$here/out}
mkdir -p "$work" "$out"

# 1. The sources, side by side: harletty-bridge takes bridge_api and spdif from ../Omniphony.
[ -d "$work/Omniphony" ] || git clone https://github.com/mgth/Omniphony "$work/Omniphony"
git -C "$work/Omniphony" checkout --detach "$OMNIPHONY_COMMIT"
[ -d "$work/harletty-bridge" ] || git clone https://github.com/harletty/harletty-bridge "$work/harletty-bridge"
# The commit is not on a branch of harletty/harletty-bridge (it is in the v-lix fork), so fetch it by its id.
git -C "$work/harletty-bridge" cat-file -e "$HARLETTY_COMMIT^{commit}" 2>/dev/null || git -C "$work/harletty-bridge" fetch origin "$HARLETTY_COMMIT"
git -C "$work/harletty-bridge" checkout --detach "$HARLETTY_COMMIT"

# 2. The engine and the PCM bridge, then the two decoder bridges. (This harletty-bridge commit names another Omniphony
#    commit in .omniphony-ref; it is built against the one above, whose bridge_api is 0.7.0 as the bridges require.)
(cd "$work/Omniphony/omniphony-renderer" && cargo build --release -p orender_ffi -p pcm_bridge)
(cd "$work/harletty-bridge" && cargo build --release -p harletty-dolby-bridge -p harletty-dts-bridge)

# 3. The helper: one C file, the engine's header, and -ldl.
gcc -O2 -I "$work/Omniphony/omniphony-renderer/orender_ffi/include" \
    -o "$work/omniphony-helper" "$here/helper/omniphony-helper.c" -ldl

# 4. The archive.
pkg=$work/pkg/omniphony
rm -rf "$work/pkg" && mkdir -p "$pkg/LICENSES.harletty-bridge"
r=$work/Omniphony/omniphony-renderer/target/release
b=$work/harletty-bridge/target/release
cp "$work/omniphony-helper" "$pkg/omniphony-helper"
cp "$r/liborender.so" "$pkg/liborender.so.0"
ln -s liborender.so.0 "$pkg/liborender.so"
cp "$r/libpcm_bridge.so" "$b/libharletty_dolby_bridge.so" "$b/libharletty_dts_bridge.so" "$pkg/"
strip "$pkg/omniphony-helper" "$pkg/liborender.so.0" "$pkg"/libpcm_bridge.so "$pkg"/libharletty_*_bridge.so
chmod 755 "$pkg/omniphony-helper" "$pkg"/*.so*

cp "$here/LICENSE" "$pkg/LICENSE.Omniphony-GPL-3.0.txt"
cp "$here/licenses/Apache-2.0.txt" "$pkg/LICENSE.harletty-bridge.txt"
cp "$here/licenses/GPL-3.0.txt" "$here/licenses/LGPL-3.0.txt" "$here/licenses/Opus.txt" \
   "$here/licenses/binary-bridge.txt" "$here/licenses/binary-cli.txt" "$pkg/LICENSES.harletty-bridge/"
cat > "$pkg/SOURCE.txt" <<EOF
Omniphony engine for LibreELEC x86_64 (unofficial build)

The source of everything in this folder, and the licences:
- Omniphony (GPL-3.0-or-later): https://github.com/mgth/Omniphony
  commit $OMNIPHONY_COMMIT   (liborender.so.0, libpcm_bridge.so)
- harletty-bridge (see LICENSES.harletty-bridge): https://github.com/harletty/harletty-bridge
  commit $HARLETTY_COMMIT   (libharletty_dolby_bridge.so, libharletty_dts_bridge.so)
  (a commit of the v-lix fork; GitHub shows it under harletty/harletty-bridge/commit/<sha>, see BUILD.md)
- omniphony-helper: helper/omniphony-helper.c in this repository (GPL-2.0-or-later, from the CoreELEC project)
- How it was built: BUILD.md and build.sh in this repository.
Full licence texts are in this folder.
EOF

tar --sort=name --owner=0 --group=0 --numeric-owner -czf "$out/omniphony-x86_64-libreelec.tar.gz" -C "$work/pkg" omniphony
(cd "$out" && sha256sum omniphony-x86_64-libreelec.tar.gz > SHA256SUMS)
echo "done: $out/omniphony-x86_64-libreelec.tar.gz"
