// Luanti
// SPDX-License-Identifier: LGPL-2.1-or-later
// Copyright (C) 2010-2013 celeron55, Perttu Ahola <celeron55@gmail.com>

#include "game_formspec.h"

#include "gettext.h"
#include "nodemetadata.h"
#include "renderingengine.h"
#include "client.h"
#include "scripting_client.h"
#include "cpp_api/s_client_common.h"
#include "clientmap.h"
#include "gui/guiFormSpecMenu.h"
#include "gui/mainmenumanager.h"
#include "gui/touchcontrols.h"
#include "gui/touchscreeneditor.h"
#include "gui/guiPasswordChange.h"
#include "gui/guiPasswordChange.h"
#include "gui/guiOpenURL.h"
#include "gui/guiVolumeChange.h"
#include "localplayer.h"
#include "content_cao.h"
#include "clientdynamicinfo.h"
#include "chat.h"
#include "util/string.h"
#include <algorithm>
#include <cmath>
#include "settings.h"
#include <iomanip>
#include <sstream>

/*
	Text input system
*/

struct TextDestNodeMetadata : public TextDest
{
	TextDestNodeMetadata(v3s16 p, Client *client)
	{
		m_p = p;
		m_client = client;
	}
	void gotText(const StringMap &fields)
	{
		m_client->sendNodemetaFields(m_p, "", fields);
	}

	v3s16 m_p;
	Client *m_client;
};

struct TextDestPlayerInventory : public TextDest
{
	TextDestPlayerInventory(Client *client)
	{
		m_client = client;
		m_formname.clear();
	}
	TextDestPlayerInventory(Client *client, const std::string &formname)
	{
		m_client = client;
		m_formname = formname;
	}
	void gotText(const StringMap &fields)
	{
		m_client->sendInventoryFields(m_formname, fields);
	}

	Client *m_client;
};

struct LocalScriptingFormspecHandler : public TextDest
{
	LocalScriptingFormspecHandler(const std::string &formname, ScriptApiClientCommon *script)
	{
		m_formname = formname;
		m_script = script;
	}

	void gotText(const StringMap &fields)
	{
		m_script->on_formspec_input(m_formname, fields);
	}

	ScriptApiClientCommon *m_script = nullptr;
};

struct HardcodedPauseFormspecHandler : public TextDest
{
	explicit HardcodedPauseFormspecHandler(Client *client): m_client(client)
	{
		m_formname = "MT_PAUSE_MENU";
	}

	void gotText(const StringMap &fields)
	{
		if (fields.find("btn_dressing") != fields.end()) {
			m_client->typeChatMessage(L"/skin");
			return;
		}

		if (fields.find("btn_settings") != fields.end()) {
			g_gamecallback->openSettings();
			return;
		}

		if (fields.find("btn_sound") != fields.end()) {
			g_gamecallback->changeVolume();
			return;
		}

		if (fields.find("btn_exit_menu") != fields.end()) {
			g_gamecallback->disconnect();
			return;
		}

		if (fields.find("btn_exit_os") != fields.end()) {
			g_gamecallback->exitToOS();
#ifndef __ANDROID__
			RenderingEngine::get_raw_device()->closeDevice();
#endif
			return;
		}

		if (fields.find("btn_change_password") != fields.end()) {
			g_gamecallback->changePassword();
			return;
		}
	}
private:
	Client *m_client;
};

struct LegacyDeathFormspecHandler : public TextDest
{
	LegacyDeathFormspecHandler(Client *client)
	{
		m_formname = "MT_DEATH_SCREEN";
		m_client = client;
	}

	void gotText(const StringMap &fields)
	{
		if (fields.find("quit") != fields.end())
			m_client->sendRespawnLegacy();
	}

	Client *m_client = nullptr;
};

/* Form update callback */

class NodeMetadataFormSource: public IFormSource
{
public:
	NodeMetadataFormSource(ClientMap *map, v3s16 p):
		m_map(map),
		m_p(p)
	{
	}
	const std::string &getForm() const
	{
		static const std::string empty_string = "";
		NodeMetadata *meta = m_map->getNodeMetadata(m_p);

		if (!meta)
			return empty_string;

		return meta->getString("formspec");
	}

