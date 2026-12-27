-- SPDX-License-Identifier: MIT
-- Four short, server-authoritative cosmetic gestures using the existing
-- Mineclonia model's Arm_Left / Arm_Right bones. No privileges or gameplay
-- mechanics are altered; motion and interactions cancel the gesture.
local actions = {
	wave = function(t)
		return vector.new(-math.rad(28), 0, math.rad(114 + 22 * math.sin(t * 13))), vector.zero()
	end,
	clap = function(t)
		local inward = math.rad(18 + 28 * (0.5 + 0.5 * math.sin(t * 16)))
		return vector.new(math.rad(-82), inward, 0), vector.new(math.rad(-82), -inward, 0)
	end,
	point = function()
		return vector.new(math.rad(-92), 0, 0), vector.zero()
	end,
	cheer = function(t)
		local lift = math.rad(137 + 14 * math.sin(t * 9))
		return vector.new(-lift, 0, math.rad(12)), vector.new(-lift, 0, -math.rad(12))
	end,
}
local active = {}
local duration = 2.2
local interval = 0.10

local function clear(player)
	if player and player:is_valid() then
		player:set_bone_override("Arm_Right", nil)
		player:set_bone_override("Arm_Left", nil)
	end
	active[player] = nil
end

core.register_chatcommand("mw_emote", {
	description = "Perform a Mineward gesture",
	params = "<wave|clap|point|cheer>",
	privs = {},
	func = function(name, param)
		local player = core.get_player_by_name(name)
		local animation = actions[param]
		if not player or not animation then
			return false, "Choose wave, clap, point or cheer."
		end
		if player:get_hp() <= 0 or player:get_attach() then
			return false, "You cannot emote right now."
		end
		if active[player] then clear(player) end
		active[player] = {animation=animation,time=0,next_tick=0}
		return true
	end,
})

mcl_player.register_globalstep(function(player, dt)
	local state = active[player]
	if not state then return end
	local input = player:get_player_control()
	local velocity = player:get_velocity()
	if player:get_hp() <= 0 or player:get_attach() or input.up or input.down or
		input.left or input.right or input.jump or input.sneak or input.LMB or input.RMB or
		math.abs(velocity.y) > 0.8 or math.sqrt(velocity.x^2 + velocity.z^2) > 0.5 then
		clear(player)
		return
	end
	state.time = state.time + dt
	if state.time >= duration then
		clear(player)
		return
	end
	if state.time < state.next_tick then return end
	state.next_tick = state.time + interval
	local right, left = state.animation(state.time)
	local amount = math.min(1, state.time / 0.25, (duration - state.time) / 0.25)
	player:set_bone_override("Arm_Right", {rotation={
		vec=vector.multiply(right, amount), absolute=false, interpolation=interval}})
	player:set_bone_override("Arm_Left", {rotation={
		vec=vector.multiply(left, amount), absolute=false, interpolation=interval}})
end)

core.register_on_leaveplayer(function(player) active[player] = nil end)
