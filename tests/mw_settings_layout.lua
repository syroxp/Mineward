-- Exercises actual settings renderer and submit handler in both environments.
local settings={mineward_touch_scheme="dpad",touchscreen_sensitivity=".2",sound_volume=".8",viewing_range="56",fps_max="40",leaves_style="simple"}
local writes=0
defaulttexturedir=""
core={
 formspec_escape=function(s) return tostring(s):gsub("([;,%[%]\\])","\\%1") end,
 hypertext_escape=function(s) return tostring(s):gsub("<","&lt;") end,
 get_window_info=function() return {max_formspec_size={x=16,y=7.2}} end,
 explode_scrollbar_event=function(s) local t,v=s:match("^(%a+):(%d+)$");return {type=t,value=tonumber(v)} end,
 settings={
 get=function(_,k) return settings[k] end,
 get_bool=function(_,k,default) if settings[k]==nil then return default end; return settings[k]==true end,
 set=function(_,k,v) settings[k]=v end,
 set_bool=function(_,k,v) settings[k]=v end
 }
}
function write_settings_early() writes=writes+1 end
local M=dofile("engine/builtin/common/settings/mw_settings.lua")
local data={}
for _,size in ipairs({{16,7.2},{12.8,7.2},{10.24,7.68},{24,10.8},{8.54,4.8}}) do
 core.get_window_info=function() return {max_formspec_size={x=size[1],y=size[2]}} end
 for _,p in ipairs({"touch","keyboard","controller","general","video","audio","accessibility"}) do
  assert(M.submit(data,{["mw_page_"..p]=true})=="refresh")
  local f=M.render(data)
  assert(f:find("mw_page_"..p..";",1,true))
  assert(f:find("mw_settings_scroll",1,true))
  assert(f:find("mw_back;<",1,true))
 end
end
assert(M.submit(data,{mw_mode_buttons=true})=="refresh")
assert(settings.mineward_touch_scheme=="buttons" and settings.touch_interaction_style=="buttons_crosshair")
M.submit(data,{mw_page_touch=true})
assert(M.render(data):find("control_buttons.png",1,true))
assert(M.submit(data,{mw_slider_sound_volume="CHG:63"})=="refresh")
assert(tonumber(settings.sound_volume)==.63)
assert(M.submit(data,{mw_toggle_invert_mouse=true})=="refresh")
assert(settings.invert_mouse==true)
assert(M.submit(data,{mw_preset_light=true})=="refresh")
assert(settings.viewing_range=="56" and not settings.enable_dynamic_shadows)
assert(M.submit(data,{mw_back=true})=="back")
assert(writes==4)
print("PASS settings seven pages x five display dimensions, persisted mode, slider, toggle and preset")
