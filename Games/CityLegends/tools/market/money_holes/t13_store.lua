-- 13: the gun store and what a player carries (server/Guns): the first gun, one purchase for ever, what an arrest, a death, a car and a new side
-- take out of the bag, the built store's counter
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
debug.info = function() return "", 0 end
local PD = plainData()
C.Robberies = { Locks = true, Shutter = true, Risk = true, Streak = true, Truck = false }
C.Guns = { On = true, Cuffs = true }
workspace.p.GetServerTimeNow = function() return 1e9 + R.now end
os.clock = function() return R.now end
loaded.Activities = { isBusy = function() return false end }
loaded.HolyPlaces = { at = function(pos) return pos.X > 90000 end }
loaded.FirstDrive = { running = function() return false end }
local G = require("GunData") require("RobData")
G.Locker = Vector3.new(36000, 30, 20000)
CFrame = { new = function() return {} end, lookAt = function(p) return { Position = p } end, Angles = function() return {} end }
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "hotbar.lua")
local kit = { FindFirstChild = function(_, id) return id ~= "Crate" and id ~= "Handcuffs" and id ~= "cuffs" and { Clone = function() return kitTool(id) end } or nil end }
R.services.ServerStorage = { FindFirstChild = function(_, n) return n == "GunKit" and kit or nil end }
ctx.playerCars = Instance.new("Folder")
ctx.goals = { feature = function() end }
local got = {}
for _, n in ipairs({ "GunPush", "GunFx", "GunShot", "RobPush" }) do
	remotes[n] = { FireClient = function(_, p, m) if type(m) == "table" and rawget(m, "kind") then got[p] = got[p] or {} got[p][m.kind] = m end end, FireAllClients = function() end, OnServerEvent = R.signal() }
end
local Police = { onBusted = {}, getWanted = function() return 0 end, mayRob = function() return true end }
-- the built store: its counter is where he stands, wherever the lead put it
local SHOP = Vector3.new(35000, 40, 27000)
local map, marks, shop = Instance.new("Folder"), Instance.new("Folder"), Instance.new("Model")
marks.p.Name, shop.p.Name = "Landmarks", "GunStore"
local counter = Instance.new("Part") counter.p.Name = "Counter" counter.p.Position = SHOP
counter.Parent = shop shop.Parent = marks marks.Parent = map
C.mapRoot = function() return map end
local Guns = require("Guns")
require("Rob").init(ctx, Police) Guns.init(ctx, Police)
local function person(id, officer)
	local p = newPlayer(id, "P" .. id) got[p] = {}
	if officer then p:SetAttribute("Officer", 1) end
	R.services.Players.PlayerAdded:Fire(p)
	return p
end
local function call(p, ...) return remotes.GunCall.OnServerInvoke(p, ...) end
local function bag(p) return p:GetAttribute("GunBag") or "" end
local function same(p) local n = 0 for _ in bag(p):gmatch("[^,]+") do n = n + 1 end return #bagOf(p) + #p.Character.p._kids == n end -- (the words and the Tools agree)