	virtual std::string resolveText(const std::string &str)
	{
		NodeMetadata *meta = m_map->getNodeMetadata(m_p);

		if (!meta)
			return str;

		return meta->resolveString(str);
	}

	ClientMap *m_map;
	v3s16 m_p;
};

class PlayerInventoryFormSource: public IFormSource
{
public:
	PlayerInventoryFormSource(Client *client):
		m_client(client)
	{
	}

	const std::string &getForm() const
	{
		LocalPlayer *player = m_client->getEnv().getLocalPlayer();

		if (!player->inventory_formspec_override.empty())
			return player->inventory_formspec_override;

		return player->inventory_formspec;
	}

	Client *m_client;
};


//// GameFormSpec

void GameFormSpec::init(Client *client, RenderingEngine *rendering_engine, InputHandler *input)
{
	m_client = client;
	m_rendering_engine = rendering_engine;
	m_input = input;
	m_pause_script = std::make_unique<PauseMenuScripting>(client);
	m_pause_script->loadBuiltin();

	// Make sure any remaining game callback requests are cleared out.
	*g_gamecallback = MainGameCallback();
}

void GameFormSpec::deleteFormspec()
{
	if (m_formspec) {
		m_formspec->drop();
		m_formspec = nullptr;
	}
}

void GameFormSpec::reset()
{
	if (m_formspec)
		m_formspec->quitMenu();
	deleteFormspec();
}

bool GameFormSpec::handleEmptyFormspec(const std::string &formspec, const std::string &formname)
{
	if (formspec.empty()) {
		GUIModalMenu *menu = g_menumgr.tryGetTopMenu();
		if (menu && (formname.empty() || formname == menu->getName())) {
			// `m_formspec` will be fixed up in `GameFormSpec::update()`
			menu->quitMenu();
		}
		return true;
	}
	return false;
}

void GameFormSpec::showFormSpec(const std::string &formspec, const std::string &formname)
{
	if (handleEmptyFormspec(formspec, formname))
		return;

	FormspecFormSource *fs_src =
		new FormspecFormSource(formspec);
	TextDestPlayerInventory *txt_dst =
		new TextDestPlayerInventory(m_client, formname);

	// Replace the currently open formspec
	GUIFormSpecMenu::create(m_formspec, m_client, m_rendering_engine->get_gui_env(),
		&m_input->joystick, fs_src, txt_dst, m_client->getFormspecPrepend(),
		m_client->getSoundManager());
	m_formspec->setName(formname);
}

void GameFormSpec::showCSMFormSpec(const std::string &formspec, const std::string &formname)
{
	if (handleEmptyFormspec(formspec, formname))
		return;

	FormspecFormSource *fs_src = new FormspecFormSource(formspec);
	LocalScriptingFormspecHandler *txt_dst =
		new LocalScriptingFormspecHandler(formname, m_client->getScript());

	GUIFormSpecMenu::create(m_formspec, m_client, m_rendering_engine->get_gui_env(),
			&m_input->joystick, fs_src, txt_dst, m_client->getFormspecPrepend(),
			m_client->getSoundManager());
	m_formspec->setName(formname);
}

void GameFormSpec::showPauseMenuFormSpec(const std::string &formspec, const std::string &formname)
{
	// The pause menu env is a trusted context like the mainmenu env and provides
	// the in-game settings formspec.
	// Neither CSM nor the server must be allowed to mess with it.

	// If we send updated formspec contents, we can either (1) recycle the old
	// GUIFormSpecMenu or (2) close the old and open a new one. This is option 2.
	(void)handleEmptyFormspec("", formname);
	if (formspec.empty())
		return;

	FormspecFormSource *fs_src = new FormspecFormSource(formspec);
	LocalScriptingFormspecHandler *txt_dst =
		new LocalScriptingFormspecHandler(formname, m_pause_script.get());

	GUIFormSpecMenu *fs = nullptr;
	GUIFormSpecMenu::create(fs, m_client, m_rendering_engine->get_gui_env(),
			// Ignore formspec prepend.
			&m_input->joystick, fs_src, txt_dst, "",
			m_client->getSoundManager());

	fs->setName(formname);
	fs->doPause = true;
	fs->drop(); // 1 reference held by `g_menumgr`
}

