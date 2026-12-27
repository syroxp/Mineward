-- Run with texlua tests/mw_bedrock_layout.lua from the Unreal source root.
local sizes={{1600,720},{1280,720},{800,450},{2048,1536},{1920,1080}}
local screen=sizes[1]
local world_list={}
local store={}
local globals={}
local function setting(t)
 return {get=function(_,k)return t[k]end,set=function(_,k,v)t[k]=v end,set_bool=function(_,k,v)t[k]=tostring(v)end,get_bool=function(_,k)return t[k]==true or t[k]=="true" end,remove=function(_,k)t[k]=nil end,write=function()return true end}
end
DIR_DELIM="/"; defaulttexturedir="engine/textures/base/pack/"
function Settings(p)store[p]=store[p] or {};return setting(store[p])end
core={settings=setting(globals),formspec_escape=function(s)return (tostring(s):gsub("([\\%[%];,])","\\%1"))end,hypertext_escape=function(s)return s end,
 is_yes=function(v)return v=="true" or v==true end,
 get_window_info=function()return {max_formspec_size={x=screen[1]/100,y=screen[2]/100}}end,
 get_worlds=function()return world_list end,
 create_world=function(name,gameid,settings)world_list[#world_list+1]={name=name,path="/tmp/testworld-"..#world_list,gameid=gameid};globals.created=settings end,
 start=function()globals.started=true end,
 explode_scrollbar_event=function()return {value=2}end}
gamedata={};menudata={worldlist={get_list=function()return world_list end,get_raw_index=function(_,i)return i end,refresh=function()end}}
function menu_worldmt_legacy()end
function fgettext(s)return s end
function common_update_cached_supp_proto()end
function is_server_protocol_compat(a,b)return not a or not b or (a<=48 and b>=48) end
function is_server_protocol_compat_or_error(a,b)return is_server_protocol_compat(a,b) end
function table.indexof(t,v)for i,x in ipairs(t or {}) do if x==v then return i end end;return -1 end
function core.explode_table_event(s)local t,r=s:match("([^:]+):(%d+)");return {type=t,row=tonumber(r)} end
function core.get_table_index()return globals.selected_table_row end

local dlg
function dialog_create(n,render,handler)
 dlg={data={},render=render,handler=handler,set_parent=function(self,p)self.parent=p end,show=function()end,delete=function()end};return dlg
end
local tv={hide=function()end,set_tab=function(self,t)self.tab=t;return true end}
local M=dofile("engine/builtin/mainmenu/mw_bedrock.lua");mw_bedrock=M
local function geometry(fs)
 local ww,hh=fs:match("size%[([%d.]+),([%d.]+)%]");ww,hh=tonumber(ww),tonumber(hh)
 assert(ww and hh)
 local in_scroll=false
 for kind,body in fs:gmatch("([_%a]+)%[([^%]]*)%]") do
  if kind=="scroll_container_end" then in_scroll=false end
  local x,y,w,h=body:match("^([%d.]+),([%d.]+);([%d.]+),([%d.]+);")
  if x and (kind=="box" or kind=="button" or kind=="image" or kind=="field" or kind=="pwdfield" or kind=="hypertext" or kind=="table" or kind=="scrollbar" or kind=="scroll_container") and not in_scroll then
   x,y,w,h=tonumber(x),tonumber(y),tonumber(w),tonumber(h)
   assert(x>=0 and y>=0 and w>0 and h>0 and x+w<=ww+.002 and y+h<=hh+.002,kind.." "..body.." size "..ww..","..hh)
  end
  if kind=="scroll_container" then in_scroll=true end
 end
end
for _,s in ipairs(sizes) do
 screen=s
 geometry(M.worlds(tv,{}))
 M.editor(tv);geometry(dlg.render(dlg.data))
 for _,cat in ipairs({"advanced","multi","cheats","packs","general"}) do
  assert(dlg.handler(dlg,{["mw_cat_"..cat]=true}));geometry(dlg.render(dlg.data))
 end
end
local function assert_skin(fs,id,selected)
 local skin=selected and "selected" or "light"
 local function check(selector,variant)
  for selectors,body in fs:gmatch("style%[([^;]+);([^%]]+)%]") do
   for actual in selectors:gmatch("[^,]+") do
    if actual==id..selector then
     assert(body:find("mw_"..variant..".png",1,true),id..selector.." expected "..variant)
     return
    end
   end
  end
  error("Missing style for "..id..selector)
 end
 check("",skin)
 check(":hovered",selected and "selected_hover" or "light")
 check(":focused",selected and "selected_hover" or "light")
 for _,v in ipairs({":pressed",":pressed+hovered",":pressed+focused",":pressed+hovered+focused"}) do check(v,skin.."_pressed") end
end
assert(dlg.handler(dlg,{mw_name="My Test",mw_mode_2=true}))
local fs=dlg.render(dlg.data)
assert_skin(fs,"mw_mode_2",true)
assert_skin(fs,"mw_mode_1",false)
assert(dlg.handler(dlg,{mw_diff_1=true}))
fs=dlg.render(dlg.data)
assert_skin(fs,"mw_mode_2",true)
assert_skin(fs,"mw_diff_1",true)
assert_skin(fs,"mw_diff_3",false)
assert(dlg.handler(dlg,{mw_cat_advanced=true}))
assert(dlg.handler(dlg,{mw_flat=true}));assert_skin(dlg.render(dlg.data),"mw_flat",true)
assert(dlg.handler(dlg,{mw_normal=true}));assert_skin(dlg.render(dlg.data),"mw_normal",true)
assert(dlg.handler(dlg,{mw_cat_general=true}))
fs=dlg.render(dlg.data);assert_skin(fs,"mw_diff_1",true);assert_skin(fs,"mw_mode_2",true)
assert(dlg.handler(dlg,{mw_diff_4=true}))
assert_skin(dlg.render(dlg.data),"mw_diff_4",true)
assert(dlg.handler(dlg,{mw_rule_2="false"}))
assert(dlg.handler(dlg,{mw_commit=true}))
assert(#world_list==1 and world_list[1].name=="My Test")
local s=Settings(world_list[1].path.."/world.mt")
assert(s:get("creative_mode")=="true" and s:get("mcl_difficulty")=="hard")
assert(s:get("mcl_mobs_spawn")=="false" and globals.created.mg_name=="v7")
M.editor(tv,world_list[1],1);assert(dlg.data.rules[2]==false)
assert(dlg.handler(dlg,{mw_mode_1=true}));assert(dlg.handler(dlg,{mw_commit=true}));assert(s:get("creative_mode")=="false")
assert(M.launch(1) and globals.started and gamedata.selected_world==1 and gamedata.singleplayer)
for i=2,12 do world_list[i]={name="World "..i,path="/tmp/testworld-"..i,gameid="unreal"} end
local fav={{name="Test Realm",address="localhost",port=30000}}
serverlistmgr={get_favorites=function()return fav end}
for _,size in ipairs(sizes) do
 screen=size;geometry(M.worlds(tv,{}));geometry(M.realms_tab.cbf_formspec(tv,"realms",{}))
end
assert(M.realms_tab.cbf_button_handler(tv,{mw_join_realm=true},"realms",{selected=1}))
assert(tv.tab=="online" and globals.address=="localhost")
-- Native table row selection, real directory metadata, missing and stale stats.
local A={name="Public fixture",address="public.invalid",port=30000,clients=0,clients_max=20,ping=.0427,gameid="unreal",proto_min=47,proto_max=48}
local B={name="Busy fixture",address="busy.invalid",port=30001,clients=17,clients_max=50,ping=.139,gameid="mineclonia"}
local C={name="Old fixture",address="old.invalid",port=30000,clients=2,clients_max=10,ping=.081,proto_min=1,proto_max=2}
serverlistmgr.servers={A,B,C}
serverlistmgr.list_status="ready"
serverlistmgr.sync=function()globals.refresh=true end
function serverlistmgr.add_favorite(v)fav[#fav+1]=v end
function serverlistmgr.delete_favorite(v)for i,f in ipairs(fav)do if v.address==f.address and v.port==f.port then table.remove(fav,i);return end end end
local online=dofile("engine/builtin/mainmenu/tab_online.lua")
local data={}
for _,size in ipairs(sizes) do
 screen=size
 local rendered=online.cbf_formspec(tv,"online",data)
 geometry(rendered)
 assert(rendered:find("0/20,43 ms,Public fixture",1,true))
 assert(rendered:find("17/50,139 ms,Busy fixture",1,true))
 assert(rendered:find("—,—,* Test Realm",1,true))
 assert(rendered:find("#a6a6a6,2/10,81 ms,Old fixture",1,true))
 assert(rendered:find("Ping measured by server directory",1,true))
end
assert(not online.cbf_button_handler(tv,{servers="DCL:1"},"online",data))
assert(online.cbf_button_handler(tv,{servers="CHG:3"},"online",data))
local rendered=online.cbf_formspec(tv,"online",data)
assert(rendered:find("Players: 0/20    Ping: 43 ms",1,true))
assert(globals.address=="public.invalid")
assert(online.cbf_button_handler(tv,{unreal_only=true},"online",data))
rendered=online.cbf_formspec(tv,"online",data)
assert_skin(rendered,"unreal_only",true)
assert(not rendered:find("17/50,139 ms,Busy fixture",1,true))
serverlistmgr.servers={{name="Next fixture",address="public.invalid",port=30000,clients=4,clients_max=20,ping=.01,gameid="unreal"}}
rendered=online.cbf_formspec(tv,"online",data)
assert(rendered:find("4/20,10 ms,Next fixture",1,true))
serverlistmgr.list_status="unavailable"
rendered=online.cbf_formspec(tv,"online",data)
assert(rendered:find("—,—,Next fixture",1,true) and not rendered:find("4/20",1,true))
assert(online.cbf_button_handler(tv,{btn_mp_refresh=true},"online",data) and globals.refresh)
local p,q=online.server_stats({clients=3,clients_max=0,ping=-1},true)
assert(p=="3" and q=="—")
p,q=online.server_stats({clients=0/0,clients_max=math.huge,ping=math.huge},true)
assert(p=="—" and q=="—")
screen=sizes[1]
if arg[1] then
 local f=assert(io.open(arg[1],"w"));f:write(M.worlds(tv,{}));f:close()
 M.editor(tv);f=assert(io.open(arg[1]..".create","w"));f:write(dlg.render(dlg.data));f:close()
end
print("PASS: 5 landscape aspect ratios, 5 create categories, persistent selection in all touch states, 12 world rows, create/edit settings, launch, Realm navigation, public server stats/filter/refresh/selection and stale metadata")