local prompt = counter:FindFirstChild("GunStore")
check("honest", "the prompt hangs on the built counter, the mark on the map stands there, no old crate", prompt ~= nil and workspace:GetAttribute("GunCrate") == SHOP and workspace:FindFirstChild("GunCrate") == nil)
local p = person(1) body(p, SHOP)
check("honest", "a new player: an empty bar", bag(p) == "" and same(p))
prompt.Triggered:Fire(p) R.run(0.1)
check("honest", "his first time: the pistol, free, in his hand", p:GetAttribute("Gun") == "kite" and got[p].first and got[p].first.out == true and same(p) and PD.get(p).Guns.kite == true)
prompt.Triggered:Fire(p)
check("honest", "after that: the store's page, what he owns and what he carries", got[p].store ~= nil and got[p].store.state.own.kite == true and got[p].store.state.has.kite == true and got[p].store.state.own.stungun == nil and not got[p].store.locker)
PD.get(p).Cash = 300000
call(p, "pick", "monsoon") call(p, "pick", "cicada")
check("honest", "buys two: the last one is in his hand", bag(p) == "kite,monsoon,cicada" and p:GetAttribute("Gun") == "cicada" and same(p), bag(p))
local cash = PD.get(p).Cash
p.Character.hum:UnequipTools()
check("honest", "puts it away: his hand is empty, the bag as before", p:GetAttribute("Gun") == nil and bag(p) == "kite,monsoon,cicada" and same(p))
press(p, "monsoon", got) noBody(p) R.run(1)
check("honest", "into his car: nothing in the hand, he still carries them", p:GetAttribute("Gun") == nil and bag(p) == "kite,monsoon,cicada")
body(p, Vector3.new(0, 0, 0)) R.run(1.5)
check("honest", "out again: a new body, all three, once each, in order", same(p) and #bagOf(p) == 3 and bagOf(p)[1].ToolTip == "Kite" and bagOf(p)[3].ToolTip == "Cicada")
p:FindFirstChild("Backpack"):Destroy() local b = Instance.new("Backpack") b.p.Name = "Backpack" b.Parent = p
noBody(p) body(p, Vector3.new(0, 0, 0)) local late = p:FindFirstChild("Backpack") late:Destroy() b = Instance.new("Backpack") b.p.Name = "Backpack" b.Parent = p R.run(1.5)
check("honest", "should Roblox change the bag a moment later: they are there within a second", same(p) and #bagOf(p) == 3, #bagOf(p))
press(p, "monsoon", got)
p:SetAttribute("Lockup", 5) R.run(0.1)
check("honest", "arrested: nothing carried, everything still his", bag(p) == "" and same(p) and p:GetAttribute("Gun") == nil and PD.get(p).Guns.monsoon and PD.get(p).Guns.cicada)
body(p, SHOP) check("cheat", "locked up: the store gives nothing", call(p, "all").ok == false and call(p, "pick", "monsoon").ok == false)
p:SetAttribute("Lockup", nil)
check("honest", "free again: TAKE ALL, no cash", call(p, "all").ok == true and bag(p) == "kite,monsoon,cicada" and PD.get(p).Cash == cash and same(p))
p.Character.hum.Died:Fire() R.run(0.1)
check("honest", "died: nothing carried, everything still his", bag(p) == "" and same(p) and PD.get(p).Guns.monsoon)
check("honest", "TAKE one", call(p, "pick", "monsoon").out == true and bag(p) == "monsoon" and PD.get(p).Cash == cash)
body(p, Vector3.new(95000, 0, 0)) R.run(1)
check("honest", "walks to a pagoda with it: away, and he is told", p:GetAttribute("Gun") == nil and got[p].holy ~= nil and same(p))
got[p].holy = nil check("cheat", "takes it out there", press(p, "monsoon", got) == "holy" and p:GetAttribute("Gun") == nil and #p.Character.p._kids == 0)
p:SetAttribute("Officer", 1) R.run(0.1)
check("honest", "joins the police: handcuffs and pistol only", bag(p) == "cuffs,kite" and same(p), bag(p))
p:SetAttribute("Officer", 2) R.run(0.1) check("honest", "a better rank takes nothing", bag(p) == "cuffs,kite")
body(p, SHOP) call(p, "pick", "stungun") p:SetAttribute("Officer", 3) R.run(0.1)
check("honest", "...nor what he took", bag(p) == "cuffs,kite,stungun" and same(p), bag(p))
p.Character.hum.Died:Fire() R.run(0.1) check("honest", "a police player who died keeps the two of his job", bag(p) == "cuffs,kite" and same(p))
p = rejoin(p) R.services.Players.PlayerAdded:Fire(p) body(p, SHOP)
check("honest", "comes back another day as a robber: empty bag, TAKE ALL works, not the stun gun", bag(p) == "" and call(p, "all").ok and bag(p) == "kite,monsoon,cicada", bag(p))
finish()
