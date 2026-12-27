# Mineward pause, avatar, chat and emotes

## Reference and implementation

The supplied Bedrock screenshots are the composition reference. The same in-game
world remains visible, with the left pause panel, green Resume Game button,
Settings, Save & Quit, and a right-side avatar. This is the active client object's
actual mesh and materials (including selected skin), loaded by Luanti's existing
3D formspec renderer, not a pre-rendered image. The local-server Dressing Room
opens Mineclonia's actual /skin editor, where selections are saved to player meta.
A local singleplayer pause stops simulation; multiplayer remains live. A
remote server retains password-change controls, and may provide its own /skin.

On Android without a physical keyboard, Chat opens a full-width, responsive
Chat and Commands formspec with an actual history snapshot (latest 80 messages),
a native editable field and Send. Submitting the field uses the existing
client chat pipeline, closes chat and returns to gameplay. Reopening shows
newly received messages; the desktop chat console remains unchanged.

The four emote options send actual, server-handled animation commands to the
bundled Mineclonia game. They animate the original rig's verified Arm_Right and
Arm_Left bones with interpolation. All cancel when moving, attacking, sneaking,
jumping, dying or mounting, and complete after 2.2 seconds. An external Luanti
server must run the Mineward emote mod to support the commands. Use the camera
perspective control to see the full gesture.

## Character

Mineclonia's licensed B3D model and animations remain in use. The explorer
skin's original pixels have the familiar teal/indigo palette, wide four-pixel
arms, independent facial details and charcoal footwear. Its 64x64 PNG master
is in this directory and the compatible 64x32 atlas is used by the existing
legacy model UV mapping. This is Mineward art, not the proprietary official
Steve texture. Existing stored custom skins are unchanged. New players receive
the wide explorer by default instead of a random slim or wide template.

The animation speed now follows horizontal movement magnitude, using bounded
rates and sharing the phase of the same animation (no unnecessary restarts).
Pose/animation transitions blend over 0.14s, head/body turns use interpolation
and walking pace does not change based on vertical velocity. All other model
animations, gear and collision/physics rules remain intact.

Official research:
- [Bedrock pause feature](https://www.minecraft.net/es-es/article/bedrock-pause-feature-support)
- [Emote features in Bedrock Edition](https://www.minecraft.net/en-us/article/new-emote-features-bedrock-edition)
- [Skin format: wide four-pixel arms and 64x64 standard](https://learn.microsoft.com/en-us/minecraft/creator/reference/content/skinpacksreference/skinpackjsonreference)
- [Minecraft model bone/keyframe animation overview](https://learn.microsoft.com/en-us/minecraft/creator/documents/animations/animationsoverview)

## Verification

`lua tests/mw_avatar_emotes.lua` passes using the engine's bundled Lua 5.1.5.
It checks actual modified player/skin code, gesture actions and cancellation,
speed updates without restarting frames, and saved-player/default-skin
selection. The original PNG assets are checked for 64x32 vs 64x64 dimensions,
face opacity and one-to-one legacy projection. These are automated source
behavior checks, not physical Galaxy A02s rendering tests.
