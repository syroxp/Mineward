-- GPL-3.0-or-later. Dedicated temporary world, V7, seed 41721.
local targets = {
	{dim="nether", y=30, node="mcl_nether:netherrack"},
	{dim="end", y=60, node="mcl_end:end_stone"},
}
local function inspect(i)
	local target = targets[i]
	if not target then
		core.log("action", "DIMENSION_TEST PASS")
		core.request_shutdown("Test complete",false,0)
		return
	end
	local y=mcl_worlds.layer_to_y(target.y, target.dim)
	local a,b=vector.new(-12,y-7,-12),vector.new(12,y+7,12)
	core.emerge_area(a,b,function(_,result,left)
		assert(result~=core.EMERGE_CANCELLED and result~=core.EMERGE_ERRORED)
		if left~=0 then return end
		local nodes=core.find_nodes_in_area(a,b,{target.node})
		assert(#nodes>0,"Expected "..target.node)
		assert(mcl_worlds.pos_to_dimension(nodes[1])==target.dim)
		core.log("action","DIMENSION_TEST "..target.dim.." "..target.node.." count="..#nodes)
		core.after(0,inspect,i+1)
	end)
end
core.after(0,inspect,1)
