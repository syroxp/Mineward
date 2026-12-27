-- Layout and navigation test using the actual production Lua menu.
-- texlua tests/menu_layout.lua 1560 720 en
local w=tonumber(arg[1]) or 1560
local h=tonumber(arg[2]) or 720
local lang=arg[3] or "en"
defaulttexturedir="engine/textures/base/pack/"
local settings={language=lang,viewing_range="56",fps_max="40",leaves_style="simple"}
core={
    settings={get=function(_,k)return settings[k] or "" end,get_bool=function()return false end},
    formspec_escape=function(s)return s end,
    colorize=function(_,s)return s end,
    get_window_info=function()return {size={x=w,y=h},max_formspec_size={x=w/100,y=h/100}} end,
}
local U=dofile("engine/builtin/mainmenu/unreal.lua")
local tv={tablist={{name="home",get_formspec=U.home.cbf_formspec}},last_tab_index=1}
function tv:set_global_button_handler(fn) self.handler=fn end
function tv:set_tab(t)self.tab=t;return true end
function tv:handle_events(e)self.event=e;return true end
U.install(tv)
for key,target in pairs({solo="local",multi="online",preferences="options",packages="content",credits="about",home="home"}) do
 assert(tv.handler(tv,{[key]=true}) and tv.tab==target)
end
assert(tv.handler(tv,{exit_game=true}) and tv.event=="MenuQuit")
local fs=tv:get_formspec()
assert(not fs:find(";credits;"))
for _,key in ipairs({"solo","preferences","packages","exit_game"}) do assert(fs:find(";"..key..";")) end
print(fs)
-- Production theme must use the bespoke landscape and avoid dynamically rendering
-- menu clouds. The same background is used for the content and world screens.
unreal_ui=true
local calls={}
core.set_background=function(layer,filename)calls[layer]=filename;return filename~="" end
core.set_topleft_text=function()end
core.set_clouds=function(v)calls.clouds=v end
core.set_clouds_color=function()end
core.set_sky_color=function()end
core.log=function()end
settings.menu_theme="dark"
dofile("engine/builtin/mainmenu/game_theme.lua")
mm_game_theme.init()
mm_game_theme.set_engine(true)
assert(calls.background:find("mineward_lobby.png",1,true))
assert(calls.clouds==false)
assert(calls.header=="" and calls.footer=="")
