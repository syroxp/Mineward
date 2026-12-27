# Mineward 1.26.5 — Mobile controls and menus

This version retains Luanti 5.15.2, Mineclonia 0.125.0, the fireplace animation,
the Aegis loading screen, the original bee icon, and the 1.26.2 click effect.
The changes are to engine input, pause/chat, avatar animations and main-menu Lua.
See docs/MOBILE-CONTROLS.md and docs/MW-WORLD-SERVER-UI.md for implementation details.

Reference material (layout and behavior, not proprietary game files):
- https://www.minecraft.net/ko-kr/article/1-19-50-update-available-bedrock
- https://www.minecraft.net/en-us/article/bedrock-pause-feature-support
- https://www.minecraft.net/en-us/article/new-emote-features-bedrock-edition
- https://feedback.minecraft.net/hc/en-us/community/posts/36960637452557
- https://learn.microsoft.com/en-us/minecraft/creator/reference/content/skinpacksreference/skinpackjsonreference
- https://feedback.minecraft.net/hc/en-us/articles/32611282671245-Minecraft-1-21-51-Bedrock

Settings screens have seven functional categories, a real scrolling area,
proportional layout, persistent selections, actual sliders and direct access to
the original advanced settings. Touch controls have three selectable schemes.
Ping is directory-reported latency (not a measurement from the player's phone);
missing counts or ping remain unknown. Mineward connects to compatible
Luanti/Mineward servers only.

The default skin is a newly drawn pixel character inspired by the familiar wide
block avatar, not an official Minecraft texture. Existing selected skins remain
unchanged. Dressing room uses the actual Mineclonia skin system.

## Verification

From source root:
    texlua tests/mw_bedrock_layout.lua
    texlua tests/mw_server_directory.lua
    texlua tests/mw_settings_layout.lua
    g++ -std=c++17 tests/test_mineward_touch.cpp -o /tmp/test_mw_touch && /tmp/test_mw_touch

Native build: NDK 29.0.14206865, CMake 3.22.1, ABI armeabi-v7a, min platform
android-21, Gettext enabled. Instructions in ANDROID-ARMV7.md and tools/android-armv7.sh.
Standard Gradle build may use -PminewardTouchPreview=true to select the
isolated package org.mineward.game.v25, or use the default org.mineward.game.
In the delivered build the unchanged Java shell/resources were reused from
the verified previous Mineward APK; tools/repack_mineward_125.py reconstructs
the unsigned package using the new compiled engine and updated assets.
Sign with a release keystore not included in this source.

The deliverable has a separate Android package because the preceding private
release key was unavailable. Preserve older installs containing worlds.
No physical Galaxy A02s rendering or gameplay test is claimed.
