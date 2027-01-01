-- 21: a real ATM of server/Crime with "The red pack": both buttons, the star, the closed time, somebody shoots it open meanwhile
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
plainData()
local make = Instance.new
Instance.new = function(c, q) local o = make(c, q) o.p._loose = true return o end
workspace.p.GetServerTimeNow = function() return 1e6 + R.now end
Random = { new = function(seed) local s = (seed or 4711) % 2147483647 if s == 0 then s = 1 end local function nxt() s = s * 16807 % 2147483647 return s / 2147483647 end nxt() nxt()
	return { NextNumber = function(_, a, b) local k = nxt() return a and a + (b - a) * k or k end, NextInteger = function(_, a, b) return a + math.floor(nxt() * (b - a + 1)) end } end }
loaded.Luxe = { fire = function() end, levelBoost = function(_, n) return n end } loaded.OnFoot = {}
loaded.Rob = { on = function(k) return k ~= "Base" end, letgo = function() end, shake = function() end, openLock = function() error("the old hand game opened") end,
	addLoot = function(p, n) local t = (p:GetAttribute("Loot") or 0) + n p:SetAttribute("Loot", t) return t, n end }
local CD = require("CrimeData")
-- a kit with one plain ATM; every clone is a new one
local function signal() local f = {} return { Connect = function(_, g) f[#f + 1] = g end, fire = function(...) for _, g in ipairs(f) do g(...) end end } end
local prompts = {}
local function prompt() local q = { Triggered = signal(), sig = signal(), on = true }
	return setmetatable({}, { __index = function(_, k) if k == "Enabled" then return q.on elseif k == "Clone" then return function() local c = prompt() c.copy = true return c end elseif k == "GetPropertyChangedSignal" then return function() return q.sig end end return q[k] end,
		__newindex = function(s, k, v) if k == "Enabled" then local was = q.on q.on = v if was ~= v then q.sig.fire() end else q[k] = v if k == "Parent" then prompts[#prompts + 1] = s end end end }) end
local old = Instance.new
Instance.new = function(c, q) if c == "ProximityPrompt" then return prompt() end return old(c, q) end
local function atm() local box = old("Part") box.Name = "Box"
	return { GetDescendants = function() return { box } end, FindFirstChild = function(_, n) return n == "Box" and box or nil end, PivotTo = function(_, cf) box.Position = cf.Position end, SetAttribute = function() end, GetAttribute = function() end } end
local kit = { FindFirstChild = function(_, n) return n == "ATM" and { Clone = atm } or nil end }
R.services.ServerStorage = { FindFirstChild = function(_, n) return n == "VenueKit" and kit or nil end, WaitForChild = function() return kit end }
workspace.p.Raycast = function() return nil end
local wanted = {}
local Police = { getWanted = function(p) return wanted[p] or 0 end, setWanted = function(p, n) wanted[p] = n end, mayRob = function(p) return not p:GetAttribute("Officer") end, officerSaw = function() end, bust = function() end }
local ok, err = pcall(require("Crime").init, ctx, Police)
check("honest", "the ATMs stand", ok and #prompts >= 2, err or #prompts)
if ok and #prompts >= 2 then
	local D = require("RedPackData")
	local function near(words) for _, q in ipairs(prompts) do if q.ActionText == words then return q end end end
	local quiet, rip = near("Open it quietly"), near("Rip it open: loud, more money")
	check("honest", "both buttons are there", quiet ~= nil and rip ~= nil)
	local a = CD.Atms[1]
	local p = newPlayer(1, "A") local root = old("Part") root.Position = a.pos + Vector3.new(0, 3, 0)
	p.p.Character = { FindFirstChildOfClass = function() return { Health = 100 } end, FindFirstChild = function() return root end }
	local cop = newPlayer(2, "Cop") cop:SetAttribute("Officer", 1) quiet.Triggered.fire(cop)
	check("cheat", "a police player can't", quiet.Enabled)
	quiet.Triggered.fire(p)
	check("honest", "quiet: no star, both buttons gone", (wanted[p] or 0) == 0 and not quiet.Enabled and not rip.Enabled)
	quiet.Triggered.fire(p) rip.Triggered.fire(p) check("cheat", "pressed again meanwhile: nothing", (wanted[p] or 0) == 0)
	for _ = 1, 400 do R.run(.1) end
	check("honest", "the notes are gone: the ATM is shut", workspace:GetAttribute("Rob_" .. a.id) ~= nil and not quiet.Enabled)
	local got = p:GetAttribute("Loot") or 0
	check("honest", "standing still pays less than the whole ATM", got < CD.Atm.Max, got)
	for _ = 1, CD.Atm.Closed * 2 + 4 do R.run(.5) end
	check("honest", "four minutes later it is open again, both buttons", quiet.Enabled and rip.Enabled and workspace:GetAttribute("Rob_" .. a.id) == nil)
	rip.Triggered.fire(p) check("honest", "loud: a star at once", wanted[p] == 1, wanted[p])
end
finish()
