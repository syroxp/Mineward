-- Modified for Unreal 0.1, 2026-12-26. See LICENCIAS.md.
-- Luanti
-- Copyright (C) 2014 sapier
-- SPDX-License-Identifier: LGPL-2.1-or-later

local function valid_endpoint(server)
 return type(server)=="table" and type(server.address)=="string" and server.address~="" and
  type(server.port)=="number" and server.port>=1 and server.port<=65535 and server.port%1==0
end

-- The official public directory measures server RTT, in seconds, and
-- receives announced player counts. These are not this phone's direct RTT.
local function finite_nonnegative(n)
 return type(n)=="number" and n>=0 and n<math.huge
end

local function server_stats(server, fresh)
 if not server or not fresh then return "—","—" end
 local clients,max=server.clients,server.clients_max
 local players="—"
 if finite_nonnegative(clients) and clients%1==0 and clients<1000000 then
  players=("%d"):format(clients)
  if finite_nonnegative(max) and max%1==0 and max>0 and max<1000000 then
   players=players.."/"..("%d"):format(max)
  end
 end
 local ping=server.ping
 return players,(finite_nonnegative(ping) and ping<=60) and ("%d ms"):format(math.floor(ping*1000+.5)) or "—"
end

local function server_name(server)
 local name=server.name
 if type(name)~="string" or name=="" then name=server.address or "Unknown server" end
 return name:gsub("[%c]"," ")
end

local search_server_list

local function get_sorted_servers()
	local servers = {
		fav = {},
		public = {},
		incompatible = {}
	}

	local favs = serverlistmgr.get_favorites()
	local taken_favs = {}
	local result = menudata.search_result or serverlistmgr.servers or {}
	for _, server in ipairs(result) do
        if valid_endpoint(server) then
		server.is_favorite = false
		for index, fav in ipairs(favs) do
			if server.address == fav.address and server.port == fav.port then
				taken_favs[index] = true
				server.is_favorite = true
				break
			end
		end
		server.is_compatible = is_server_protocol_compat(server.proto_min, server.proto_max)
		if server.is_favorite then
			table.insert(servers.fav, server)
		elseif server.is_compatible then
			table.insert(servers.public, server)
		else
			table.insert(servers.incompatible, server)
		end
        end
	end

	if not menudata.search_result then
		for index, fav in ipairs(favs) do
			if not taken_favs[index] and valid_endpoint(fav) then
                fav.is_favorite=true
				table.insert(servers.fav, fav)
			end
		end
	end

	return servers
end

local function is_selected_fav(server)
	local address = core.settings:get("address")
	local port = tonumber(core.settings:get("remote_port"))

	for _, fav in ipairs(serverlistmgr.get_favorites()) do
		if address == fav.address and port == fav.port then
			return true
		end
	end
	return false
end

-- Persists the selected server in the "address" and "remote_port" settings

local function set_selected_server(server)
	if server == nil then -- reset selection
		core.settings:remove("address")
		core.settings:remove("remote_port")
		return
	end
	local address = server.address
	local port    = server.port
	gamedata.serverdescription = server.description

	if address and port then
		core.settings:set("address", address)
		core.settings:set("remote_port", tostring(port))
	end
end

local function find_selected_server()
	local address = core.settings:get("address")
	local port = tonumber(core.settings:get("remote_port"))
	for _, server in ipairs(serverlistmgr.servers or {}) do
		if valid_endpoint(server) and server.address == address and server.port == port then
			return server
		end
	end
	for _, server in ipairs(serverlistmgr.get_favorites()) do
		if valid_endpoint(server) and server.address == address and server.port == port then
			return server
		end
	end
end

