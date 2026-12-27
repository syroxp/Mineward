-- SPDX-License-Identifier: LGPL-2.1-or-later
-- Native Mineward settings; shared by main menu and in-game pause.
local M = {}
local E = core.formspec_escape
local typography=dofile((core.get_builtin_path and core.get_builtin_path() or "engine/builtin/").."common/mw_typography.lua")
local S = core.settings
local pages = {
 {"touch", "Touch", "Controls", "touch"},
 {"keyboard", "Keyboard & Mouse", "Controls", "keyboard"},
 {"controller", "Controller", "Controls", "controller"},
 {"general", "General", "General", "general"},
 {"video", "Video", "General", "video"},
 {"audio", "Audio", "General", "audio"},
 {"accessibility", "Accessibility", "General", "accessibility"},
}
local modes = {
 {"dpad", "D-Pad & tap to interact", "Four direction buttons; tap blocks to interact."},
 {"joystick", "Joystick & tap to interact", "Drag the movement stick; tap blocks to interact."},
 {"buttons", "Joystick & aim crosshair", "Aim with the crosshair and use separate action buttons."},
}
local values = {
 touchscreen_sensitivity={.04,.60,.002,.2, "Sensitivity", "pct"},
 mineward_touch_button_scale={.8,1.2,.01,1,"Button size","ratio"},
 mineward_touch_opacity={.35,1,.01,.85,"Button opacity","ratio"},
 touch_long_tap_delay={100,1000,25,400,"Long press delay","ms"},
 joystick_deadzone={0,16000,256,2048,"Stick dead zone","raw"},
 joystick_frustum_sensitivity={40,300,5,170,"Look sensitivity","raw"},
 mouse_sensitivity={.04,.60,.002,.2,"Sensitivity","pct"},
 viewing_range={32,160,8,56,"Render distance","blocks"},
 fps_max={20,60,5,40,"Frame rate limit","fps"},
 fov={50,110,1,72,"Field of view","deg"},
 sound_volume={0,1,.01,.8,"Master volume","ratio"},
 sound_volume_unfocused={0,1,.01,.3,"Background volume","ratio"},
 gui_scaling={.75,1.75,.05,1,"UI scale","ratio"},
 hud_scaling={.75,1.5,.05,1,"HUD scale","ratio"},
 view_bobbing_amount={0,1,.05,1,"View bobbing","ratio"},
}
local toggles = {
 invert_mouse="Invert Y-axis", autojump="Auto jump", fixed_virtual_joystick="Fixed joystick",
 safe_dig_and_place="Safe digging and placing", mute_sound="Mute sound", smooth_lighting="Smooth lighting",
 enable_dynamic_shadows="Dynamic shadows", enable_post_processing="Post processing",
 enable_fog="Fog", enable_3d_clouds="3D clouds", vsync="VSync",
 show_nametag_backgrounds="Name tag backgrounds", arm_inertia="Hand movement",
 show_debug="Show debug information", enable_joysticks="Enable controller",
}
local presets = {
 light={56,40,"simple",false,false},
 balanced={96,60,"fancy",false,false},
 high={160,60,"fancy",true,true},
}
local function tex(n)
 return E(defaulttexturedir.."mw_"..n..".png")
end
local function slider_value(k)
 local d=values[k]; local v=tonumber(S:get(k)) or d[4]
 return math.max(d[1],math.min(d[2],v))
end
local function display(k)
 local d=values[k]; local v=slider_value(k)
 if d[6]=="ratio" then return math.floor(v*100+.5).."%"
 elseif d[6]=="pct" then return math.floor((v-d[1])/(d[2]-d[1])*100+.5)
 elseif d[6]=="ms" then return math.floor(v).." ms"
 elseif d[6]=="blocks" then return math.floor(v).." blocks"
 elseif d[6]=="fps" then return math.floor(v).." FPS"
 elseif d[6]=="raw" then return math.floor(v)
 else return math.floor(v).."°" end
