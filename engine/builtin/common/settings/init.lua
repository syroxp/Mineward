-- Luanti
-- Copyright (C) 2022 rubenwardy
-- SPDX-License-Identifier: LGPL-2.1-or-later

local path = core.get_builtin_path() .. "common" .. DIR_DELIM .. "settings" .. DIR_DELIM

dofile(path .. "settingtypes.lua")
dofile(path .. "dlg_change_mapgen_flags.lua")
dofile(path .. "dlg_settings.lua")
mw_settings=dofile(path .. "mw_settings.lua")
if INIT=="pause_menu" then
	local advanced=core.open_settings
	local active
	core.open_settings=function()
		active={mw_page="touch"}
		core.show_formspec("__builtin:mw_settings",mw_settings.render(active))
	end
	core.register_on_formspec_input(function(formname,fields)
		if formname~="__builtin:mw_settings" or not active then return end
		local result=mw_settings.submit(active,fields)
		if result=="back" then
			active=nil
			core.show_formspec("__builtin:mw_settings","")
		elseif result=="advanced" or result=="keyboard" or result=="controller" then
			active=nil
			core.show_formspec("__builtin:mw_settings","")
			advanced()
		elseif result=="refresh" then
			core.show_formspec("__builtin:mw_settings",mw_settings.render(active))
		end
		return true
	end)
end

-- Uncomment to generate 'minetest.conf.example' and 'settings_translation_file.cpp'.
-- For RUN_IN_PLACE the generated files may appear in the 'bin' folder.
-- See comment and alternative line at the end of 'generate_from_settingtypes.lua'.

-- dofile(path .. DIR_DELIM .. "generate_from_settingtypes.lua")
