-- runs the place's own modules on fake players (no Studio, no DataStore)
local fs=require("@lune/fs") local luau=require("@lune/luau") local roblox=require("@lune/roblox") local process=require("@lune/process")
local DIR=process.args[1].."/"
local overrides,cache={}, {}
local function signal() return {Connect=function() return {Disconnect=function() end} end, Wait=function() end, Fire=function() end} end
local node
local attrs={}
local function mk(path)
  attrs[path]=attrs[path] or {}
  local base={__path=path}
  return setmetatable(base,{__index=function(_,k)
    if k=="Parent" then local p=string.match(path,"^(.*)%.[^%.]+$") return p and node(p) or nil end
    if k=="Name" then return string.match(path,"[^%.]+$") end
    if k=="GetAttribute" then return function(_,a) return attrs[path][a] end end
    if k=="SetAttribute" then return function(_,a,v) attrs[path][a]=v end end
    if k=="GetAttributeChangedSignal" then return signal end
    if k=="FindFirstChild" or k=="WaitForChild" then return function(_,n) local p=path.."."..n return (fs.isFile(DIR..p..".luau") or overrides[p]) and node(p) or nil end end
    if k=="IsStudio" then return function() return false end end
    if k=="IsClient" then return function() return false end end
    if k=="IsServer" or k=="IsRunning" then return function() return true end end
    if k=="GetServerTimeNow" then return function() return os.time() end end
    if k=="GetPlayers" or k=="GetTagged" or k=="GetChildren" or k=="GetDescendants" then return function() return {} end end
    if k=="FireClient" or k=="FireAllClients" then return function() end end
    if k=="PlayerAdded" or k=="PlayerRemoving" or k=="Heartbeat" or k=="OnServerEvent" or k=="Loaded" then return signal() end
    return node(path.."."..k) end, __tostring=function() return path end})
end
local nodes={}
function node(p) nodes[p]=nodes[p] or mk(p) return nodes[p] end
local gameN=setmetatable({},{__index=function(_,k) if k=="GetService" then return function(_,n) return node(n) end end return node(k) end})
local function req(n)
  local p=n.__path
  if overrides[p] then return overrides[p] end
  if cache[p]~=nil then return cache[p] end
  local src=fs.readFile(DIR..p..".luau")
  local env=setmetatable({game=gameN,workspace=node("Workspace"),script=node(p),require=nil,tick=os.clock,time=os.clock,
    warn=function() end, typeof=function(v) return type(v)=="table" and v.__player and "Instance" or typeof(v) end,
    task={spawn=function() end,delay=function() end,defer=function() end,wait=function() end}},{__index=function(_,k)
      if k=="CFrame" or k=="Vector3" then local z z=setmetatable({},{__index=function() return function() return z end end,__mul=function() return z end,__add=function() return z end}) return z end
      return roblox[k] or getfenv(0)[k] or _G[k] end})
  env.require=req
  local z z=setmetatable({},{__index=function() return function() return z end end,__mul=function() return z end,__add=function() return z end})
  for _,k in {"CFrame","Vector3","Vector2","Color3","UDim2","UDim","Enum","Instance","Random","NumberRange","ColorSequence","NumberSequence","TweenInfo"} do env[k]=roblox[k] or z end
  env.CFrame=z env.Vector3=z
  local f=luau.load(src,{debugName=p,environment=env,injectGlobals=true})
  local r=f() cache[p]=r return r
end
local C="ReplicatedStorage.Shared.Config."
local SV="ServerScriptService.Server."
-- 1) OLD SAVE
local function oldSave() return { dataVersion=3, growthSpurts=6, coins=1000, alter={highest=15,equipped=15},
  items={WheyIsolate=2,MassGainer=1,BcaaRecovery=1,Creatine=3,CoconutWater=2,GainsSupp=1,TitanSerum=2}, boostLeft={PreWorkout=120,WheyIsolate=300},
  itemsEquipped={WheyIsolate=true}, runCards={cards={"Chest_Rare","Legs_Rare"},legacy={active={"x"},stored={}},legacyBackfill=true}, talents={a=1}, titles={owned={}}, style={owned={}} } end
local Sweep=req(node(SV.."RetiredSweep")) local Mig=req(node(SV.."DataMigrations"))
local d=oldSave()
print("migrate from version", Mig.Run(d), "-> now", d.dataVersion)
local r=Sweep.Sweep(d)
print("SWEEP 1: GainsSupp",d.items.GainsSupp,"(want 1+2+1run+1mass=5) StaminaSupp",d.items.StaminaSupp,"(want 1) refund coins",r.coins,"(want 3*1200+2*250+900+5000=10000) Whey left",d.items.WheyIsolate,"Titan kept",d.items.TitanSerum,"talents",d.talents,"cards",#d.runCards.cards)
print("SWEEP 2 (second join):", Sweep.Sweep(d), "GainsSupp still", d.items.GainsSupp)
local e={} print("empty old save:", (Sweep.Sweep(e) or {}).coins, "coins; second:", Sweep.Sweep(e))
-- 2) 15 R$ BOOST
local data={items={},boostLeft={},stamina=0}
overrides[SV.."PlayerData"]={Get=function() return data end,GetMaxStamina=function() return 100 end,SetStamina=function() end,SetTable=function() end,Loaded=signal()}
local P={} local pa={}
local player=setmetatable({__player=true,Parent=true,UserId=1,GetAttribute=function(_,a) return pa[a] end,SetAttribute=function(_,a,v) pa[a]=v end},{})
local noop noop=setmetatable({},{__index=function() return noop end,__call=function() return nil end})
for _,n in {"ActionService","Analytics","ShowOffService","ToolService","MachineService","GameEvents"} do overrides[SV..n]=noop end
overrides[C.."Auras"]={Perk=function() return 0 end} overrides[C.."Limiteds"]={Perk=function() return 0 end}
local Boost=req(node(SV.."BoostService")) local Item=req(node(SV.."ItemService"))
for _,id in {"GainsSupp","WheyIsolate"} do
  for k in pa do pa[k]=nil end
  local before=Boost.Gains(player)
  local ok=Item.StartBoost(player,id)
  print(string.format("BOOST %-12s receipt says granted=%s | EXP before x%.2f after x%.2f | timer=%s",id,tostring(ok),before,Boost.Gains(player),tostring(pa["Item_"..id])))
  Boost.SetPlayer(player,"Item_"..id,nil)
end