void GameFormSpec::showNodeFormspec(const std::string &formspec, const v3s16 &nodepos)
{
	infostream << "Launching custom inventory view" << std::endl;

	InventoryLocation inventoryloc;
	inventoryloc.setNodeMeta(nodepos);

	NodeMetadataFormSource *fs_src = new NodeMetadataFormSource(
		&m_client->getEnv().getClientMap(), nodepos);
	TextDest *txt_dst = new TextDestNodeMetadata(nodepos, m_client);

	GUIFormSpecMenu::create(m_formspec, m_client, m_rendering_engine->get_gui_env(),
		&m_input->joystick, fs_src, txt_dst, m_client->getFormspecPrepend(),
		m_client->getSoundManager());

	m_formspec->setFormSpec(formspec, inventoryloc);
}

void GameFormSpec::showPlayerInventory(const std::string *fs_override)
{
	/*
	 * Don't permit to open inventory is CAO or player doesn't exists.
	 * This prevent showing an empty inventory at player load
	 */

	LocalPlayer *player = m_client->getEnv().getLocalPlayer();
	if (!player || !player->getCAO())
		return;

	infostream << "Game: Launching inventory" << std::endl;

	auto fs_src = std::make_unique<PlayerInventoryFormSource>(m_client);

	InventoryLocation inventoryloc;
	inventoryloc.setCurrentPlayer();

	if (fs_override) {
		// Temporary overwrite for this specific formspec.
		player->inventory_formspec_override = *fs_override;
	} else {
		// Show the regular inventory formspec
		player->inventory_formspec_override.clear();
	}

	// If prevented by Client-Side Mods
	if (m_client->modsLoaded() && m_client->getScript()->on_inventory_open(m_client->getInventory(inventoryloc)))
		return;

	// Empty formspec -> do not show.
	if (fs_src->getForm().empty())
		return;

	TextDest *txt_dst = new TextDestPlayerInventory(m_client);

	GUIFormSpecMenu::create(m_formspec, m_client, m_rendering_engine->get_gui_env(),
		&m_input->joystick, fs_src.get(), txt_dst, m_client->getFormspecPrepend(),
		m_client->getSoundManager());

	m_formspec->setFormSpec(fs_src->getForm(), inventoryloc);
	fs_src.release(); // owned by GUIFormSpecMenu
}

#define SIZE_TAG "size[11,5.5,true]" // Fixed size (ignored in touchscreen mode)

