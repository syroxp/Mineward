#!/bin/bash
# Build with a macOS SDK and x86_64 dependencies installed in CMAKE_PREFIX_PATH.
set -euo pipefail
[ "$(uname -s)" = Darwin ] || { echo "Se requiere macOS y el SDK de Apple." >&2; exit 2; }
root=$(cd "$(dirname "$0")/.." && pwd)
build=${BUILD_DIR:-"$root/build-catalina"}
export MACOSX_DEPLOYMENT_TARGET=10.15
cmake -S "$root/engine" -B "$build" -G "Unix Makefiles" \
    -DCMAKE_INSTALL_PREFIX="$build/stage" -DCMAKE_BUILD_TYPE=MinSizeRel \
    -DCMAKE_OSX_ARCHITECTURES=x86_64 -DCMAKE_OSX_DEPLOYMENT_TARGET=10.15 \
    -DCMAKE_OSX_SYSROOT="$(xcrun --sdk macosx --show-sdk-path)" \
    -DCMAKE_FIND_FRAMEWORK=LAST -DRUN_IN_PLACE=OFF -DENABLE_LTO=OFF \
    -DBUILD_UNITTESTS=OFF -DBUILD_BENCHMARKS=OFF -DENABLE_REDIS=OFF \
    -DENABLE_POSTGRESQL=OFF -DENABLE_LEVELDB=OFF -DENABLE_SPATIAL=OFF \
    -DENABLE_GETTEXT=ON -DENABLE_SOUND=ON -DENABLE_CURL=ON "$@"
cmake --build "$build" -j "${JOBS:-2}"
cmake --install "$build"
[ ! -e "$build/Unreal.app" ] || { echo "Usa un BUILD_DIR nuevo para no sustituir Unreal.app."; exit 1; }
mv "$build/stage/luanti.app" "$build/Unreal.app"
res="$build/Unreal.app/Contents/Resources"
cp "$root"/{README.md,LICENCIAS.md} "$root/engine"/{LICENSE.txt,COPYING.LESSER} "$res/"
python3 "$root/tools/avisos.py" "$res/doc/licencias"
python3 "$root/tests/catalina.py" "$build/Unreal.app"
