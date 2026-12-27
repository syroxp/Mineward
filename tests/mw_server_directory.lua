-- Exercise the actual async public-directory handler using a local fixture.
-- No network requests or arbitrary server probes are performed by this test.
local config={serverlist_url="https://servers.luanti.org",serverlist_file="favorites.json"}
local mode="ok"
local requests=0
local refreshes=0
local cache={}
cache_settings={get=function(_,k)return cache[k]end,set=function(_,k,v)cache[k]=v end}
function check_cache_age()return false end
function fgettext(s)return s end
function fgettext_ne(s)return s end
function estimate_continent_latency()return nil end
function table.insert_all(a,b)for _,v in ipairs(b)do a[#a+1]=v end end
core={
 settings={get=function(_,k)return config[k]end},
 get_http_api=function()
  return {fetch_sync=function(req)
   requests=requests+1
   assert(req.url=="https://servers.luanti.org/geoip" or req.url=="https://servers.luanti.org/list?proto_version_min=47&proto_version_max=48")
   if req.url:match("/geoip$") then return {succeeded=true,data="geoip"} end
   return {succeeded=mode~="error",data=mode}
  end}
 end,
 get_min_supp_proto=function()return 47 end,
 get_max_supp_proto=function()return 48 end,
 parse_json=function(data)
  if data=="geoip" then return {continent="EU"} end
  if data=="empty" then return {list={}} end
  if data=="bad" then return {} end
  return {list={
   {address="fixture.invalid",port=30000,name="Fixture",ping=.0217,clients=5,clients_max=20},
   {address="empty.invalid",port=30001,name="Empty",ping=.041,clients=0,clients_max=20},
   {address="malformed.invalid",port=30000,name=5,ping="invalid",clients=-2,clients_max=0/0,proto_min="bad",mods={"test",3}},
   {address="invalid.example",port=-1,ping=.001,clients=99999}
  }}
 end,
 handle_async=function(fn,arg,callback)callback(fn(arg))end,
 event_handler=function(event)assert(event=="Refresh");refreshes=refreshes+1 end
}
dofile("engine/builtin/mainmenu/serverlistmgr.lua")
serverlistmgr.sync()
assert(serverlistmgr.list_status=="ready")
assert(#serverlistmgr.servers==3 and requests==2 and refreshes==2)
assert(serverlistmgr.servers[1].address=="fixture.invalid")
for _,v in ipairs(serverlistmgr.servers)do
 if v.address=="malformed.invalid" then
  assert(v.ping==nil and v.clients==nil and v.clients_max==nil and v.proto_min==nil and v.name==nil)
  assert(#v.mods==1 and v.mods[1]=="test")
 elseif v.address=="fixture.invalid" then
  assert(v.ping==.0217 and v.clients==5 and v.clients_max==20)
 end
end
mode="error"
serverlistmgr.sync()
assert(serverlistmgr.list_status=="unavailable" and #serverlistmgr.servers==3)
mode="bad"
serverlistmgr.sync()
assert(serverlistmgr.list_status=="unavailable" and #serverlistmgr.servers==3)
mode="empty"
serverlistmgr.sync()
assert(serverlistmgr.list_status=="ready" and #serverlistmgr.servers==0)
mode="ok"
serverlistmgr.sync()
assert(serverlistmgr.list_status=="ready" and #serverlistmgr.servers==3)
config.serverlist_url=""
local before=requests
serverlistmgr.sync()
assert(serverlistmgr.list_status=="disabled" and #serverlistmgr.servers==0 and requests==before)
print("PASS: public-directory request URL, numeric metadata, malformed payloads, empty result, error recovery, disabled-directory no-network")