namespace {

// Coordinates are proportional to the actual maximum formspec area, not a
// fixed desktop DPI or a 16:9 canvas. The same layout fits ultrawide phones.
struct MinewardOverlay {
    std::ostringstream os;
    float w, h;
    int font_points;
    explicit MinewardOverlay(const char *background) {
        auto info = ClientDynamicInfo::getCurrent();
        auto z = info.max_fs_size;
        const float target_px = std::clamp(std::min(info.render_target_size.X / 58.0f, info.render_target_size.Y / 29.0f), 12.0f, 40.0f);
        const float user_scale = g_settings->getFloat("gui_scaling", 0.5f, 4.0f);
        font_points = std::clamp((int)std::round(target_px * std::sqrt(user_scale) / std::max(0.5f, info.real_gui_scaling)), 6, 36);
        w = std::max(1.0f, z.X);
        h = std::max(1.0f, z.Y);
        os << std::fixed << std::setprecision(4)
           << "formspec_version[6]size[" << w << "," << h << "]padding[0,0]no_prepend[]"
           << "bgcolor[" << background << ";both;" << background << "]"
           << "style_type[button,button_exit;border=false;bgimg_middle=3;font=normal;font_size=" << font_points << "]"
           << "style_type[label;textcolor=#ffffff;font_size=" << font_points << "]"
           << "style_type[field,textarea;font_size=" << font_points << "]";
    }
    std::string rect(float x, float y, float sx, float sy) const {
        std::ostringstream result;
        result << std::fixed << std::setprecision(4)
               << x*w << "," << y*h << ";" << sx*w << "," << sy*h;
        return result.str();
    }
    std::string pos(float x,float y) const {
        std::ostringstream result;
        result << std::fixed << std::setprecision(4) << x*w << "," << y*h;
        return result.str();
    }
    void box(float x,float y,float sx,float sy,const char *color) {
        os << "box[" << rect(x,y,sx,sy) << ";" << color << "]";
    }
    static std::string escaped(std::string value) {
        str_formspec_escape(value);
        return value;
    }
    void image(float x,float y,float sx,float sy, const char *texture) {
        os << "image[" << rect(x,y,sx,sy) << ";" << escaped(texture) << "]";
    }
    void label(float x,float y,const std::string &value) {
        os << "label[" << pos(x,y) << ";" << escaped(value) << "]";
    }
    void button(float x,float y,float sx,float sy, const char *id,
                const std::string &value, bool green=false, bool close=true) {
        const char *base=green?"mw_green.png":"mw_light.png";
        const char *pressed=green?"mw_green_pressed.png":"mw_light_pressed.png";
        const char *color=green?"#ffffff":"#202020";
        os << "style[" << id << ";bgimg=" << base << ";textcolor=" << color << "]"
           << "style[" << id << ":hovered," << id << ":focused;bgimg=" << base << ";textcolor=" << color << "]"
           << "style[" << id << ":pressed," << id << ":pressed+hovered;bgimg=" << pressed << ";textcolor=#ffffff]"
           << (close ? "button_exit[" : "button[") << rect(x,y,sx,sy) << ";" << id << ";" << escaped(value) << "]";
    }
    std::string finish() const { return os.str(); }
};

struct MinewardEmoteHandler final : TextDest {
    explicit MinewardEmoteHandler(Client *client): m_client(client) { m_formname = "MW_EMOTES"; }
    void gotText(const StringMap &fields) override {
        for (const char *name : {"wave", "clap", "point", "cheer"}) {
            if (fields.count(name)) {
                m_client->typeChatMessage(utf8_to_wide(std::string("/mw_emote ") + name));
                return;
            }
        }
    }
    Client *m_client;
};

struct MinewardChatHandler final : TextDest {
    MinewardChatHandler(Client *client, ChatBackend *backend): m_client(client), m_backend(backend) {
        m_formname = "MW_CHAT";
    }
    void gotText(const StringMap &fields) override {
        auto text = fields.find("mw_chat_input");
        auto enter = fields.find("key_enter_field");
        if (text == fields.end() || (!fields.count("mw_send") &&
                (enter == fields.end() || enter->second != "mw_chat_input")))
            return;
        auto value = utf8_to_wide(text->second);
        if (!value.empty()) {
            m_backend->getPrompt().addToHistory(value);
            m_client->typeChatMessage(value);
        }
    }
    Client *m_client;
    ChatBackend *m_backend;
};
} // namespace

void GameFormSpec::showPauseMenu()
{
    MinewardOverlay f("#00000045");
    // Button width follows the height of the display, not its aspect ratio.
    const float panel_w = std::clamp(.87f*f.h/f.w, .32f, .45f);
    const float bw = std::min(panel_w-.08f, .58f*f.h/f.w);
    const float bx = (panel_w-bw)*.5f;
    f.box(0,0,panel_w,1,"#1d1e21c5");
    const float logo_w = std::min(panel_w-.048f,bw*1.13f);
    const float logo_h = std::min(.16f,logo_w*f.w/f.h*192.0f/768.0f);
    f.image((panel_w-logo_w)*.5f,.145f,logo_w,logo_h,"mw_pause_logo.png");
    f.button(bx,.347f,bw,.094f,"btn_continue","Resume Game",true);
    f.button(bx,.457f,bw,.094f,"btn_settings","Settings",false,false);
    f.button(bx,.567f,bw,.094f,"btn_exit_menu","Save & Quit");
    if (!m_client->m_simple_singleplayer_mode)
        f.button(bx,.677f,bw,.094f,"btn_change_password","Change Password",false,false);
    else {
        // Discrete status strip, not an interactive control.
        f.box(bx,.700f,bw,.068f,"#2b6621");
        f.label(bx+.025f,.734f,"Game is paused");
    }

    auto *player = m_client->getEnv().getLocalPlayer();
    if (player && player->getCAO()) {
        const auto &props = player->getCAO()->getProperties();
        float center = panel_w + (1.0f-panel_w)*.59f;
        float avatar_w = std::min(.27f,.40f*f.h/f.w);
        if (!props.mesh.empty() && !props.textures.empty()) {
            std::string textures;
            for (const auto &texture : props.textures) {
                if (!textures.empty()) textures += ",";
                textures += MinewardOverlay::escaped(texture);
            }
            // Frame zero, zero animation FPS, no continuous or manual rotation.
            f.os << "model[" << f.rect(center-avatar_w*.5f,.163f,avatar_w,.56f) << ";mw_avatar;"
                 << MinewardOverlay::escaped(props.mesh) << ";" << textures
                 << ";-5,180;false;false;0,0;0]";
        }
        // A centered username that is clipped rather than overflowing onto the avatar.
        f.os << "hypertext[" << f.rect(center-.19f,.073f,.38f,.075f)
             << ";mw_display_name;<global margin=0 halign=center valign=middle color=#ffffff>"
             << MinewardOverlay::escaped(player->getName()) << "]";
        if (m_client->m_internal_server) {
            const float dw = std::min(.29f,.54f*f.h/f.w);
            f.button(center-dw*.5f,.770f,dw,.09f,"btn_dressing","Dressing Room");
        }
    }

    auto *fs_src = new FormspecFormSource(f.finish());
    auto *txt_dst = new HardcodedPauseFormspecHandler(m_client);
    GUIFormSpecMenu::create(m_formspec, m_client, m_rendering_engine->get_gui_env(),
            &m_input->joystick, fs_src, txt_dst, "", m_client->getSoundManager());
    m_formspec->setName("MT_PAUSE_MENU");
    m_formspec->setFocus("btn_continue");
    m_formspec->doPause = true; // only pauses simulation in singleplayer
}

