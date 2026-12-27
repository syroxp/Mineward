-- Offline capture only, never bundled as a game mod
local last
core.register_on_joinplayer(function(p)
 core.after(1, function()
  core.log("action","CAM start "..core.pos_to_string(p:get_pos()))
  p:set_physics_override({gravity=0,speed=0,jump=0})
  p:set_armor_groups({immortal=1})
  p:set_fov(90/math.sqrt(1.6), false, 0)
  p:set_clouds({speed={x=0,z=0},density=0.32, height=98, thickness=5})
  local function update()
   if not p:is_player() then return end
   local f=io.open(core.get_worldpath().."/position","r")
   local line=f and f:read()
   if f then f:close() end
   if line and line~=last then
    last=line
    local a=line:split(' ')
    core.set_timeofday(tonumber(a[6]) or 0.31)
    p:set_pos(vector.new(tonumber(a[1]),tonumber(a[2]),tonumber(a[3])))
    p:add_velocity(vector.multiply(p:get_velocity(),-1))
    p:set_look_horizontal(-math.rad(tonumber(a[4])))
    p:set_look_vertical(math.rad(tonumber(a[5])))
    core.log("action","CAM move "..line)
   end
   core.after(0.25,update)
  end
  update()
 end)
end)