end
local function frame()
 local info=core.get_window_info and core.get_window_info() or {max_formspec_size={x=16,y=9}}
 local z=info.max_formspec_size
 local metrics=typography.metrics(info)
 local u=math.min(z.x/12,z.y/8.4)
 local L={W=z.x/u,H=z.y/u,u=u,metrics=metrics,out={"formspec_version[6]size["..z.x..","..z.y.."]padding[0,0]bgcolor[#0000;neither]",
  "style_type[button;border=false;bgimg="..tex("gray")..";bgimg_middle=3;textcolor=#ffffff]",
  "style_type[label;textcolor=#ffffff;font_size="..metrics.points.."]"}}
 function L:add(s) self.out[#self.out+1]=s end
 function L:p(x,y) return ("%.4f,%.4f"):format(x*u,y*u) end
 function L:r(x,y,w,h) return self:p(x,y)..";"..self:p(w,h) end
 function L:box(x,y,w,h,c) self:add("box["..self:r(x,y,w,h)..";"..c.."]") end
 function L:img(x,y,w,h,n) self:add("image["..self:r(x,y,w,h)..";"..tex(n).."]") end
 function L:text(x,y,w,h,s,c,a,bold)
  local markup="<global margin=0 valign=middle halign="..(a or "left").." color="..(c or "#ffffff").." fontsize="..self.metrics:hyper(self.metrics.points).." bold="..(bold and "yes" or "no")..">"..core.hypertext_escape(tostring(s))
  self:add("hypertext["..self:r(x,y,w,h)..";mw_settings_text;"..E(markup).."]")
 end
 function L:btn(x,y,w,h,id,label,skin,align)
  skin=skin or "gray"
  local active=skin=="green" or skin=="dark" or skin=="selected"
  local point=self.metrics:fit(label,w*self.u*self.metrics.ppu,h*self.u*self.metrics.ppu,false)
  local hover=skin=="light" and "light" or (skin.."_hover")
  for _,state in ipairs({"",":hovered",":focused",":pressed",":hovered+focused",":pressed+focused",":pressed+hovered"}) do
   local texture=skin
   if not active then
    if state:find("pressed",1,true) then texture=skin.."_pressed"
    elseif state:find("hovered",1,true) then texture=hover end
   end
   self:add("style["..id..state..";border=false;bgimg="..tex(texture)..";bgimg_middle=3;font_size="..point..";textalign="..(align or "center")..";textcolor="..(skin=="light" and "#242424" or "#ffffff").."]")
  end
  self:add("button["..self:r(x,y,w,h)..";"..id..";"..E(label).."]")
  if skin=="selected" or id:find("mw_page_",1,true) and skin=="dark" then self:box(x+w*.30,y+h-.045,w*.4,.032,"#ffffff") end
 end
 return L
end
local function list_title(L,x,y,w,s)
 L:text(x,y,w,.5,s,"#ffffff")
 L:box(x,y+.52,w,.03,"#66676a")
 return y+.65
end
function M.render(data)
 local L=frame()
 local page=data.mw_page or "touch"
 local page_title="Touch"
 for _,p in ipairs(pages) do if p[1]==page then page_title=p[2] end end
 L:box(0,0,L.W,L.H,"#303132ed")
 L:box(0,0,L.W,.75,"#e3e4e6")
 L:box(0,.71,L.W,.04,"#a0a1a3")
 L:btn(.08,.065,.66,.59,"mw_back","<","light")
 L:text(.85,.08,L.W*.26,.57,"Settings","#222222")
 L:text(L.W*.37,.08,L.W*.56,.57,page_title.." Settings","#222222","center",true)
 local pane=math.min(4.1,L.W*.32)
 L:box(0,.78,pane,L.H-.78,"#313234")
 L:box(pane,.78,.04,L.H-.78,"#151617")
 local sy=.96
 local section
 for _,p in ipairs(pages) do
  if section~=p[3] then
   L:text(.16,sy,pane-.32,.38,p[3],"#bcbec1")
   sy=sy+.43;section=p[3]
  end
  L:btn(.08,sy,pane-.18,.76,"mw_page_"..p[1],"      "..p[2],page==p[1] and "dark" or "light","left")
  L:img(.21,sy+.18,.40,.40,"s_"..p[4]..(page==p[1] and "_active" or ""))
  sy=sy+.84
 end
 L:btn(.08,L.H-.74,pane-.18,.61,"mw_advanced","All settings","gray")
 local x=pane+.16; local width=L.W-x-.45; local y0=.96; local height=L.H-y0-.13
 L:box(pane+.04,.78,L.W-pane-.04,L.H-.78,"#464749")
 -- All controls live in a scrolling pane, not a fixed 16:9 surface.
 local rows={}
 local original=L.out; L.out=rows
 local y=0
 local function title(s) y=list_title(L,.11,y,width-.22,s) end
 local function note(s)
  L:text(.14,y,width-.28,.60,s,"#dedee0")
  y=y+.65
 end
 local function toggle(k)
  local on=S:get_bool(k,false)
  L:text(.14,y,width*.72,.60,toggles[k],"#ffffff")
  L:btn(width-1.22,y+.025,1.08,.54,"mw_toggle_"..k,on and "ON" or "OFF",on and "green" or "dark")
  L:box(.10,y+.67,width-.20,.018,"#606164")
  y=y+.77
 end
 local function slider(k)
  local d=values[k]; local current=math.floor((slider_value(k)-d[1])/d[3]+.5); local max=math.floor((d[2]-d[1])/d[3]+.5)
  L:text(.14,y,width-.28,.42,d[5]..": "..display(k),"#ffffff")
  L:add("scrollbaroptions[min=0;max="..max..";smallstep=1;largestep="..math.max(1,math.floor(max/10))..";thumbsize=1;arrows=hide]")
  L:add("scrollbar["..L:r(.16,y+.45,width-.32,.39)..";horizontal;mw_slider_"..k..";"..current.."]")
  y=y+1.02
 end
 if page=="touch" then
  title("Control mode")
  local mode=S:get("mineward_touch_scheme") or "dpad"
  local selected=modes[1]
  for _,m in ipairs(modes) do if m[1]==mode then selected=m end end
  local cardw=math.min(width*.47,4.2)
  L:box(.13,y,cardw,1.55,"#303132")
  L:img(.20,y+.08,cardw-.14,1.39,"control_"..selected[1])
  L:text(cardw+.31,y+.08,width-cardw-.43,.52,"Selected:","#d3d3d3")
  L:text(cardw+.31,y+.62,width-cardw-.43,.83,selected[2],"#ffffff")
  y=y+1.64
  for _,m in ipairs(modes) do
   L:btn(.13,y,width-.26,.65,"mw_mode_"..m[1],m[2],selected[1]==m[1] and "selected" or "light")
   y=y+.71
  end
  note(selected[3]); slider("touchscreen_sensitivity"); slider("mineward_touch_button_scale"); slider("mineward_touch_opacity")
  toggle("invert_mouse"); toggle("autojump"); toggle("fixed_virtual_joystick"); toggle("safe_dig_and_place"); slider("touch_long_tap_delay")
  if INIT=="pause_menu" and core.show_touchscreen_layout then
   L:btn(.13,y,width-.26,.69,"mw_layout","Customize controls","light");y=y+.80
  end
 elseif page=="keyboard" then
  title("Keyboard & Mouse"); slider("mouse_sensitivity");toggle("invert_mouse");toggle("autojump")
  L:btn(.13,y,width-.26,.69,"mw_keyboard_settings","Key bindings and mouse options","light");y=y+.80
 elseif page=="controller" then
  title("Controller");toggle("enable_joysticks");slider("joystick_deadzone");slider("joystick_frustum_sensitivity");note("Controller support takes effect after restarting Mineward.")
  L:btn(.13,y,width-.26,.69,"mw_controller_settings","Controller options","light");y=y+.80
 elseif page=="video" then
  title("Graphics preset")
  local w=(width-.28)/3
  for i,k in ipairs({"light","balanced","high"}) do
   local p=presets[k]
   local select=tonumber(S:get("viewing_range"))==p[1] and tonumber(S:get("fps_max"))==p[2] and S:get("leaves_style")==p[3] and S:get_bool("enable_dynamic_shadows")==p[4]
   L:btn(.13+(i-1)*w,y,w-.035,.74,"mw_preset_"..k,k:sub(1,1):upper()..k:sub(2),select and "green" or "light")
  end
  y=y+.86
  note("Light is recommended for lower-memory phones.")
  slider("viewing_range");slider("fps_max");slider("fov");slider("gui_scaling");slider("hud_scaling")
  for _,k in ipairs({"smooth_lighting","enable_fog","enable_3d_clouds","enable_dynamic_shadows","enable_post_processing","vsync"}) do toggle(k) end
  note("Some rendering options apply when you re-enter a world.")
 elseif page=="audio" then
  title("Volume");slider("sound_volume");slider("sound_volume_unfocused");toggle("mute_sound")
 elseif page=="accessibility" then
  title("Display and comfort");slider("gui_scaling");slider("hud_scaling");toggle("show_nametag_backgrounds");slider("view_bobbing_amount");toggle("arm_inertia")
  note("UI and HUD scale apply to all menus and controls.")
 else
  title("General");toggle("autojump");toggle("safe_dig_and_place");toggle("show_debug")
  note("World-specific game mode, difficulty and multiplayer settings are in Edit World.")
 end
 L.out=original
 local max=math.max(0,math.ceil((y+.09-height)*L.u*10))
 L:add("scrollbaroptions[min=0;max="..max..";smallstep=3;largestep=12;thumbsize="..math.max(1,math.floor(height*L.u*10))..";arrows=hide]")
 L:add("scroll_container["..L:r(x,y0,width,height)..";mw_settings_scroll;vertical;0.1]")
 L:add(table.concat(rows));L:add("scroll_container_end[]")
 if max>0 then
  L:add("scrollbar["..L:r(L.W-.28,y0,.20,height)..";vertical;mw_settings_scroll;"..math.min(data.mw_scroll or 0,max).."]")
 end
 return table.concat(L.out)
end
function M.submit(data,fields)
 if fields.mw_back or fields.quit then return "back" end
 if fields.mw_advanced then return "advanced" end
 if fields.mw_keyboard_settings then return "keyboard" end
 if fields.mw_controller_settings then return "controller" end
 if fields.mw_layout and core.show_touchscreen_layout then core.show_touchscreen_layout();return "handled" end
 if fields.mw_settings_scroll then
  local v=core.explode_scrollbar_event(fields.mw_settings_scroll)
  if v and v.value then data.mw_scroll=v.value end
 end
 for _,p in ipairs(pages) do
  if fields["mw_page_"..p[1]] then data.mw_page=p[1];data.mw_scroll=0;return "refresh" end
 end
 for _,m in ipairs(modes) do
  if fields["mw_mode_"..m[1]] then
   S:set("mineward_touch_scheme",m[1])
   S:set("touch_interaction_style",m[1]=="buttons" and "buttons_crosshair" or "tap")
   write_settings_early();return "refresh"
  end
 end
 for k in pairs(toggles) do
  if fields["mw_toggle_"..k] then S:set_bool(k,not S:get_bool(k,false));write_settings_early();return "refresh" end
 end
 for k,p in pairs(presets) do
  if fields["mw_preset_"..k] then
   S:set("viewing_range",tostring(p[1]));S:set("fps_max",tostring(p[2]));S:set("leaves_style",p[3])
   S:set_bool("enable_dynamic_shadows",p[4]);S:set_bool("enable_post_processing",p[5]);S:set_bool("smooth_lighting",true)
   write_settings_early();return "refresh"
  end
 end
 for k,d in pairs(values) do
  local raw=fields["mw_slider_"..k]
  if raw then
   local event=core.explode_scrollbar_event(raw)
   if event and event.type=="CHG" and tonumber(event.value) then
    local v=math.max(d[1],math.min(d[2],d[1]+event.value*d[3]))
    S:set(k,("%.4g"):format(v));write_settings_early();return "refresh"
   end
  end
 end
 return nil
end
return M
