// Luanti
// SPDX-License-Identifier: LGPL-2.1-or-later
// Copyright (C) 2025 grorp

#include "l_pause_menu.h"
#include "client/keycode.h"
#include "gui/mainmenumanager.h"
#include "lua_api/l_internal.h"
#include "client/client.h"
#include "clientdynamicinfo.h"
#include "common/c_converter.h"


int ModApiPauseMenu::l_show_touchscreen_layout(lua_State *L)
{
	g_gamecallback->touchscreenLayout();
	return 0;
}


int ModApiPauseMenu::l_is_internal_server(lua_State *L)
{
	lua_pushboolean(L, getClient(L)->m_internal_server);
	return 1;
}


int ModApiPauseMenu::l_get_window_info(lua_State *L)
{
	auto info = ClientDynamicInfo::getCurrent();
	lua_newtable(L);
	push_v2u32(L, info.render_target_size);
	lua_setfield(L, -2, "size");
	lua_pushnumber(L, info.real_gui_scaling);
	lua_setfield(L, -2, "real_gui_scaling");
	push_v2f(L, info.max_fs_size);
	lua_setfield(L, -2, "max_formspec_size");
	lua_pushboolean(L, info.touch_controls);
	lua_setfield(L, -2, "touch_controls");
	return 1;
}

void ModApiPauseMenu::Initialize(lua_State *L, int top)
{
	API_FCT(show_touchscreen_layout);
	API_FCT(is_internal_server);
	API_FCT(get_window_info);
}
