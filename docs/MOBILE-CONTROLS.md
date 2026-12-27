# Mineward mobile controls

The native Luanti client implements a compact, landscape-first touch HUD. All glyphs are original Mineward pixel assets; no Minecraft game resources are included.

References reviewed before implementation:
- [Minecraft 1.21.130 official changelog](https://feedback.minecraft.net/hc/en-us/articles/41446685014669-Minecraft-Bedrock-Edition-1-21-130-Mounts-of-Mayhem): the established D-pad + tap, joystick + tap and joystick + aim-crosshair control modes.
- [Official touch controls feedback announcement](https://feedback.minecraft.net/hc/en-us/community/posts/4681918652045-Updated-Touch-Controls-Feedback-Bedrock-Beta-?page=7): movement joystick, jump/crouch/sprint, and dedicated action buttons that interact at the crosshair. It explicitly describes tap/crosshair differences.
- [Bedrock 1.19.50 release](https://www.minecraft.net/es-es/article/1-19-50-update-available-bedrock): camera movement and button presses in tandem and fixes for hotbar interaction.
- User-provided screenshots define placement, compact borders, center top row, and the movement/action areas.

## Native behavior
- `mineward_touch_scheme=dpad`: eight digital movement directions with visual state, sliding between directions, a center sneak button and direct tap/hold interactions. Android default.
- `mineward_touch_scheme=joystick`: analog joystick with tap/hold interactions. Fixed or floating joystick according to the existing setting.
- `mineward_touch_scheme=buttons`: analog joystick; camera aiming with separate native dig/place actions. Existing Luanti crosshair plumbing determines interaction targets.
- `mineward_touch_scheme=legacy`: previous Luanti touch interaction style remains available.
- Four top-center actions emit real keyboard actions for Emotes, Chat, Pause and camera perspective; the inventory and overflow remain accessible separately.
- `mineward_touch_button_scale` (0.8–1.2) and `mineward_touch_opacity` (0.35–1.0) affect only touch controls. Existing `touchscreen_sensitivity`, `touch_long_tap_delay` and `fixed_virtual_joystick` settings still work.
- Hotbar selection takes priority over controls when a custom layout overlaps it. On resize, hide or a settings change, held controls are released to avoid stuck movement and phantom digs.
- Existing custom touch layout JSON is retained; the scheme key labels new custom layouts. A layout created for a different scheme is not used when switching schemes.

## Verification
Run from the Unreal source directory:
```
g++ -std=c++17 -Wall -Wextra -pedantic tests/test_mineward_touch.cpp -o /tmp/test_mineward_touch
/tmp/test_mineward_touch
python3 tools/mw_touch_art.py
```

The C++ geometry test exercises 81 combinations of landscape size, density, HUD scale and touch scale, including 1600×720, representative of the Galaxy A02s. All eight movement directions are verified in the engine's expected angle range, including center/dead-zone cancellation. Native Android compilation is checked as part of the release build. Physical touchscreen input on a Galaxy A02s still requires a real device test.
