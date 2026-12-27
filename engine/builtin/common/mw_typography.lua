-- SPDX-License-Identifier: LGPL-2.1-or-later
-- Screen-aware typography, using actual horizontal metrics of the bundled
-- unmodified 18 units/em OFL font. No hardcoded device or DPI.
local T={}
local regular={[32]=8,[33]=5,[34]=9,[35]=13,[36]=13,[37]=13,[38]=13,[39]=5,[40]=9,[41]=9,[42]=9,[43]=13,[44]=5,[45]=13,[46]=5,[47]=13,[48]=13,[49]=13,[50]=13,[51]=13,[52]=13,[53]=13,[54]=13,[55]=13,[56]=13,[57]=13,[58]=5,[59]=5,[60]=11,[61]=13,[62]=11,[63]=13,[64]=15,[65]=13,[66]=13,[67]=13,[68]=13,[69]=13,[70]=13,[71]=13,[72]=13,[73]=9,[74]=13,[75]=13,[76]=13,[77]=13,[78]=13,[79]=13,[80]=13,[81]=13,[82]=13,[83]=13,[84]=13,[85]=13,[86]=13,[87]=13,[88]=13,[89]=13,[90]=13,[91]=9,[92]=13,[93]=9,[94]=13,[95]=13,[96]=7,[97]=13,[98]=13,[99]=13,[100]=13,[101]=13,[102]=11,[103]=13,[104]=13,[105]=5,[106]=13,[107]=11,[108]=7,[109]=13,[110]=13,[111]=13,[112]=13,[113]=13,[114]=13,[115]=13,[116]=9,[117]=13,[118]=13,[119]=13,[120]=13,[121]=13,[122]=13,[123]=9,[124]=5,[125]=9,[126]=15}
local bold={[32]=10,[33]=7,[34]=11,[35]=15,[36]=15,[37]=15,[38]=15,[39]=7,[40]=11,[41]=11,[42]=11,[43]=15,[44]=7,[45]=15,[46]=7,[47]=15,[48]=15,[49]=15,[50]=15,[51]=15,[52]=15,[53]=15,[54]=15,[55]=15,[56]=15,[57]=15,[58]=7,[59]=7,[60]=13,[61]=15,[62]=13,[63]=15,[64]=17,[65]=15,[66]=15,[67]=15,[68]=15,[69]=15,[70]=15,[71]=15,[72]=15,[73]=11,[74]=15,[75]=15,[76]=15,[77]=15,[78]=15,[79]=15,[80]=15,[81]=15,[82]=15,[83]=15,[84]=15,[85]=15,[86]=15,[87]=15,[88]=15,[89]=15,[90]=15,[91]=11,[92]=15,[93]=11,[94]=15,[95]=15,[96]=9,[97]=15,[98]=15,[99]=15,[100]=15,[101]=15,[102]=13,[103]=15,[104]=15,[105]=7,[106]=15,[107]=13,[108]=9,[109]=15,[110]=15,[111]=15,[112]=15,[113]=15,[114]=15,[115]=15,[116]=11,[117]=15,[118]=15,[119]=15,[120]=15,[121]=15,[122]=15,[123]=11,[124]=7,[125]=11,[126]=17}
function T.metrics(info)
 local z=info.max_formspec_size
 local screen=info.size or {x=z.x*100,y=z.y*100}
 local gui=tonumber(core.settings:get("gui_scaling")) or 1
 gui=math.max(.5,math.min(4,gui))
 local real=tonumber(info.real_gui_scaling) or 1
 real=math.max(.5,real)
 local target=math.max(12,math.min(40,math.min(screen.x/58,screen.y/29)))*math.sqrt(gui)
 local function clamp_points(px) return math.max(6,math.min(36,math.floor(px/real+.5))) end
 local px=math.max(9,math.floor(target/9+.5)*9)
 local m={points=clamp_points(px),px=px,ppu=screen.x/z.x,scale=real,screen=screen}
 function m:fit(text,width,height,isbold)
  -- Width and height are in screen pixels. ASCII metrics are exact; non-Latin
  -- glyphs use a conservative per-codepoint fallback.
  local widths=isbold and bold or regular
  local longest=0
  for line in (tostring(text).."\n"):gmatch("(.-)\n") do
   local v=0
   for ch in line:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
    v=v+(widths[ch:byte()] or 16)
   end
   longest=math.max(longest,v)
  end
  local cap=math.min(self.px, math.max(1,height*.76), width*.87*18/math.max(1,longest))
  -- Avoid rounding a fitted size back upward in the engine's 9-pixel grid.
  local snap=math.max(9,math.floor((cap+.001)/9)*9)
  return clamp_points(snap)
 end
 function m:hyper(points)
  local base=tonumber(core.settings:get("font_size")) or 14
  return math.max(4,math.floor(16*points/base+.5))
 end
 return m
end
return T
