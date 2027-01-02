-- 14: the guns are off and only the handcuffs are there (Config.Guns as players have it live): they alone stand in Roblox's item bar
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
debug.info = function() return "", 0 end
local PD = plainData()
C.Robberies = { Locks = true, Shutter = true, Risk = true, Streak = true, Truck = false }
C.Guns = { On = false, Cuffs = true }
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
local caught = 0
Police.getWanted = function(p) return p:GetAttribute("Officer") and 0 or 2 end
local map, marks, shop = Instance.new("Folder"), Instance.new("Folder"), Instance.new("Model")
marks.p.Name, shop.p.Name = "Landmarks", "GunStore"
shop.Parent = marks marks.Parent = map
C.mapRoot = function() return map end
local Guns = require("Guns")
require("Rob").rootOf = function(p) return p.p.Character and p.p.Character.root or cars[p] and cars[p].PrimaryPart end
Guns.onCuffed = function() caught = caught + 1 end
Guns.init(ctx, Police)
local function person(id, officer)
	local p = newPlayer(id, "P" .. id) got[p] = {}
	if officer then p:SetAttribute("Officer", 1) end
	R.services.Players.PlayerAdded:Fire(p)
	return p
end
local function call(p, ...) return remotes.GunCall.OnServerInvoke(p, ...) end
local function bag(p) return p:GetAttribute("GunBag") or "" end
local function same(p) local n = 0 for _ in bag(p):gmatch("[^,]+") do n = n + 1 end return #bagOf(p) + #p.Character.p._kids == n end -- (the words and the Tools agree)

check("honest", "the built gun store is taken out of a server without guns", #marks:GetChildren() == 0)
local cop, thief = person(1, true), person(2)
local function vel(p) p.Character.root.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end
body(cop, Vector3.new(0, 0, 0)) body(thief, Vector3.new(5, 0, 0)) vel(cop) vel(thief)
check("honest", "the police player: handcuffs, nothing else", bag(cop) == "cuffs" and same(cop) and bagOf(cop)[1].TextureId == G.Icons.cuffs and bagOf(cop)[1].CanBeDropped == false, bag(cop))
check("honest", "everybody else: an empty bar; no store, no locker, no mark", bag(thief) == "" and same(thief) and workspace:FindFirstChild("GunLocker") == nil and workspace:GetAttribute("GunCrate") == nil)
body(cop, G.Store) PD.get(cop).Cash = 1e6
check("cheat", "asks for guns all the same", call(cop, "pick", "kite").ok == false and call(cop, "all").ok == false and bag(cop) == "cuffs" and PD.get(cop).Cash == 1e6)
local who = thief
local function cuffUp() call(cop, "hold", who) R.run(1) remotes.GunShot.OnServerEvent:Fire(cop, Vector3.new(1, 0, 0)) end
body(cop, Vector3.new(0, 0, 0))
check("honest", "they come out", press(cop, "cuffs", got) == true) R.run(1)
cuffUp() R.run(1.2)
check("honest", "...and arrest", caught == 1)
-- a wanted driver (1 Jan): out of the car first, then the cuffs
cop:SetAttribute("Officer", 1) R.run(.2) press(cop, "cuffs", got) R.run(1)
local bad2 = person(3) bad2.p.Character = false
local function car(x, v) cars[bad2] = cars[bad2] or newCar("c") cars[bad2].PrimaryPart.Position = Vector3.new(x, 0, 0) cars[bad2].PrimaryPart.AssemblyLinearVelocity = Vector3.new(v, 0, 0) end
body(thief, Vector3.new(900, 0, 0)) vel(thief)
local function click() R.run(1) who = bad2 got[bad2] = {} got[cop] = {} cuffUp() R.run(.1) end
caught = 0
car(10, 40) click() check("honest", "he drives past: no hand on him", got[bad2].pulled == nil and caught == 0)
car(40, 0) click() check("honest", "stands 40 studs away: too far", got[bad2].pulled == nil)
car(10, 0) click() check("honest", "his car stands beside the officer: both hear it", got[bad2].pulled ~= nil and got[cop].pulling ~= nil and caught == 0)
car(12, 30) R.run(1.2) check("honest", "drives off in time: free", got[bad2].out == nil and caught == 0)
R.run(3) car(10, 0) click() R.run(1) check("honest", "stays: out of the car, no arrest yet", got[bad2].out ~= nil and caught == 0)
body(bad2, Vector3.new(5, 0, 0)) vel(bad2) cars[bad2] = nil R.run(.4)
cuffUp() R.run(1.2) check("honest", "stands there: the cuffs", caught == 1, caught)
bad2.p.Character = false car(10, 0) caught = 0 click() R.run(5) check("cheat", "his game doesn't let him out: arrested where he sits", caught == 1, caught)
cars[bad2] = nil body(bad2, Vector3.new(900, 0, 0)) vel(bad2) body(cop, Vector3.new(0, 0, 0)) vel(cop)
cop:SetAttribute("Officer", nil) R.run(0.1)
check("honest", "quits: they go back", bag(cop) == "" and cop:GetAttribute("Gun") == nil and same(cop))
finish()
