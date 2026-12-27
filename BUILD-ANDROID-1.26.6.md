# Mineward 1.26.6 — Visual polish

The design is based on the supplied Bedrock screenshots and the documented
Bedrock UI/font behavior, while retaining Mineward's independent game identity.
- The proportional pixel font is the unmodified OFL-licensed rendition by
  Idrees Hassan, not a font extracted from a game installation.
  https://github.com/IdreesInc/Minecraft-Font
- The native font renderer aligns sizes to its actual nine-pixel grid, with
  screen/DPI-aware sizing and per-button label fitting for the Play/Settings UI.
- Pause avatar: live player's mesh and texture, fixed frontal viewpoint,
  frame 0, zero animation speed, no automatic or drag rotation. Native GUI
  scene initialization now applies framing before its first draw.
- Home typography, the original stone-style Mineward logo in pause, consistent
  gray/green menu skins, sidebar icons with active-state contrast, white
  hotbar selection, stone-gray inventory/crafting UI, brighter health icons.
- Existing world, multiplayer and touch-scheme behavior is preserved.
- Existing animated fireplace, bee icon, click sound, loading screen remain.

No physical Galaxy A02s runtime test. ARMv7 native release compiled with
NDK 29.0.14206865, CMake 3.22.1, Gettext enabled, min API 21.
The Java shell is reused from the owner's verified 1.26.5 APK. The build
has isolated package `org.mineward.game.v26` because prior signing keys
were unavailable; older installs and worlds are not overwritten. The
standard Android source build supports `-PminewardPolishPreview=true`.

Verification:
    python3 tests/mw_typography_polish.py
    texlua tests/mw_bedrock_layout.lua
    texlua tests/mw_settings_layout.lua
    texlua tests/mw_server_directory.lua
    texlua tests/mw_avatar_emotes.lua
    g++ -std=c++17 tests/test_mineward_touch.cpp -o /tmp/mw_touch && /tmp/mw_touch

Original artwork can be generated with `python3 tools/mw_polish_art.py`.
`tools/repack_mineward_126.py` recreates an unsigned APK using a freshly
compiled native library, the prior verified APK and source assets.
Sign with one's own release key; no private signing key is included.
