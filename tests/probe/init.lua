-- GPL-3.0-or-later. Only use with the disposable worlds created by verify.py.
local store = core.get_mod_storage()
local function record(msg)
	core.log("action", "UNREAL_TEST " .. msg)
end
local steps = {}
core.register_globalstep(function(dt) steps[#steps+1] = dt end)
core.register_on_joinplayer(function(p)
	local name = p:get_player_name()
	local phase = store:get_string("phase") == "" and "write" or "read"
	local creative = core.is_creative_enabled(name)
	record("join " .. name .. " phase=" .. phase .. " creative=" .. tostring(creative))
	p:set_armor_groups({immortal=1})
	local function check_inventory()
		-- The custom generator temporarily parks new players at the map limit.
		-- Never request a block relative to that placeholder.
		if mcl_biome_dispatch.in_limbo(p) or mcl_biome_dispatch.is_limbo_pos(vector.round(p:get_pos())) then
			return core.after(0.5,check_inventory)
		end
		record("spawn=" .. core.pos_to_string(p:get_pos()))
		local inv = p:get_inventory()
		assert(inv:get_size("main")==36 and inv:get_width("main")==9)
		assert(inv:get_size("craft")==9 and inv:get_size("offhand")==1)
		local fs = p:get_inventory_formspec()
		assert(fs:find("current_player;main",1,true))
		assert(fs:find(creative and "creative" or "craftpreview",1,true))
		local out = core.get_craft_result({method="normal",width=2,
			items={"mcl_core:dirt","mcl_core:gravel","mcl_core:gravel","mcl_core:dirt"}})
		assert(out.item:to_string()=="mcl_core:coarse_dirt 4")
		assert(core.registered_entities["mobs_mc:pig"])
		assert(core.registered_entities["mobs_mc:villager"])
		for _,dim in ipairs({"overworld","nether","end"}) do
			local y = mcl_worlds.layer_to_y(50,dim)
			assert(mcl_worlds.pos_to_dimension(vector.new(0,y,0)) == dim)
		end
		record("pig + villager registered; dimension coordinates OK")
		record("inventory=36 craft=" .. out.item:to_string() .. " formspec=" .. #fs)
		local pos
		if phase == "write" then
			pos = vector.offset(vector.round(p:get_pos()),3,1,0)
			store:set_string("pos",core.pos_to_string(pos))
		else
			pos = core.string_to_pos(store:get_string("pos"))
		end
		core.emerge_area(pos, pos, function(_, action, remaining)
			assert(action~=core.EMERGE_CANCELLED and action~=core.EMERGE_ERRORED)
			if remaining>0 then return end
			if phase=="write" then
				core.set_node(pos,{name="mcl_core:stonebrick"})
				inv:set_stack("main",35,out.item)
				store:set_string("phase","read")
			end
			assert(core.get_node(pos).name=="mcl_core:stonebrick")
			assert(inv:get_stack("main",35):to_string()==out.item:to_string())
			record(phase .. " OK block=" .. core.pos_to_string(pos) .. " slot35=" .. out.item:to_string())
		end)
	end
	core.after(3,check_inventory)
	core.after(6,function() steps={} end)
	core.after(16,function()
		table.sort(steps)
		record(("steps=%d median_ms=%.2f p95_ms=%.2f"):format(#steps,
			steps[math.ceil(#steps/2)]*1000,steps[math.ceil(#steps*.95)]*1000))
	end)
end)