void GameFormSpec::showEmotesMenu()
{
    MinewardOverlay f("#00000028");
    f.box(.19f,.21f,.62f,.56f,"#272b33e8");
    f.box(.19f,.21f,.62f,.10f,"#d9dbdf");
    f.os << "style_type[label;textcolor=#181818]";
    f.label(.43f,.26f,"Emotes");
    f.os << "style_type[label;textcolor=#ffffff]";
    f.button(.24f,.37f,.25f,.13f,"wave","Wave");
    f.button(.51f,.37f,.25f,.13f,"clap","Clap");
    f.button(.24f,.53f,.25f,.13f,"point","Point");
    f.button(.51f,.53f,.25f,.13f,"cheer","Cheer");
    f.button(.40f,.69f,.20f,.07f,"cancel","Back");
    f.label(.24f,.335f,"Choose an emote");
    auto *fs_src = new FormspecFormSource(f.finish());
    auto *txt_dst = new MinewardEmoteHandler(m_client);
    GUIFormSpecMenu::create(m_formspec, m_client, m_rendering_engine->get_gui_env(),
            &m_input->joystick, fs_src, txt_dst, "", m_client->getSoundManager());
    m_formspec->setName("MW_EMOTES");
    m_formspec->doPause = false;
}

void GameFormSpec::showChatMenu(ChatBackend *backend, const std::wstring &initial)
{
    if (!backend)
        return;
    MinewardOverlay f("#26334bff");
    f.box(0,0,1,.10f,"#d9dbdf");
    f.button(.012f,.008f,.12f,.083f,"mw_close","< Exit");
    f.os << "style_type[label;textcolor=#181818]";
    f.label(.40f,.05f,"Chat and Commands");
    f.os << "style_type[label;textcolor=#ffffff]"
         << "style_type[textarea;border=false;textcolor=#ffffff;bgcolor=#26334b]"
         << "style_type[field;textcolor=#ffffff;bgcolor=#424448]";
    const auto &buf = backend->getConsoleBuffer();
    std::wstring lines;
    u32 first = buf.getLineCount() > 80 ? buf.getLineCount() - 80 : 0;
    for (u32 i = first; i < buf.getLineCount(); i++) {
        const auto &line = buf.getLine(i);
        if (!line.name.getString().empty())
            lines += L"<" + line.name.getString() + L"> ";
        lines += line.text.getString() + L"\n";
    }
    if (lines.empty()) lines = L"No messages yet.";
    f.os << "textarea[" << f.rect(.02f,.13f,.96f,.71f) << ";;;"
         << MinewardOverlay::escaped(wide_to_utf8(lines)) << "]"
         << "field[" << f.rect(.025f,.88f,.83f,.10f) << ";mw_chat_input;;"
         << MinewardOverlay::escaped(wide_to_utf8(initial)) << "]"
         << "field_close_on_enter[mw_chat_input;true]";
    f.button(.865f,.88f,.11f,.10f,"mw_send","Send",true);
    auto *fs_src = new FormspecFormSource(f.finish());
    auto *txt_dst = new MinewardChatHandler(m_client,backend);
    GUIFormSpecMenu::create(m_formspec, m_client, m_rendering_engine->get_gui_env(),
            &m_input->joystick, fs_src, txt_dst, "", m_client->getSoundManager());
    m_formspec->setName("MW_CHAT");
    m_formspec->doPause = false;
}

