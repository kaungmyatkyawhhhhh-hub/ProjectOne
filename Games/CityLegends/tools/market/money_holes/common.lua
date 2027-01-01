-- common.lua: what every test here shares. The Roblox stand-in, a require for the converted modules, players, cars, and
-- check(kind, words, ok, detail) lines. kind "cheat" = fails on the code before the fix; "honest" = must pass on both
local DIR = arg[1]
R = dofile(arg[2])

-- Luau's own rules for numbers that aren't one (measured in Studio, 24 Dec)
math.clamp = function(v, a, b) assert(a <= b, "max must be greater than or equal to min") if v < a then return a elseif v > b then return b end return v end
math.max = function(a, ...) for _, b in ipairs({ ... }) do if b > a then a = b end end return a end
math.min = function(a, ...) for _, b in ipairs({ ... }) do if b < a then a = b end end return a end
local floor = math.floor
math.floor = function(v) if v ~= v or v == math.huge or v == -math.huge then return v end return floor(v) end
warn = function() end

loaded = {}
function require(name)
	if loaded[name] ~= nil then return loaded[name] end
	local f = assert(io.open(DIR .. "/" .. name .. ".lua"), "no module " .. tostring(name))
	local text = f:read("a") f:close()
	local keep = script
	script = { Parent = keep.Parent, Name = name, WaitForChild = keep.WaitForChild, FindFirstChild = keep.FindFirstChild }
	loaded[name] = assert(load(text, "@" .. name))()
	script = keep
	return loaded[name]
end
R.services.RunService.IsServer = function() return true end
C = require("Config")
C.activeMap = function() return "Yangon" end -- (the live map)
C.monacoOnly = function() return true end

players = {}
function newPlayer(id, name)
	local p = Instance.new("Player")
	p.p._loose = false
	for k, v in pairs({ UserId = id, DisplayName = name, Character = false }) do p.p[k] = v end
	p.p.Name = name
	p.p.IsFriendsWith = function() return false end
	p.p.RequestStreamAroundAsync = function() end
	p.Parent = R.services.SoundService
	players[#players + 1] = p
	return p
end
R.services.Players.GetPlayers = function() return players end
R.services.Players.GetPlayerByUserId = function(_, id) for _, p in ipairs(players) do if p.UserId == id then return p end end end
-- leaves and comes back: a new Player with the same UserId
function rejoin(p)
	for i, q in ipairs(players) do if q == p then table.remove(players, i) end end
	R.services.Players.PlayerRemoving:Fire(p)
	p.Parent = nil
	return newPlayer(p.UserId, p.Name)
end

-- cash only, as PlayerData does it (t6 uses the real module)
function plainData()
	local cash = {}
	local PD = {}
	function PD.get(p) cash[p.UserId] = cash[p.UserId] or { Cash = 0, Level = 20, Owned = {} } return cash[p.UserId] end
	function PD.addCash(p, n) local d = PD.get(p) d.Cash = math.max(0, math.floor(d.Cash + n)) end
	function PD.save() return true end
	function PD.saveSoon() end
	loaded.PlayerData = PD
	return PD
end

-- a car: the server sees Position and the speed; at(car, place, speed)
function newCar(id)
	local at = {}
	return { Parent = true, at = at, PrimaryPart = { Position = Vector3.new(0, 0, 0), AssemblyLinearVelocity = Vector3.new(0, 0, 0) }, GetAttribute = function(_, k) if k == "CarId" then return id end return at[k] end, SetAttribute = function(_, k, v) at[k] = v end }
end
function at(car, pos, sps)
	car.PrimaryPart.Position = pos
	car.PrimaryPart.AssemblyLinearVelocity = Vector3.new(sps or 0, 0, 0)
end

-- the ctx Main.server gives its modules; cars[player], remotes[name], xp[userId]
cars, remotes, xp, notes = {}, {}, {}, {}
ctx = {
	track = setmetatable({}, { __index = function() return function() end end }), -- (Analytics: does nothing here)
	remote = function(_, name) remotes[name] = remotes[name] or { FireClient = function() end, FireAllClients = function() end, OnServerEvent = R.signal() } return remotes[name] end,
	getCar = function(p) return cars[p] end,
	isTowing = function() return false end,
	note = function(p, k, n) notes[k] = (notes[k] or 0) + n end,
	grantXp = function(p, n) xp[p.UserId] = (xp[p.UserId] or 0) + n end,
	dropPart = function() end,
	despawn = function() end,
}

local bad = 0
function check(kind, words, ok, detail)
	if not ok then bad = bad + 1 end
	print(string.format("  %s  %-6s %s%s", ok and "ok  " or "FAIL", kind, words, detail and ("  [" .. tostring(detail) .. "]") or ""))
end
function info(words) print("        " .. words) end
function finish() os.exit(bad == 0 and 0 or 1, true) end
function money(n) local s = tostring(math.floor(n + 0.5)) while true do local k s, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2") if k == 0 then return "$" .. s end end end
function flat(a, b) return math.sqrt((a.X - b.X) ^ 2 + (a.Z - b.Z) ^ 2) end

-- (1 Jan: server/RobStates puts a folder into ReplicatedStorage)
if not rawget(R.services.ReplicatedStorage, "p") then rawset(R.services.ReplicatedStorage, "p", Instance.new("Folder").p) end