local function get_formspec(tabview,name,tabdata)
 common_update_cached_supp_proto()
 tabdata.search_for=tabdata.search_for or ""
 -- Reapply the filter to fresh directory results, not a stale snapshot.
 if tabdata.filter_source ~= serverlistmgr.servers then
  tabdata.filter_source = serverlistmgr.servers
  if tabdata.search_for:find("%S") then search_server_list(tabdata.search_for,tabdata) else menudata.search_result=nil end
 end
 local L=mw_bedrock.shell(3,mw_bedrock.count_worlds())
 local x=.28; local lw=L.W*.60-.38; local rx=x+lw+.18; local rw=L.W-rx-.28
 local y=1.86
 L:field(x,y,lw-2.94,.69,"te_search","",tabdata.search_for)
 L:add("field_enter_after_edit[te_search;true]")
 L:button(x+lw-2.86,y,.92,.69,"btn_mp_search","Find","gray")
 L:button(x+lw-1.90,y,.58,.69,"btn_mp_clear","X","gray")
 L:button(x+lw-1.28,y,1.28,.69,"btn_mp_refresh","Refresh","gray")
 L:add("tooltip[btn_mp_refresh;Refresh public server directory]")
 local status=serverlistmgr.list_status
 local fresh=status=="ready" or status=="refreshing"
 local servers=get_sorted_servers()
 local selected=find_selected_server()
 local selected_row=0
 local rows={"#e2e2e2","Players","Ping","Server"}
 tabdata.lookup={}
 local row=1
 for _,key in ipairs({"fav","public","incompatible"}) do
  for _,v in ipairs(servers[key]) do
   local players,ping=server_stats(v,fresh)
   local color=key=="incompatible" and "#a6a6a6" or "#ffffff"
   local n=server_name(v)
   if v.is_favorite then n="* "..n end
   rows[#rows+1]=color
   rows[#rows+1]=players
   rows[#rows+1]=ping
   rows[#rows+1]=core.formspec_escape(n)
   row=row+1; tabdata.lookup[row]=v
   if selected and v.address==selected.address and v.port==selected.port then selected_row=row end
  end
 end
 L:add("tableoptions[background=#343537;border=true;highlight=#286115;highlight_text=#ffffff]")
 -- Place metrics first so a very long server name cannot push them outside
 -- the viewport. Native table scrolling is efficient for long server lists.
 L:add("tablecolumns[color,span=3;text,align=right,padding=0.3,width=5;text,align=right,padding=0.8,width=6;text,padding=1]"..
  "table["..L:rect(x,2.72,lw,L.H-4.1)..";servers;"..table.concat(rows,",")..";"..selected_row.."]")
 if row==1 then
  local message=status=="loading" and "Loading servers..." or status=="disabled" and "Public server list is disabled." or
   status=="unavailable" and "Server directory unavailable. Tap refresh." or "No servers found."
  L:text(x+.15,3.5,lw-.30,1.05,message,"#dddddd","center")
 end
 local footer=({loading="Loading server directory...",refreshing="Refreshing directory...",disabled="Public directory disabled",
  unavailable="Directory unavailable",ready="Ping measured by server directory"})[status] or "Ping measured by server directory"
 L:text(x,L.H-1.31,lw,.35,footer,"#b9b9b9")
 L:choice(x,L.H-.84,lw/2-.035,.66,"unreal_only","Mineward",tabdata.search_for=="game:unreal")
 L:choice(x+lw/2,L.H-.84,lw/2,.66,"mineclonia_only","Mineclonia",tabdata.search_for=="game:mineclonia")

 L:box(rx,1.84,rw,L.H-2.02,"#444547")
 L:box(rx,1.84,rw,.045,"#67686b")
 local px=rx+.18;local pw=rw-.36
 local players,ping=server_stats(selected,fresh)
 local title=selected and server_name(selected) or "Connect to a server"
 L:text(px,1.96,pw,.54,title,"#ffffff")
 L:text(px,2.51,pw,.38,"Players: "..players.."    Ping: "..ping,"#d9d9d9")
 if selected and players=="—" and ping=="—" then
  L:text(px,2.90,pw,.34,"Live status unknown","#c6c6c6")
 elseif selected then
  L:text(px,2.90,pw,.34,selected.proto_min and selected.proto_max and not is_server_protocol_compat(selected.proto_min,selected.proto_max)
   and "Incompatible protocol" or "Reported by public directory","#b9b9b9")
 end
 L:box(px,3.30,pw,.025,"#707071")
 L:label(px,3.57,"Server address / Port")
 L:field(px,3.86,pw*.70,.67,"te_address","",core.settings:get("address") or "")
 L:field(px+pw*.72,3.86,pw*.28,.67,"te_port","",core.settings:get("remote_port") or "30000")
 L:label(px,4.77,"Player name")
 L:field(px,5.04,pw,.67,"te_name","",core.settings:get("name") or "")
 L:label(px,5.97,"Password")
 L:add("pwdfield["..L:rect(px,6.24,pw,.67)..";te_pwd;]")
 L:button(px,L.H-1.57,pw,.65,"btn_mp_login","Connect","green")
 if core.settings:get_bool("enable_split_login_register") then
  L:button(px,L.H-.85,pw,.65,"btn_mp_register","Register","light")
 else
  L:button(px,L.H-.85,pw,.65,selected and is_selected_fav(selected) and "btn_delete_favorite" or "btn_add_favorite",
   selected and is_selected_fav(selected) and "Remove favorite" or "Save server","light")
 end
 return L:finish()
end
local function parse_search_input(input)
	if not input:find("%S") then
		return -- Return nil if nothing to search for
	end

	-- Search is not case sensitive
	input = input:lower()

	local query = {keywords = {}, mods = {}, players = {}}

	-- Process quotation enclosed parts
	input = input:gsub('(%S?)"([^"]*)"(%S?)', function(before, match, after)
		if before == "" and after == "" then -- Also have be separated by spaces
			table.insert(query.keywords, match)
			return " "
		end
		return before..'"'..match..'"'..after
	end)

	-- Separate by space characters and handle special prefixes
	-- (words with special prefixes need an exact match and none of them can contain spaces)
	for word in input:gmatch("%S+") do
		local mod = word:match("^mod:(.*)")
		table.insert(query.mods, mod)
		local player = word:match("^player:(.*)")
		table.insert(query.players, player)
		local game = word:match("^game:(.*)")
		query.game = query.game or game
		if not (mod or player or game) then
			table.insert(query.keywords, word)
		end
	end

	return query
end

-- Prepares the server to be used for searching
local function uncapitalize_server(server)
	local function table_lower(t)
		local r = {}
		for i, s in ipairs(t or {}) do
			r[i] = s:lower()
		end
		return r
	end

	return {
		name = (server.name or ""):lower(),
		description = (server.description or ""):lower(),
		gameid = (server.gameid or ""):lower(),
		mods = table_lower(server.mods),
		clients_list = table_lower(server.clients_list),
	}
end

-- Returns false if the query does not match
-- otherwise returns a number to adjust the sorting priority
local function matches_query(server, query)
	-- Search is not case sensitive
	server = uncapitalize_server(server)

	-- Check if mods found
	for _, mod in ipairs(query.mods) do
		if table.indexof(server.mods, mod) < 0 then
			return false
		end
	end

	-- Check if players found
	for _, player in ipairs(query.players) do
		if table.indexof(server.clients_list, player) < 0 then
			return false
		end
	end

	-- Check if game matches
	if query.game and query.game ~= server.gameid then
		return false
	end

	-- Check if keyword found
	local name_matches = true
	local description_matches = true
	for _, keyword in ipairs(query.keywords) do
		name_matches = name_matches and server.name:find(keyword, 1, true)
		description_matches = description_matches and server.description:find(keyword, 1, true)
	end

	return name_matches and 50 or description_matches and 0
end

search_server_list = function(input, tabdata)
	menudata.search_result = nil
	if not serverlistmgr.servers or #serverlistmgr.servers == 0 then
		return
	end


	tabdata.pre_search_selection = tabdata.pre_search_selection or find_selected_server()

	-- setup the search query
	local query = parse_search_input(input)
	if not query then
		return
	end

	menudata.search_result = {}

	-- Search the serverlist
	local search_result = {}
	for i, server in ipairs(serverlistmgr.servers) do
		local match = valid_endpoint(server) and matches_query(server, query)
		if match then
			server.points = #serverlistmgr.servers - i + match
			table.insert(search_result, server)
		end
	end

	if #search_result == 0 then
		return
	end

	local current_server = find_selected_server()

	table.sort(search_result, function(a, b)
		return a.points > b.points
	end)
	menudata.search_result = search_result

	-- Keep current selection if it's in search results
	if current_server then
	    for _, server in ipairs(search_result) do
			if server.address == current_server.address and
					server.port == current_server.port then
				return
			end
		end
	end

	-- Find first compatible server (favorite or public)
	for _, server in ipairs(search_result) do
		if is_server_protocol_compat(server.proto_min, server.proto_max) then
			set_selected_server(server)
			return
		end
	end
	-- If no compatible server found, clear selection
	set_selected_server(nil)
end

local function main_button_handler(tabview, fields, name, tabdata)
	if fields.te_name then
		gamedata.playername = fields.te_name
		core.settings:set("name", fields.te_name)
	end

	if fields.servers then
		local event = core.explode_table_event(fields.servers)
		local server = tabdata.lookup[event.row]

		if server then
			if event.type == "DCL" then
				if not is_server_protocol_compat_or_error(
							server.proto_min, server.proto_max) then
					return true
				end

				gamedata.address    = server.address
				gamedata.port       = server.port
				gamedata.playername = fields.te_name
				gamedata.selected_world = 0
			gamedata.singleplayer = false

				if fields.te_pwd then
					gamedata.password = fields.te_pwd
				end

				gamedata.servername        = server.name
				gamedata.serverdescription = server.description

				if gamedata.address and gamedata.port then
					set_selected_server(server)
					core.start()
				end
				return true
			end
			if event.type == "CHG" then
				set_selected_server(server)
				tabdata.pre_search_selection = nil
				return true
			end
		end
	end

	if fields.btn_add_favorite then
		local selected=find_selected_server()
        local port=tonumber(fields.te_port)
        if fields.te_address and fields.te_address~="" and not fields.te_address:find("%s") and port and port>=1 and port<=65535 and port%1==0 then
         if not selected or fields.te_address~=selected.address or port~=selected.port then
          selected={address=fields.te_address,port=port}
         end
         serverlistmgr.add_favorite(selected)
         set_selected_server(selected)
        end
		return true
	end

	if fields.btn_delete_favorite then
		local selected=find_selected_server()
        if not selected or not is_selected_fav(selected) then return false end
        serverlistmgr.delete_favorite(selected)
        set_selected_server(nil)
		return true
	end

	if fields.btn_server_url then
		core.open_url_dialog(find_selected_server().url)
		return true
	end

	if fields.btn_view_clients then
		local dlg = create_clientslist_dialog(find_selected_server())
		dlg:set_parent(tabview)
		tabview:hide()
		dlg:show()
		return true
	end

	if fields.btn_view_mods then
		local dlg = create_server_list_mods_dialog(find_selected_server())
		dlg:set_parent(tabview)
		tabview:hide()
		dlg:show()
		return true
	end

	if fields.unreal_only or fields.mineclonia_only then
		tabdata.search_for = fields.unreal_only and "game:unreal" or "game:mineclonia"
		search_server_list(tabdata.search_for,tabdata)
		return true
	end
	if fields.btn_mp_clear then
		tabdata.search_for = ""
		menudata.search_result = nil
		if tabdata.pre_search_selection then
			set_selected_server(tabdata.pre_search_selection)
			tabdata.pre_search_selection = nil
		end
		return true
	end

	if fields.btn_mp_search or fields.key_enter_field == "te_search" then
		tabdata.search_for = fields.te_search or ""
		search_server_list(tabdata.search_for, tabdata)
		return true
	end

	if fields.btn_mp_refresh then
		serverlistmgr.sync()
		return true
	end

	local host_filled = fields.te_address and fields.te_address ~= "" and fields.te_port and fields.te_port:match("^%s*[1-9][0-9]*%s*$") and tonumber(fields.te_port)<=65535
	local te_port_number = tonumber(fields.te_port)

	if (fields.btn_mp_login or fields.key_enter) and host_filled then
		gamedata.playername = fields.te_name
		gamedata.password   = fields.te_pwd
		gamedata.address    = fields.te_address
		gamedata.port       = te_port_number

		local enable_split_login_register = core.settings:get_bool("enable_split_login_register")
		gamedata.allow_login_or_register = enable_split_login_register and "login" or "any"
		gamedata.selected_world = 0
			gamedata.singleplayer = false

		local idx = core.get_table_index("servers")
		local server = idx and tabdata.lookup[idx]

		if server and server.address == gamedata.address and
				server.port == gamedata.port then

			serverlistmgr.add_favorite(server)

			gamedata.servername        = server.name
			gamedata.serverdescription = server.description

			if not is_server_protocol_compat_or_error(
						server.proto_min, server.proto_max) then
				return true
			end
		else
			gamedata.servername        = ""
			gamedata.serverdescription = ""

			serverlistmgr.add_favorite({
				address = gamedata.address,
				port = gamedata.port,
			})
		end

		core.settings:set("address",     gamedata.address)
		core.settings:set("remote_port", gamedata.port)

		core.start()
		return true
	end

	if fields.btn_mp_register and host_filled then
		local idx = core.get_table_index("servers")
		local server = idx and tabdata.lookup[idx]
		if server and (server.address ~= fields.te_address or server.port ~= te_port_number) then
			server = nil
		end

		if server and not is_server_protocol_compat_or_error(
					server.proto_min, server.proto_max) then
			return true
		end

		local dlg = create_register_dialog(fields.te_address, te_port_number, server)
		dlg:set_parent(tabview)
		tabview:hide()
		dlg:show()
		return true
	end

	return false
end

local function on_change(type)
	if type == "ENTER" then
		mm_game_theme.set_engine()
		serverlistmgr.sync()
	end
end

return {
	name = "online",
	caption = fgettext("Join Game"),
	cbf_formspec = get_formspec,
	cbf_button_handler = main_button_handler,
	on_change = on_change,
    server_stats = server_stats
}
