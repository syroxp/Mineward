# Mineward 1.26.3 — Play UI update

This release preserves Luanti 5.15.2 / Mineclonia, the animated home menu and the
previous click sound. It adds a fullscreen, proportional Play screen, reusable
original pixel UI assets and typeface, world list and world settings editor.
The world card image is a generic Mineward landscape until the world has a
locally saved thumbnail. A played date is recorded when entering a world;
displayed storage size is an estimate based on the main world database files.
The new world editor writes the supported settings to the actual world.mt file.
Realms are shortcuts to compatible saved private servers, not paid or official
Minecraft Realms. The Friends control opens the compatible-server screen;
Microsoft/Xbox friends and Bedrock protocol are not implemented.

Design references (visual/layout research only; no official assets copied):
- https://feedback.minecraft.net/hc/en-us/articles/32611282671245-Minecraft-1-21-51-Bedrock
- https://www.minecraft.net/en-us/article/creating-create-new-world
- https://learn.microsoft.com/en-us/minecraft/creator/documents/tickingareacommand
- https://help.minecraft.net/hc/en-us/articles/20687129531149

The native engine's load screen uses original Mineward assets, real progress, a
larger centred panel and green bar; Aegis startup logo and bar also scale up.
The preview APK uses a separate package (org.mineward.game.ui) because the
previous private signing key was not available. It does not replace or remove
the previous app. Do not uninstall an app containing worlds you want to keep.
The default source package remains org.mineward.game.

## Verify and build

From this source root:
```sh
texlua tests/mw_bedrock_layout.lua
texlua tests/menu_layout.lua 1600 720 en
python3 tests/startup_screen.py
```

Android toolchain: Java 17, Gradle wrapper 8.13, AGP 8.12.3, Android SDK 34,
build-tools 35.0.0, NDK 29.0.14206865, CMake 3.22.1, ABI armeabi-v7a,
platform android-21. Use the Luanti Android ARM dependencies as documented
in ANDROID-ARMV7.md; place the compiled libluanti.so and libc++_shared.so
under engine/android/native/src/main/jniLibs/armeabi-v7a.
Then:
```sh
cd engine/android
./gradlew -PminewardUIPreview=true -PminewardLayoutTests=true :app:assembleRelease :app:testReleaseUnitTest
```
Sign with your own key and verify with tests/verify_android_release.py.
Physical Galaxy A02s runtime performance, visual rendering and interaction are
not verified by the desktop Lua tests or Android JVM layout tests.
