#!/bin/sh
# SPDX-License-Identifier: LGPL-2.1-or-later
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
build=${BUILD_DIR:-"$root/build-linux"}
out=${1:-"$root/Unreal-linux-x86_64"}
case "$out" in /*) ;; *) out="$PWD/$out";; esac
cmake -S "$root/engine" -B "$build" -DCMAKE_BUILD_TYPE=MinSizeRel \
    -DRUN_IN_PLACE=ON -DPRECOMPILE_HEADERS=ON -DBUILD_UNITTESTS=OFF \
    -DBUILD_BENCHMARKS=OFF -DBUILD_SERVER=OFF -DENABLE_LEVELDB=OFF \
    -DENABLE_POSTGRESQL=OFF -DENABLE_REDIS=OFF -DENABLE_SPATIAL=OFF \
    -DENABLE_SOUND=ON -DENABLE_GETTEXT=ON
cmake --build "$build" -j "${JOBS:-2}"
cmake --install "$build" --prefix "$out"
install -m 755 "$root/tools/Unreal" "$out/Unreal"
mkdir -p "$out/doc/licencias"
cp "$root/engine/LICENSE.txt" "$root/engine/COPYING.LESSER" "$out/doc/licencias"
cp "$root"/engine/fonts/*.txt "$out/doc/licencias/" || :
for doc in README.md LICENCIAS.md; do
    if [ -f "$root/$doc" ]; then cp "$root/$doc" "$out/"; fi
done
python3 "$root/tools/avisos.py" "$out/doc/licencias"
# On Debian, make the LuaJIT dependency portable along with the package notices.
prefix=${LUAJIT_PREFIX:-/usr}
lib="$prefix/lib/x86_64-linux-gnu/libluajit-5.1.so.2"
notice="$prefix/share/doc/libluajit-5.1-2/copyright"
if [ -f "$lib" ] && [ -f "$notice" ]; then
    mkdir -p "$out/lib"
    cp -L "$lib" "$out/lib/libluajit-5.1.so.2"
    cp "$notice" "$out/doc/licencias/LuaJIT.txt"
fi
"$out/Unreal" --version
