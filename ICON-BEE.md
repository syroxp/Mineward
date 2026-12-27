# Mineward 1.26.4 — Bee launcher icon
The user-selected image is cropped to a square without stretching. The master
PNG is stored in engine/android/Mineward-bee-icon.png and Android mipmap
variants cover 48, 72, 96, 144, and 192 pixels. The manifest continues to use
@mipmap/ic_launcher. No game mechanics, menus, background media or audio
changed. The Android release metadata, menu version label and Lua game
description advance to 1.26.4.

The Android build reuses the original verified ARMv7 native engine from
Mineward 1.26.3; its desktop window caption is intentionally unchanged. The APK
has a new separate application ID org.mineward.game.bee because the previous
workspace's private signing key is unavailable. It installs beside 1.26.3.
Do not uninstall an older app containing saved worlds. No signing key is
included in this source archive.

## Rebuild the icon-only release
From the Unreal source root:
```sh
python3 tools/prepare_bee_release.py /path/to/Mineward-1.26.3-ARMv7.apk
cd engine/android
sh gradlew -PminewardBeePreview=true -PminewardReuseNative=true :app:assembleRelease -x :app:prepareAssets -x :app:zipAssets
```
The script validates the exact previous APK SHA-256, preserves the native
libraries byte-for-byte, and updates the five version-related assets only.
For full source builds follow ANDROID-ARMV7.md with the normal native build.
Use your own signing key. The release verifier checks ARMv7 ABI, package,
real asset integrity, landscape orientation and v2/v3 signatures.
