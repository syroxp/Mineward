-- Run from Unreal/ using Lua 5.1 / LuaJIT.
local base = "engine/games/unreal/mods/PLAYER/"
local files = {
  "mcl_player/animations.lua", "mcl_player/init.lua", "mcl_player/mw_emotes.lua",
  "mcl_serverplayer/player.lua", "mcl_skins/edit_skin.lua"
}
for _, path in ipairs(files) do assert(loadfile(base..path), path) end
local vector_mt = {}
local function vec(x,y,z) return setmetatable({x=x,y=y,z=z},vector_mt) end
vector = {new=vec,zero=function()return vec(0,0,0)end,
  multiply=function(v,x)return vec(v.x*x,v.y*x,v.z*x)end}
local tick,leave,command
core = {
  register_on_respawnplayer=function()end,
  register_chatcommand=function(_,def)command=def.func end,
  register_on_leaveplayer=function(fn)leave=fn end,
}
mcl_player = {players={},register_globalstep=function(fn)tick=fn end,
  register_globalstep_slow=function()end}
dofile(base.."mcl_player/animations.lua")
assert(mcl_player.locomotion_frame_speed(vec(4.3,0,0),30,false,false) == 30)
assert(mcl_player.locomotion_frame_speed(vec(0,10,4.3),30,false,false) == 30)
assert(mcl_player.locomotion_frame_speed(vec(500,0,0),30,false,false) < 47)
assert(mcl_player.locomotion_frame_speed(vec(0,0,0),30,false,false) >= 13)
local player = { bones={},starts=0,speed_changes=0,hp=20,ctl={},v=vector.zero() }
function player:set_animation(_,rate,blend)
  self.starts=self.starts+1; self.rate=rate; self.blend=blend
end
function player:set_animation_frame_speed(rate) self.rate=rate; self.speed_changes=self.speed_changes+1 end
mcl_player.players[player]={model="fixture",animation="",textures={}}
mcl_player.player_register_model("fixture",{animation_speed=30,animations={stand={x=0,y=79},walk={x=168,y=187}}})
mcl_player.player_set_animation(player,"walk",24)
mcl_player.player_set_animation(player,"walk",24.5)
mcl_player.player_set_animation(player,"walk",30)
assert(player.starts==1 and player.speed_changes==1 and player.rate==30 and player.blend==0.14)
mcl_player.player_set_animation(player,"stand")
assert(player.starts==2)
function player:get_hp() return self.hp end
function player:get_attach() return nil end
function player:get_velocity() return self.v end
function player:get_player_control() return self.ctl end
function player:is_valid() return true end
function player:set_bone_override(bone,value) self.bones[bone]=value end
core.get_player_by_name=function(name)return name=="test" and player or nil end
dofile(base.."mcl_player/mw_emotes.lua")
assert(not command("test","nonsense"))
for _,name in ipairs({"wave","clap","point","cheer"}) do
  assert(command("test",name))
  tick(player,.15)
  local r=assert(player.bones.Arm_Right.rotation)
  assert(not r.absolute and r.interpolation==0.1)
  assert(math.abs(r.vec.x)+math.abs(r.vec.z)+math.abs(r.vec.y)>0)
  tick(player,2.1)
  assert(not player.bones.Arm_Right and not player.bones.Arm_Left)
end
assert(command("test","wave")); tick(player,.2); player.ctl.up=true; tick(player,.1)
assert(not player.bones.Arm_Right and not player.bones.Arm_Left)
player.ctl.up=false; player.hp=0; assert(not command("test","clap")); player.hp=20
leave(player)

-- Exercise actual mcl_skins registration and join behavior with test doubles.
local joined; local fields_handler; local selection
local path=base.."mcl_skins"
local store={}
table.copy=function(t)local c={}for k,v in pairs(t)do c[k]=v end return c end
core={
  get_translator=function()return function(s)return s end end,
  colorspec_to_colorstring=function()return "#123456" end,
  get_modpath=function()return path end,get_current_modname=function()return "mcl_skins" end,
  parse_json=function()return {
    {type="base",texture="base.png",steve=true,alex=true},
    {type="top",texture="top.png",steve=true,alex=true},
  }end,
  register_chatcommand=function()end,
  serialize=function(t)store["saved"]=table.copy(t);return "saved" end,
  deserialize=function(s)return store[s] and table.copy(store[s]) end,
  register_on_joinplayer=function(fn)joined=fn end,
  register_on_leaveplayer=function()end,
  register_on_player_receive_fields=function(fn)fields_handler=fn end,
  show_formspec=function(_,name,fs)selection=fs end,
  log=function()end,
}
mcl_player={register_player_settings_button=function()end,
 player_set_skin=function(p,texture)p.selected_skin=texture end,
 player_set_model=function(p,mesh)p.selected_mesh=mesh end}
dofile(path.."/edit_skin.lua")
local function testplayer(saved)
  local m={skin=saved or ""}
  local p={}
  function p:get_player_name()return "test" end
  function p:get_meta()return {
    get_string=function(_,key)return key=="mcl_skins:skin" and m.skin or "" end,
    set_string=function(_,key,val)if key=="mcl_skins:skin" then m.skin=val end end,
  }end
  return p
end
local new=testplayer()
joined(new)
assert(new.selected_skin=="mw_explorer_legacy.png",new.selected_skin)
assert(new.selected_mesh=="mcl_armor_character.b3d")
mcl_skins.show_formspec(new)
assert(selection:find("mw_explorer_legacy.png",1,true))
assert(selection:find("Dressing Room",1,true))
assert(selection:find("mw_skin_done",1,true))
assert(fields_handler(new,"mcl_skins:skins",{quit="true"}))
store.old={base="base.png",slim_arms=true,top="top.png"}
local old=testplayer("old")
joined(old)
assert(old.selected_skin~="mw_explorer_legacy.png")
assert(old.selected_mesh=="mcl_armor_character_female.b3d")
print("PASS: 5 Lua source syntax checks, velocity-aware animation without restarts, four bounded gestures and cancellation, new default skin and existing saved skin persistence.")
