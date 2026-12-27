-- SPDX-License-Identifier: LGPL-2.1-or-later
-- Mineward responsive Play and world-management screens.
local M={}
local E=core.formspec_escape
local typography=dofile((core.get_builtin_path and core.get_builtin_path() or "engine/builtin/").."common/".."mw_typography.lua")
local function texture(n) return E(defaulttexturedir.."mw_"..n..".png") end
-- Match the visual structure of Bedrock's Play / Create screens while using
-- Mineward's own art. Explicit per-state styles prevent Android's retained
-- touch hover from masking the selected state.
local skins={
 gray={"gray","gray_hover","gray_pressed"},
 light={"light","light","light_pressed"},
 green={"green","green_hover","green_pressed"},
 dark={"dark","dark_hover","dark_pressed"},
 selected={"selected","selected_hover","selected_pressed"},
 red={"red","red","red"},
 purple={"purple","purple","purple"}
}
local function theme()
 return "bgcolor[#0000;neither]style_type[button;border=false;bgimg="..texture("gray")..";bgimg_middle=3;textcolor=#ffffff;font=normal]"..
 "style_type[button:hovered;bgimg="..texture("gray_hover").."]style_type[button:pressed;bgimg="..texture("gray_pressed").."]"..
 "style_type[label;textcolor=#ffffff]style_type[image_button;border=false;bgimg="..texture("gray")..";bgimg_middle=3]"..
 "tableoptions[background=#363636;border=false;highlight=#397d25;highlight_text=#ffffff]"
