-- Unreal 0.1. LGPL-2.1-or-later. The native tab handlers own world and network state.
local U = {}
local function tr(es, en)
	return core.settings:get("language"):sub(1,2) == "es" and es or en
end
U.tr = tr
local function icon(name)
	return core.formspec_escape(defaulttexturedir .. name .. ".png")
end
local function skin(name, texture)
	return "style[" .. name .. ";bgimg=" .. icon("mw_" .. texture) .. "]"
end
local theme = table.concat({
	"bgcolor[#0000;neither]",
	"style_type[button;border=false;bgimg=" .. icon("mw_gray") ..
		";bgimg_middle=3;textcolor=#fffbee;font=bold]",
	"style_type[button:hovered;bgimg=" .. icon("mw_gray_hover") .. "]",
	"style_type[button:pressed;bgimg=" .. icon("mw_gray_pressed") .. "]",
	"style_type[label;textcolor=#f7f4e4]",
	"tableoptions[background=#333333;border=false;highlight=#397d25;highlight_text=#ffffff]",
	skin("play,world_create_confirm,btn_mp_login,solo", "green"),
	skin("world_delete,btn_quit_confirm_yes", "red"),
})
U.theme = theme
local function panel(w,h)
	return "box[0,0;"..w..","..h..";#333333f4]box[0,0;"..w..",0.065;#666666]"
end
U.panel = panel

local function options(self, name, data)
	return mw_settings.render(data)
end
local function configure(self, fields, name, data)
	local result=mw_settings.submit(data or self.tablist[self.last_tab_index].tabdata,fields)
	if result=="back" then return self:set_tab("home") end
	if result=="advanced" or result=="keyboard" or result=="controller" then
		local page=result=="keyboard" and "controls_keyboard_and_mouse" or result=="controller" and "advanced_gamepads" or nil
		local dlg=create_settings_dlg(page)
		dlg:set_parent(self);self:hide();dlg:show()
		return true
	end
	return result~=nil
end
U.options={name="options",caption="Settings",cbf_formspec=options,cbf_button_handler=configure}
-- Fullscreen menu responsive to the real window bounds. The title and text
-- assets use original pixel glyphs; buttons remain native clickable elements.
local function home()
    local wsize=core.get_window_info().max_formspec_size
    local w,h=wsize.x,wsize.y
    local language=core.settings:get("language"):sub(1,2)=="es" and "es" or "en"
    local x=w*.051
    local title_w=math.min(w*.41,h*.83)
    local button_w=h*.51
    local button_h=button_w/5.25
    local out={
        "image["..x..","..(h*.071)..";"..title_w..","..(title_w*7/47)..";"..icon("mw_wordmark").."]"
    }
    local entries={
        {"solo","play",tr("Jugar","Play")},
        {"preferences","settings",tr("Ajustes","Settings")},
        {"packages","market",tr("Contenido","Marketplace")},
        {"exit_game","quit",tr("Salir","Save & Quit")}
    }
    for i,v in ipairs(entries) do
        local y=h*.392+(i-1)*h*.10
        local asset="mw_"..v[2].."_"..language
        out[#out+1]="style["..v[1]..":hovered;fgimg="..icon(asset.."_active").."]style["..v[1]..":focused;fgimg="..icon(asset.."_active").."]"
        out[#out+1]="image_button["..x..","..y..";"..button_w..","..button_h..";"..icon(asset)..";"..v[1]..";;false;false;"..icon(asset.."_active").."]"
        out[#out+1]="tooltip["..v[1]..";"..core.formspec_escape(v[3]).."]"
    end
    local vw=h*.105
    out[#out+1]="image["..(w-vw-w*.035)..","..(h*.90)..";"..vw..","..(vw*8/36)..";"..icon("mw_version").."]"
    return table.concat(out)
end
local targets={mw_worlds_icon="local", mw_realms_icon="realms", mw_servers_icon="online", mw_worlds="local", mw_realms="realms", mw_servers="online", mw_friends="online",solo="local", multi="online", preferences="options", packages="content", credits="about", home="home"}
local function navigate(self, fields)
	for key,target in pairs(targets) do
		if fields[key] then return self:set_tab(target) end
	end
	if fields.exit_game then return self:handle_events("MenuQuit") end
end
U.home = {name="home",caption="Mineward",cbf_formspec=home,
	on_change=function(event)
		if event=="ENTER" then mm_game_theme.set_engine(true) end
	end}
function U.install(tv)
	tv:set_global_button_handler(navigate)
	-- Keep FSTK's event dispatch, dialog lifecycle, and per-tab data intact.
	function tv:get_formspec()
		if self.hidden then return "" end
		local tab=self.tablist[self.last_tab_index]
		local fs=tab.get_formspec(self, tab.name, tab.tabdata, tab.tabsize)
		local prefix="formspec_version[6]size[15.5,8.45]padding[0.03,0.03]"..theme
		if tab.name=="home" then
			local sz=core.get_window_info().max_formspec_size
			return "formspec_version[6]size["..sz.x..","..sz.y.."]padding[0,0]bgcolor[#0000;neither]style_type[image_button;border=false;bgimg=]"..fs
		end
		if tab.name=="local" or tab.name=="realms" or tab.name=="online" or tab.name=="options" then return fs end
		local titles={["local"]=tr("Mis mundos","My worlds"),online=tr("Servidores","Servers"),
			options=tr("Ajustes", "Settings"),content=tr("Contenido","Content"),about=tr("Créditos","Credits")}
		local switch=""
		if tab.name=="local" then switch="button[8.9,0.16;3.0,0.79;multi;"..tr("Servidores","Servers").."]"
		elseif tab.name=="online" then switch="button[8.9,0.16;3.0,0.79;solo;"..tr("Mundos","Worlds").."]" end
		return prefix.."box[0,0;15.5,1.14;#333333f4]button[0.15,0.15;2.45,0.84;home;"..
			tr("Volver","Back").."]image[2.94,0.2;0.75,0.75;"..icon("u_cube").."]"..
			"style_type[label;font=bold;font_size=+2]label[3.87,0.58;"..titles[tab.name].."]"..
			"style_type[label;font=normal;font_size=+0]"..
			switch.."image[12.18,0.30;3,0.45;"..icon("mw_wordmark").."]"..
			"container[0,1.33]"..panel(15.5,7.1)..fs.."container_end[]"
	end
end
return U
