# Mineward: world creation and servers

## Design reference

The screen layout is informed by the supplied Bedrock screenshots and official
primary sources. The clickable controls and textures are Mineward's own assets.

- [Minecraft: Creating “Create New World”](https://www.minecraft.net/en-us/article/creating-create-new-world)
  explains the category sidebar, settings grouping and usability goals.
- [Minecraft Bedrock 1.21.51 Play screen announcement](https://feedback.minecraft.net/hc/en-us/articles/32611282671245-Minecraft-1-21-51-Bedrock)
  documents Worlds, Realms, Servers and Friends navigation.
- [Bedrock Preview server-tab redesign](https://feedback.minecraft.net/hc/en-us/community/posts/23680677871757-Updated-Servers-Tab-Experience-in-Bedrock-Preview)
  describes featured and custom server navigation.
- [Luanti's global server-directory implementation](https://github.com/luanti-org/serverlist/blob/master/server.py)
  supplies actual public-list player counts and server-directory ping.
- The bundled Luanti documentation (`engine/doc/lua_api.md`, Formspecs)
  specifies named button state selectors and table column behavior.

## Behavior

The selected game mode, difficulty and map type have their own dark-green
surface in normal, hovered, focused and pressed states plus a white underline.
Selection is derived from the editor's draft, survives re-render and category
changes, and is saved into world.mt when CREATE/SAVE is tapped. The change
addresses touch hover propagation overriding selected button textures in the
native formspec engine; it does not simulate a toggle with a click animation.

The server table shows reported current/maximum players and directory-measured
ping in milliseconds. Ping is RTT observed by the Luanti public directory, not
an invented estimate or direct phone-to-server RTT. An unlisted private server
is not necessarily offline. Missing metadata displays an em dash and unknown
status, while a failed refresh suppresses stale stats. No additional host probes
are performed. Existing custom servers are still saved and connectable. A
successful directory refresh re-evaluates the active filter.

Native table controls are used rather than building hundreds of individual
server row widgets. The left/right panel layout scales to the true available
landscape formspec area. Metrics appear first so long server names cannot hide
the player count and ping. The Realms navigation is for saved compatible
private servers, not actual Minecraft Realms hosting.

## Validation

From the Unreal source root:

```sh
texlua tests/mw_bedrock_layout.lua
texlua tests/mw_server_directory.lua
```

The tests exercise the actual Lua rendering and callbacks at five landscape
sizes, all interactive selection states, persisted world settings, selected
server details, refreshed counts, unavailable metadata, and directory response
validation. The directory test uses fixtures, not live third-party probing.
Physical Galaxy A02s verification is still necessary for screen appearance,
touch behavior, and live connectivity.