end
local function frame()
 local info=core.get_window_info()
 local z=info.max_formspec_size
 local metrics=typography.metrics(info)
 local u=math.min(z.x/12,z.y/9)
 local L={W=z.x/u,H=z.y/u,u=u,metrics=metrics,out={"formspec_version[6]size["..z.x..","..z.y.."]padding[0,0]"..theme().."style_type[button,label,field,pwdfield,checkbox,table;textcolor=#ffffff;font_size="..metrics.points.."]"}}
 function L:add(s) self.out[#self.out+1]=s end
 function L:p(x,y) return ("%.4f,%.4f"):format(x*u,y*u) end
 function L:rect(x,y,w,h) return self:p(x,y)..";"..self:p(w,h) end
 function L:box(x,y,w,h,c) self:add("box["..self:rect(x,y,w,h)..";"..c.."]") end
 function L:img(x,y,w,h,path) self:add("image["..self:rect(x,y,w,h)..";"..path.."]") end
 function L:button(x,y,w,h,id,label,skin,align)
  skin=skin or "gray"
  local states=skins[skin] or {skin,skin,skin}
  local textcolor=skin=="light" and "#202020" or "#ffffff"
  local size=self.metrics:fit(label,w*self.u*self.metrics.ppu,h*self.u*self.metrics.ppu,false)
  local properties=";bgimg_middle=3;textcolor="..textcolor..";textalign="..(align or "center")..";font_size="..size..";bgimg="
  self:add("style["..id..properties..texture(states[1]).."]")
  self:add("style["..id..":hovered,"..id..":focused"..properties..texture(states[2]).."]")
  self:add("style["..id..":pressed,"..id..":pressed+hovered,"..id..":pressed+focused,"..id..":pressed+hovered+focused"..properties..texture(states[3]).."]")
  self:add("button["..self:rect(x,y,w,h)..";"..id..";"..E(label).."]")
 end
 -- A logical choice is not a momentary button press. Its surface and underline
 -- are emitted anew on each render from the saved model state.
 function L:choice(x,y,w,h,id,label,selected)
  self:button(x,y,w,h,id,label,selected and "selected" or "light")
  if selected then self:box(x+w*.34,y+h-.050,w*.32,.028,"#ffffff") end
 end
 function L:imgbutton(x,y,w,h,path,id)
  self:add("image_button["..self:rect(x,y,w,h)..";"..path..";"..id..";;false;false]")
 end
 function L:label(x,y,s) self:add("label["..self:p(x,y)..";"..E(s).."]") end
 function L:text(x,y,w,h,s,color,align,bold)
  self:add("hypertext["..self:rect(x,y,w,h)..";mw_text;"..E("<global margin=0 valign=middle halign="..(align or "left")..
    " color="..(color or "#ffffff").." fontsize="..self.metrics:hyper(self.metrics.points).." bold="..(bold and "yes" or "no")..">"..core.hypertext_escape(s)).."]")
 end
 function L:field(x,y,w,h,id,label,value)
  self:add("field["..self:rect(x,y,w,h)..";"..id..";"..E(label)..";"..E(value or "").."]field_close_on_enter["..id..";false]")
 end
 function L:check(x,y,id,label,value) self:add("checkbox["..self:p(x,y)..";"..id..";"..E(label)..";"..tostring(value).."]") end
 function L:finish() return table.concat(self.out) end
 return L
end
M.frame=frame
local function header(L,title,back,friends)
 L:box(0,0,L.W,.72,"#e4e5e8")
 L:box(0,.69,L.W,.06,"#a4a4a4")
 L:button(.08,.07,.62,.56,back,"<","light")
 L:add("style_type[label;font=bold]")
 L:text(L.W*.28,.06,L.W*.44,.60,title,"#202020","center",true)
 L:add("style_type[label;font=normal]")
 if friends then
  L:button(L.W-2.52,.06,2.44,.60,"mw_friends","Friends","light")
 end
end
local function backdrop(L)
 -- Background is rendered behind all interactive controls.
 L:img(0,0,L.W,L.H,texture("world_bg"))
end
function M.shell(active,count)
 local L=frame(); backdrop(L); header(L,"PLAY","home",true)
 local labels={"Worlds ("..count..")","Realms","Servers"}
 local ids={"mw_worlds","mw_realms","mw_servers"}
 local icons={"world","realm","server"}
 local tw=(L.W-.56)/3
 for i=1,3 do
  local x=.25+(i-1)*tw
  L:button(x,.92,tw-.04,.72,ids[i],labels[i],i==active and "dark" or "gray")
  L:imgbutton(x+.20,1.07,.42,.42,texture("i_"..icons[i]),ids[i].."_icon")
  if i==active then L:box(x+tw*.36,1.60,tw*.28,.035,"#ffffff") end
 end
 return L
end
local function count_worlds()
 local n=0
 for _,w in ipairs(core.get_worlds()) do if w.gameid=="unreal" then n=n+1 end end
 return n
end
M.count_worlds=count_worlds
local function settings(w) return Settings(w.path..DIR_DELIM.."world.mt") end
local function getbool(s,k,d) local v=s:get(k); if v==nil then return d end; return core.is_yes(v) end
local function filesize(path)
 local ok,v=pcall(function()
  local f=io.open(path,"rb"); if not f then return nil end
  local n=f:seek("end"); f:close(); return n
 end)
 return ok and v or nil
end
local function preview(w)
 local p=w and w.path..DIR_DELIM.."mineward_preview.png"
 return p and filesize(p) and E(p) or texture("world_preview")
end
local function worldsize(w)
 local sum=0
 for _,n in ipairs({"map.sqlite","map.sqlite-wal","players.sqlite","auth.sqlite","mod_storage.sqlite","world.mt"}) do
  sum=sum+(filesize(w.path..DIR_DELIM..n) or 0)
 end
 return sum>0 and ("%.1f MB"):format(sum/1048576) or "—"
end
function M.worlds(tv,data)
 local worlds=menudata.worldlist:get_list()
 local L=M.shell(1,#worlds)
 L:button(L.W-4.15,1.84,3.90,.70,"mw_create","Create new world","green")
 L:label(.32,2.17,"Saved worlds")
 local y0=2.75
 local vh=L.H-y0-.18
 if #worlds==0 then
  L:img(L.W/2-.6,3.25,1.2,1.2,texture("i_world"))
  L:text(L.W*.15,4.65,L.W*.70,.72,"Your worlds will appear here.","#ffffff","center")
  return L:finish()
 end
 local step=1.33; local max=math.max(0,math.ceil((#worlds*step-vh)*L.u*10))
 L:add("scrollbaroptions[min=0;max="..max..";smallstep=3;largestep=10;thumbsize="..math.max(1,math.floor(vh*L.u*10)).."]")
 L:add("scroll_container["..L:rect(.25,y0,L.W-.76,vh)..";mw_scroll;vertical;0.1]")
 local w=L.W-.80
 for i,world in ipairs(worlds) do
  local y=(i-1)*step; local s=settings(world)
  L:box(0,y,w,1.23,"#464749"); L:box(0,y,w,.035,"#68686a")
  L:imgbutton(.09,y+.11,1.64,1.01,preview(world),"mw_thumb_"..i)
  local ew=1.23; local meta=2.02
  L:button(1.82,y,w-1.82-ew-meta,1.23,"mw_play_"..i,"  "..world.name.."\n  "..(getbool(s,"creative_mode",false) and "Creative" or "Survival"),"gray","left")
  L:button(w-ew-meta,y,meta,1.23,"mw_meta_"..i,worldsize(world).."\n"..((s:get("mineward_last_played") or "—"):gsub("^(%d%d/%d%d/)20(%d%d)$","%1%2")),"gray")
  L:button(w-ew,y,ew,1.23,"mw_edit_"..i,"\nEdit","gray")
  L:imgbutton(w-ew+.43,y+.14,.38,.38,texture("i_edit"),"mw_editicon_"..i)
 end
 L:add("scroll_container_end[]")
 if max>0 then L:add("scrollbar["..L:rect(L.W-.42,y0,.20,vh)..";vertical;mw_scroll;"..math.min(data.scroll or 0,max).."]") end
 return L:finish()
end
local function launch(i)
 local w=menudata.worldlist:get_list()[i]; if not w then return false end
 local s=settings(w); local ok,day=pcall(os.date,"%d/%m/%Y")
 if ok then s:set("mineward_last_played",day); s:write() end
 menu_worldmt_legacy(i)
 local raw=menudata.worldlist:get_raw_index(i)
 core.settings:set("mainmenu_last_selected_world",tostring(raw))
 core.settings:set("menu_last_game",w.gameid)
 local host=getbool(s,"mineward_host",false)
 core.settings:set_bool("enable_server",host)
 core.settings:set_bool("server_announce",false)
 gamedata.selected_world=raw; gamedata.address=""; gamedata.singleplayer=not host
 gamedata.playername=core.settings:get("name") or ""
 if gamedata.playername=="" then gamedata.playername="Player" end
 gamedata.password=""; gamedata.port=tonumber(s:get("mineward_port")) or 30000
 core.start(); return true
end
M.launch=launch
local categories={{"general","General","general"},{"advanced","Advanced","advanced"},{"multi","Multiplayer","friends"},{"cheats","Cheats","cheats"},{"packs","Resource Packs","packs"}}
local difficulties={"Peaceful","Easy","Normal","Hard"}
local modes={"Survival","Creative"}
local rules={{"mcl_keep_inventory","Keep inventory",false},{"mcl_mobs_spawn","Mob spawning",true},{"mcl_mobs_griefing","Mob griefing",true},{"mcl_enable_fire","Fire spreads",true},{"mcl_do_weather_cycle","Weather cycle",true}}
local function draw_editor(d)
 local L=frame(); backdrop(L); header(L,d.world and "EDIT WORLD" or "CREATE NEW WORLD","mw_back",false)
 local s=math.min(L.W*.32,5.5); local x=s+.18; local w=L.W-x-.22
 L:box(0,.78,s,L.H-.78,"#303133")
 local imageh=math.min((s-.34)*.5625,2.55)
 L:img(.17,.95,s-.34,imageh,preview(d.world))
 local cy=1.05+imageh
 L:button(.17,cy,s-.34,.64,"mw_commit",d.world and "SAVE" or "CREATE","green")
 L:button(.17,cy+.72,s-.34,.60,"mw_realm_create","Realm servers","light")
 L:add("tooltip[mw_realm_create;Saved Mineward / Luanti private servers]")
 local nav=cy+1.48; local nh=math.min(.58,(L.H-nav-.15)/#categories)
 for i,c in ipairs(categories) do
  L:button(.08,nav+(i-1)*nh,s-.16,nh-.035,"mw_cat_"..c[1],"      "..c[2],d.category==c[1] and "gray" or "dark","left")
  L:imgbutton(.21,nav+(i-1)*nh+.08,.38,.38,texture("i_"..c[3]),"mw_caticon_"..c[1])
 end
 L:box(s+.04,.78,L.W-s-.04,L.H-.78,"#434446ea")
 if d.category=="general" then
  L:label(x,1.16,"World name")
  L:field(x,1.42,w,.66,"mw_name","",d.name)
  L:box(x,2.26,w,.025,"#727272")
  L:label(x,2.62,"Game mode")
  for i,v in ipairs(modes) do L:choice(x+(i-1)*w/2,2.90,w/2-.025,.70,"mw_mode_"..i,v,i==d.mode) end
  L:text(x,3.68,w,.62,d.mode==1 and "Explore, build, craft and fight monsters." or "Build freely with unlimited resources.")
  L:box(x,4.38,w,.025,"#727272")
  L:label(x,4.77,"Difficulty")
  for i,v in ipairs(difficulties) do L:choice(x+(i-1)*w/4,5.03,w/4-.025,.73,"mw_diff_"..i,v,i==d.difficulty) end
  L:text(x,5.88,w,1.00,({"Hostile mobs normally do not spawn.","Hostile mobs deal less damage.","Hostile mobs deal standard damage.","Hostile mobs deal more damage."})[d.difficulty],"#dddddd")
  if d.world then L:button(x,L.H-.84,w,.64,"mw_delete","Delete world","red") end
 elseif d.category=="advanced" then
  L:label(x,1.23,"World generation")
  if d.world then L:text(x,1.59,w,1.25,"Seed and terrain generator are fixed for an existing world.")
  else
   L:field(x,1.86,w,.66,"mw_seed","Seed",d.seed)
   L:label(x,2.83,"World type")
   L:choice(x,3.1,w/2-.025,.65,"mw_normal","Normal",d.mapgen=="v7")
   L:choice(x+w/2,3.1,w/2-.025,.65,"mw_flat","Flat",d.mapgen=="flat")
   for i,k in ipairs({"caves","dungeons","decorations"}) do L:check(x,4+(i-1)*.77,"mw_flag_"..k,k:gsub("^%l",string.upper),d.flags[k]) end
  end
 elseif d.category=="multi" then
  L:label(x,1.24,"Multiplayer")
  L:check(x,1.95,"mw_host","Host on local network",d.host)
  L:field(x,2.82,w,.65,"mw_port","Port",d.port)
  L:text(x,3.72,w,1.75,"Players with a compatible Mineward / Luanti client can connect to your address. Your game is not announced publicly by default.")
 elseif d.category=="cheats" then
  L:label(x,1.25,"Game rules")
  for i,r in ipairs(rules) do L:check(x,1.95+(i-1)*.77,"mw_rule_"..i,r[2],d.rules[i]) end
 else
  L:label(x,1.25,"Resource packs")
  L:text(x,1.63,w,1.20,"Manage installed content and compatible texture packs. Bedrock .mcpack files are not supported.")
  if d.world then L:button(x,3.16,w,.70,"mw_mods","Manage world mods","gray")
  else L:text(x,3.16,w,.72,"Create the world to configure its mods.") end
  L:button(x,4.15,w,.70,"mw_content","Installed content","gray")
 end
 if d.error then L:text(x,L.H-.55,w,.40,d.error,"#ffcbca") end
 return L:finish()
end
local function show(parent,dlg) dlg:set_parent(parent); parent:hide(); dlg:show(); return true end
local function editor_handler(self,f)
 local d=self.data
 if f.mw_name~=nil then d.name=f.mw_name end
 if f.mw_seed~=nil then d.seed=f.mw_seed end
 if f.mw_port~=nil then d.port=f.mw_port end
 for _,c in ipairs(categories) do if f["mw_cat_"..c[1]] or f["mw_caticon_"..c[1]] then d.category=c[1]; return true end end
 for i=1,2 do if f["mw_mode_"..i] then d.mode=i; return true end end
 for i=1,4 do if f["mw_diff_"..i] then d.difficulty=i; return true end end
 for i=1,#rules do local v=f["mw_rule_"..i]; if v then d.rules[i]=core.is_yes(v); return true end end
 for k in pairs(d.flags) do local v=f["mw_flag_"..k]; if v then d.flags[k]=core.is_yes(v); return true end end
 if f.mw_host then d.host=core.is_yes(f.mw_host); return true end
 if f.mw_flat or f.mw_normal then d.mapgen=f.mw_flat and "flat" or "v7"; return true end
 if f.mw_back then self:delete(); return true end
 if f.mw_realm_create or f.mw_content then local p=self.parent; self:delete(); return p:set_tab(f.mw_realm_create and "realms" or "content") end
 if f.mw_delete and d.world then local p=self.parent;self:delete(); return show(p,create_delete_world_dlg(d.world.name,d.raw)) end
 if f.mw_mods and d.world then local p=self.parent;self:delete(); return show(p,create_configure_world_dlg(d.raw)) end
 if not f.mw_commit then return false end
 local name=d.name:match("^%s*(.-)%s*$"); if name=="" then name="My World" end
 if #name>100 or name:find("[%z\r\n]") then d.error="Invalid world name."; return true end
 local port=tonumber(d.port); if not port or port<1 or port>65535 or port%1~=0 then d.error="Invalid port."; return true end
 for _,v in ipairs(core.get_worlds()) do if v.name==name and (not d.world or v.path~=d.world.path) then d.error="A world with this name already exists."; return true end end
 local world=d.world
 if not world then
  local flags={}; for k,v in pairs(d.flags) do flags[#flags+1]=(v and "" or "no")..k end
  local err=core.create_world(name,"unreal",{fixed_map_seed=d.seed,mg_name=d.mapgen,mg_flags=table.concat(flags,",")})
  if err then d.error=err; return true end
  menudata.worldlist:refresh()
  for _,v in ipairs(menudata.worldlist:get_list()) do if v.name==name and v.gameid=="unreal" then world=v;break end end
  if not world then d.error="World created; reopen the list."; return true end
 end
 local s=settings(world)
 s:set("world_name",name); s:set_bool("creative_mode",d.mode==2);s:set_bool("enable_damage",d.mode==1)
 s:set("mcl_difficulty",difficulties[d.difficulty]:lower())
 s:set_bool("mineward_host",d.host);s:set("mineward_port",tostring(port));s:set_bool("server_announce",false)
 for i,r in ipairs(rules) do s:set_bool(r[1],d.rules[i]) end
 if not s:write() then d.error="Could not save world settings."; return true end
 menudata.worldlist:refresh();core.settings:set("menu_last_game","unreal")
 self:delete();return true
end
function M.editor(tv,w,raw)
 local d={world=w,raw=raw,name=w and w.name or "My World",category="general",mode=1,difficulty=3,seed="",mapgen="v7",flags={caves=true,dungeons=true,decorations=true},host=false,port="30000",rules={}}
 local s=w and settings(w)
 if s then
  d.mode=getbool(s,"creative_mode",false) and 2 or 1
  for i,v in ipairs(difficulties) do if s:get("mcl_difficulty")==v:lower() then d.difficulty=i end end
  d.host=getbool(s,"mineward_host",false);d.port=s:get("mineward_port") or d.port
 end
 for i,r in ipairs(rules) do d.rules[i]=r[3]; if s then d.rules[i]=getbool(s,r[1],r[3]) end end
 local dlg=dialog_create("mw_world_editor",draw_editor,editor_handler,nil);dlg.data=d;return show(tv,dlg)
end
function M.world_buttons(tv,f,data)
 if f.mw_create then return M.editor(tv) end
 if f.mw_scroll then local e=core.explode_scrollbar_event(f.mw_scroll);data.scroll=e.value or 0;return false end
 for k in pairs(f) do
  local i=tonumber(k:match("^mw_play_(%d+)$") or k:match("^mw_thumb_(%d+)$") or k:match("^mw_meta_(%d+)$"))
  if i then return launch(i) end
  i=tonumber(k:match("^mw_edit_(%d+)$") or k:match("^mw_editicon_(%d+)$"));if i then local w=menudata.worldlist:get_list()[i];if w then return M.editor(tv,w,menudata.worldlist:get_raw_index(i)) end end
 end
 return false
end
local function realm_formspec(tv,name,data)
 local L=M.shell(2,count_worlds()); local fav=serverlistmgr.get_favorites()
 L:text(.35,1.84,L.W-4.7,.72,"Saved private servers (Mineward / Luanti). Minecraft Realms hosting is not included.")
 L:button(L.W-3.70,1.84,3.45,.72,"mw_add_realm","Add Realm","green")
 local rows={}; for _,v in ipairs(fav) do rows[#rows+1]=E((v.name or v.address).."   "..v.address..":"..v.port) end
 L:add("tablecolumns[text]table["..L:rect(.29,2.75,L.W-.58,L.H-3.72)..";mw_realm_list;"..table.concat(rows,",")..";"..(data.selected or 0).."]")
 L:button(.29,L.H-.80,(L.W-.66)/2,.62,"mw_remove_realm","Remove","gray")
 L:button(L.W/2,L.H-.80,L.W/2-.29,.62,"mw_join_realm","Connect","green")
 return L:finish()
end
local function realm_buttons(tv,f,n,d)
 local fav=serverlistmgr.get_favorites()
 if f.mw_realm_list then d.selected=core.explode_table_event(f.mw_realm_list).row;return true end
 local v=fav[d.selected or 0]
 if f.mw_join_realm and v then core.settings:set("address",v.address);core.settings:set("remote_port",tostring(v.port));return tv:set_tab("online") end
 if f.mw_remove_realm and v then serverlistmgr.delete_favorite(v);d.selected=0;return true end
 if f.mw_add_realm then
  local dlg=dialog_create("mw_add_realm_dialog",function(a)
   local L=frame();backdrop(L);header(L,"ADD REALM","mw_cancel",false)
   local x=L.W*.20;local w=L.W*.60; L:box(x-.22,1.05,w+.44,5.8,"#434446")
   L:field(x,1.68,w,.65,"mw_rname","Name",a.name)
   L:field(x,2.86,w,.65,"mw_addr","Server address",a.addr)
   L:field(x,4.04,w,.65,"mw_rport","Port",a.port or "30000")
   L:button(x,5.20,w,.72,"mw_rsave","Save","green")
   if a.error then L:text(x,6,w,.50,a.error,"#ffcccc") end
   return L:finish()
  end,function(self,fields)
   if fields.mw_cancel then self:delete();return true end
   local a=self.data;a.name=fields.mw_rname or a.name;a.addr=fields.mw_addr or a.addr;a.port=fields.mw_rport or a.port
   if fields.mw_rsave then
    local port=tonumber(a.port);if not a.addr or a.addr=="" or a.addr:find("%s") or not port or port%1~=0 or port<1 or port>65535 then a.error="Enter a server address and valid port.";return true end
    serverlistmgr.add_favorite({name=a.name,address=a.addr,port=port});self:delete();return true
   end
   return false
  end,nil)
  return show(tv,dlg)
 end
 return false
end
M.realms_tab={name="realms",caption="Realms",cbf_formspec=realm_formspec,cbf_button_handler=realm_buttons}
return M
