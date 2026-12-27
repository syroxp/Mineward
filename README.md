# Mineward

**An independent, open-source voxel sandbox for Android and desktop.**

Explore procedurally generated worlds, build in creative mode, survive, craft and play on compatible multiplayer servers. Mineward is based on the Luanti engine and Mineclonia game and adds its own mobile-friendly interface, menu artwork, touch controls and presentation.

## Current version

**1.26.6** · Android ARMv7 (32-bit), landscape.

- Survival and creative worlds, crafting, inventory and world saving.
- Locally hosted games and the Luanti community server directory.
- Custom menus, skin preview, fixed pause-screen avatar, touch control layouts and low-end performance profiles.
- English and Spanish interface support.

Mineward uses Luanti networking, not Minecraft Bedrock or Xbox Live. It is an independent project and is not affiliated with Mojang or Microsoft.

## Getting the source

```sh
git clone https://github.com/syroxp/Mineward.git
cd Mineward
```

| Directory | Purpose |
| --- | --- |
| `engine/` | Luanti 5.15.2 engine source, native client and Android frontend |
| `engine/games/unreal/` | Mineclonia 0.125.0-based game, Lua mods, textures, audio and content |
| `tools/` | Platform build scripts, artwork tools and Android package utilities |
| `tests/` | Layout, input, gameplay and other verification scripts |
| `docs/` | Development notes and historical test summaries |

The internal game ID `unreal` is retained for save compatibility.

## Building

### Android (ARMv7)

Install JDK 17, Android SDK platform 34, Build Tools 35.0.0, NDK 29.0.14206865 and CMake 3.22.1. Install gettext, curl and unzip on the build host. Then:

```sh
export ANDROID_HOME=/path/to/android-sdk
sh tools/android-armv7.sh
```

The build outputs an unsigned release APK under `engine/android/app/build/outputs/apk/`. Sign it with your own distribution key. To build with the isolated 1.26.6 preview application ID, use the Android Gradle property `-PminewardPolishPreview=true` in the Gradle build step. See [Android build notes](ANDROID-ARMV7.md) and [1.26.6 build notes](BUILD-ANDROID-1.26.6.md) for dependency verification and the previously tested package variant.

The previous release's native ARMv7 build was verified; performance and compatibility on physical Android devices are not guaranteed. The published source does not include a signing key.

### Linux and macOS

The desktop build scripts are `tools/linux.sh` and `tools/catalina.sh`. Requirements and instructions are recorded in [the original build documentation](README.es.md). macOS Catalina has not been verified on physical hardware.

### Tests

```sh
python3 tests/mw_typography_polish.py
texlua tests/mw_bedrock_layout.lua
texlua tests/mw_settings_layout.lua
texlua tests/mw_server_directory.lua
texlua tests/mw_avatar_emotes.lua
g++ -std=c++17 tests/test_mineward_touch.cpp -o /tmp/mw_touch
/tmp/mw_touch
```

## Open source and branding

You are free to use, study, modify and redistribute the code under its applicable open-source licences. See [LICENSE.md](LICENSE.md) for the licence map and [LICENCIAS.md](LICENCIAS.md) for provenance and required upstream notices.

**Mineward is the name of this project.** Please distribute independent forks under a distinct name and identity; do not present a fork as an official Mineward release. This branding policy does not remove any rights granted by the applicable software or asset licences, or prohibit truthful attribution. See [BRANDING.md](BRANDING.md).

## Developers

- [syroxp](https://github.com/syroxp) — project maintainer.
- ChatGPT — development assistance.

Issues and pull requests that improve the game are welcome.
