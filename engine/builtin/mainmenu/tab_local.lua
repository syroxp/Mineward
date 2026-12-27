-- SPDX-License-Identifier: LGPL-2.1-or-later
return {
 name="local",caption="Worlds",
 cbf_formspec=function(tv,name,data) return mw_bedrock.worlds(tv,data) end,
 cbf_button_handler=function(tv,fields,name,data) return mw_bedrock.world_buttons(tv,fields,data) end,
 on_change=function(event)
  if event=="ENTER" then menudata.worldlist:set_filtercriteria("unreal");menudata.worldlist:refresh()
  elseif event=="LEAVE" then menudata.worldlist:set_filtercriteria(nil) end
 end
}
