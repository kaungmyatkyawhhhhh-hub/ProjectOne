-- 17: the criminal base (server/CriminalBase.lua, shared/BaseData.lua) with the real Rob and the real step of Crime's rules by attribute:
-- who opens the doors, when he is hidden, what a bag earns more, the trophies, and that nobody starts there to run from the police
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
local PD = plainData()
local get = PD.get
PD.get = function(p) local d = get(p) d.Loaded = true return d end
local make = Instance.new
Instance.new = function(c, q) local o = make(c, q) if c == "ProximityPrompt" or c == "RemoteEvent" then o.p._loose = true end return o end
C.Robberies = { Risk = true, Streak = true }
workspace.p.GetServerTimeNow = function() return 1e9 + R.now end
loaded.Luxe = { addLoot = function(p, n, cap) local c = p:GetAttribute("Loot") or 0 local t = math.max(c, math.min(cap, c + math.floor(n))) p:SetAttribute("Loot", t > 0 and t or nil) return t, t - c end, levelBoost = function(_, n) return n end, fire = function() end }
local said = {}
for _, n in ipairs({ "BaseEvent", "RobPush", "RobCall" }) do remotes[n] = { FireClient = function(_, p, m) said[#said + 1] = m end } end
local B = require("BaseData")
local marks, base = Instance.new("Folder"), Instance.new("Model")
marks.Name, base.Name = "Landmarks", "CriminalBase"
marks.Parent, base.Parent = workspace, marks
for _, n in ipairs({ "DoorWall1", "DoorWall2", "Lookout1", "Lookout2", "HomeSpot" }) do local p = Instance.new("Part") p.Name = n p.Parent = base end
C.mapRoot = function() return workspace end
local fleet = Instance.new("Folder")
ctx.playerCars = { GetChildren = function() local t = {} for _, c in pairs(cars) do t[#t + 1] = c end return t end }
ctx.spawnAt = {}
local Police = { onBusted = {}, getWanted = function(p) return p:GetAttribute("Wanted") or 0 end, mayRob = function() return true end }
local Rob, Base = require("Rob"), require("CriminalBase")
CFrame = { lookAt = function(p, q) return { Position = p, look = q } end }
Rob.init(ctx, Police)
Base.init(ctx)
local prompt
for _, o in ipairs(base:GetDescendants()) do if o.Name == "BaseHome" then prompt = o end end
local function driver(id, x, z)
	local p = newPlayer(id, "B" .. id)
	local c = newCar("kio_ev6")
	c.IsA = function() return true end
	cars[p] = c
	function p.p.put(_, px, pz) c.PrimaryPart.Position = B.from(px, 2, pz) end
	p:put(x, z)
	return p
end
local function open(i) return workspace:GetAttribute("BaseDoor" .. i) == true end
local function wall(i) return base:FindFirstChild("DoorWall" .. i).CanCollide end

local a = driver(1, -52, 60)
R.run(1)
check("honest", "a new player: his first bag is still to come", a:GetAttribute("BaseNew") == true and a:GetAttribute("BaseBags") == "")
check("cheat", "somebody who did nothing: the door stays shut", not open(1) and wall(1) ~= false)
a:SetAttribute("Criminal", true)
R.run(.3)
check("honest", "a robber 38 studs before it: it opens, the wall is away", open(1) and wall(1) == false and not open(2))
a:put(-52, 22) R.run(5)
check("honest", "it never shuts on a car in the doorway", open(1))
a:SetAttribute("Wanted", 2)
a:put(0, 5) R.run(.5)
check("honest", "door still open: not hidden yet", a:GetAttribute("BaseSafe") == nil)
R.run(1.5)
check("honest", "shut behind him: hidden, the stars run faster", not open(1) and a:GetAttribute("BaseSafe") == "cool", a:GetAttribute("BaseSafe"))
-- seen by police just before
local cop = driver(9, -52, 200)
cop:SetAttribute("Officer", true)
a:put(-52, 60) a:SetAttribute("CopNear", true) R.run(1)
a:put(0, 5) a:SetAttribute("CopNear", nil) R.run(2)
check("cheat", "police saw him go in: hidden, but his stars stand still", a:GetAttribute("BaseSafe") == "wait", a:GetAttribute("BaseSafe"))
R.run(B.Wait)
check("honest", "...for " .. B.Wait .. " seconds", a:GetAttribute("BaseSafe") == "cool")
cop:put(-52, 40) R.run(3)
check("cheat", "a police player before the door: it stays shut", not open(1))
check("honest", "...and the lamp inside turns red", workspace:GetAttribute("BaseCop1") == true and workspace:GetAttribute("BaseCop2") ~= true)
a:put(-52, 12) R.run(.3) check("honest", "from inside it opens", open(1))
cop:put(0, -5) a:put(20, 5) R.run(4)
check("cheat", "a police player inside with him: nobody is hidden", a:GetAttribute("BaseSafe") == nil)
a:put(300, 300) cop:put(52, 10) R.run(.5)
check("honest", "a police player inside gets out by himself", open(2))
cop:SetAttribute("Criminal", true) cop:SetAttribute("Loot", 5) cop:put(-52, 40) R.run(3)
check("cheat", "...and can't open it from outside, whatever he did before", not open(1))
cop:SetAttribute("Loot", nil) cop:put(900, 900) R.run(2)

-- the bag
local function bag(p, n, kind) Rob.addLoot(p, n, 15000, false, kind) return Rob.payout(p, p:GetAttribute("Loot")) end
Rob.breakStreak(a) a:put(500, 500)
local cash, lines = bag(a, 4000, "bank")
check("honest", "at another drop-off: as always", cash == 4000 and lines.home == 0 and a:GetAttribute("BaseNew") == true, cash)
Rob.breakStreak(a) a:put(0, 0)
cash, lines = bag(a, 4000, "bank")
check("honest", "in the base: a tenth more", cash == 4400 and lines.home == 400, cash)
Rob.breakStreak(a)
cash, lines = bag(a, 15000, "gems")
check("cheat", "a full bag: never more than $1,000 on top", lines.home == 1000 and cash == 16000, lines.home)
check("honest", "the trophies count, saved", a:GetAttribute("BaseBags") == "bank=1;gems=1" and PD.get(a).Base.Kinds.gems == 1 and a:GetAttribute("BaseNew") == nil, a:GetAttribute("BaseBags"))
local paid = 0
for _ = 1, 40 do Rob.breakStreak(a) paid = paid + (bag(a, 15000, "bank")) end
local limit = require("RobData").Hour
check("cheat", "forty full bags in an hour: the bonus counts in the hour's limit", paid + 24400 <= limit + 40 * 1600, money(paid + 24400) .. " of " .. money(limit) .. " and a tenth after it")
check("honest", "gold from fifty on, bronze from one", B.rank(50) == 3 and B.rank(49) == 2 and B.rank(1) == 1 and B.rank(0) == 0)

-- where he starts
prompt.Triggered:Fire(a) a:SetAttribute("Wanted", 0)
check("honest", "he asked for it: he starts here", a:GetAttribute("BaseHome") == true and Base.carStart(a) ~= nil and Base.footStart(a) ~= nil)
a:SetAttribute("Loot", 100) check("cheat", "with a bag he doesn't", Base.carStart(a) == nil and Base.footStart(a) == nil) a:SetAttribute("Loot", nil)
a:SetAttribute("Wanted", 1) check("cheat", "with a star no new car in here", Base.carStart(a) == nil)
a:SetAttribute("CopNear", true) check("cheat", "a police player close by: he doesn't get up here", Base.footStart(a) == nil) a:SetAttribute("CopNear", nil) a:SetAttribute("Wanted", 0)
a:SetAttribute("Officer", true) check("cheat", "a police player never starts here", Base.carStart(a) == nil and Base.footStart(a) == nil) a:SetAttribute("Officer", nil)
local p2, p3 = driver(2, 61, -11), driver(3, 71.5, -11)
check("honest", "both bays taken: no car on top of a car", Base.carStart(a) == nil)
prompt.Triggered:Fire(cop)
check("cheat", "a police player can't choose it", cop:GetAttribute("BaseHome") == nil)
prompt.Triggered:Fire(a)
check("honest", "and off again", a:GetAttribute("BaseHome") == nil and Base.footStart(a) == nil)
finish()
