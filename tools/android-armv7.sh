#!/bin/sh
# SPDX-License-Identifier: LGPL-2.1-or-later
# Native Luanti build and unsigned Android package, only ARMv7.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
engine="$root/engine"
: "${ANDROID_HOME:?Install Android SDK platform 34, build tools 35.0.0, NDK 29.0.14206865 and CMake 3.22.1 and set ANDROID_HOME}"
ndk="$ANDROID_HOME/ndk/29.0.14206865"
cmake="$ANDROID_HOME/cmake/3.22.1/bin/cmake"
ninja="$ANDROID_HOME/cmake/3.22.1/bin/ninja"
build="${BUILD_DIR:-$root/build-android-armv7}"
deps="$engine/android/native/deps"
test -x "$cmake"
test -x "$ninja"
test -f "$ndk/build/cmake/android.toolchain.cmake"
command -v msgfmt >/dev/null
if [ ! -d "$deps/armeabi-v7a" ]; then
    mkdir -p "$deps" "$build"
    archive="$build/deps-lite.zip"
    curl -fL --retry 2 https://github.com/luanti-org/luanti_android_deps/releases/download/latest/deps-lite.zip -o "$archive"
    echo "381f2c9c6d5ff458c30f0c66faa36cd88922205317a182670aaef8931a1f1b6b  $archive" | sha256sum -c -
    unzip -q "$archive" 'armeabi-v7a/*' -d "$deps"
fi
"$cmake" -S "$engine" -B "$build" -G Ninja \
    -DCMAKE_MAKE_PROGRAM="$ninja" \
    -DCMAKE_TOOLCHAIN_FILE="$ndk/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI=armeabi-v7a -DANDROID_PLATFORM=android-21 -DANDROID_STL=c++_shared \
    -DCMAKE_BUILD_TYPE=Release -DENABLE_LTO=OFF -DPRECOMPILE_HEADERS=ON \
    -DENABLE_CURL=ON -DENABLE_SOUND=ON -DENABLE_GETTEXT=ON \
    -DBUILD_UNITTESTS=OFF -DENABLE_UPDATE_CHECKER=OFF -DBUILD_DOCUMENTATION=OFF
"$cmake" --build "$build" --parallel "${JOBS:-4}"
jni="$engine/android/native/src/main/jniLibs/armeabi-v7a"
mkdir -p "$jni"
so=$(find "$build" -name libluanti.so -type f | head -n 1)
test -n "$so"
cp "$so" "$jni/libluanti.so"
cp "$ndk/toolchains/llvm/prebuilt/linux-x86_64/sysroot/usr/lib/arm-linux-androideabi/libc++_shared.so" "$jni/libc++_shared.so"
cd "$engine/android"
./gradlew :app:assembleRelease
find app/build/outputs/apk -name '*.apk' -type f -print