void GameFormSpec::showDeathFormspecLegacy()
{
	static std::string formspec_str =
		std::string("formspec_version[1]") +
		SIZE_TAG
		"bgcolor[#320000b4;true]"
		"label[4.85,1.35;" + gettext("You died") + "]"
		"button_exit[4,3;3,0.5;btn_respawn;" + gettext("Respawn") + "]"
		;

	/* Create menu */
	/* Note: FormspecFormSource and LocalFormspecHandler  *
	 * are deleted by guiFormSpecMenu                     */
	FormspecFormSource *fs_src = new FormspecFormSource(formspec_str);
	LegacyDeathFormspecHandler *txt_dst = new LegacyDeathFormspecHandler(m_client);

	GUIFormSpecMenu::create(m_formspec, m_client, m_rendering_engine->get_gui_env(),
		&m_input->joystick, fs_src, txt_dst, m_client->getFormspecPrepend(),
		m_client->getSoundManager());
	m_formspec->setFocus("btn_respawn");
}

void GameFormSpec::update()
{
	/*
	   make sure menu is on top
	   1. Delete formspec menu reference if menu was removed
	   2. Else, make sure formspec menu is on top
	*/
	if (!m_formspec)
		return;

	if (m_formspec->getReferenceCount() == 1) {
		// See GUIFormSpecMenu::create what refcnt = 1 means
		this->deleteFormspec();
		return;
	}

	auto &loc = m_formspec->getFormspecLocation();
	if (loc.type == InventoryLocation::NODEMETA) {
		NodeMetadata *meta = m_client->getEnv().getClientMap().getNodeMetadata(loc.p);
		if (!meta || meta->getString("formspec").empty()) {
			m_formspec->quitMenu();
			return;
		}
	}

	if (isMenuActive())
		guiroot->bringToFront(m_formspec);
}

void GameFormSpec::disableDebugView()
{
	if (m_formspec) {
		m_formspec->setDebugView(false);
	}
}

/* returns false if game should exit, otherwise true
 */
bool GameFormSpec::handleCallbacks()
{
	auto texture_src = m_client->getTextureSource();

	if (g_gamecallback->disconnect_requested) {
		g_gamecallback->disconnect_requested = false;
		return false;
	}

	if (g_gamecallback->settings_requested) {
		m_pause_script->open_settings();
		g_gamecallback->settings_requested = false;
	}

	if (g_gamecallback->changepassword_requested) {
		(void)make_irr<GUIPasswordChange>(guienv, guiroot, -1,
				       &g_menumgr, m_client, texture_src);
		g_gamecallback->changepassword_requested = false;
	}

	if (g_gamecallback->changevolume_requested) {
		(void)make_irr<GUIVolumeChange>(guienv, guiroot, -1,
				     &g_menumgr, texture_src);
		g_gamecallback->changevolume_requested = false;
	}

	if (g_gamecallback->touchscreenlayout_requested) {
		(new GUITouchscreenLayout(guienv, guiroot, -1,
				     &g_menumgr, texture_src))->drop();
		g_gamecallback->touchscreenlayout_requested = false;
	}

	if (!g_gamecallback->show_open_url_dialog.empty()) {
		(void)make_irr<GUIOpenURLMenu>(guienv, guiroot, -1,
				 &g_menumgr, texture_src, g_gamecallback->show_open_url_dialog);
		g_gamecallback->show_open_url_dialog.clear();
	}

	return true;
}

#ifdef __ANDROID__
bool GameFormSpec::handleAndroidUIInput()
{
	// FIXME: m_formspec and this value are not in sync at all times.
	GUIModalMenu *menu = g_menumgr.tryGetTopMenu();
	if (menu) {
		menu->getAndroidUIInput();
		return true;
	}
	return false;
}
#endif
