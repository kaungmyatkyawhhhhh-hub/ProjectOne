-- 21: a real ATM of server/Crime with "The red pack": both buttons, the star, the closed time, somebody shoots it open meanwhile;
-- (1 Jan 2027) the money is in his cash the moment he has it: no bag
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
plainData()
local make = Instance.new
Instance.new = function(c, q) local o = make(c, q) o.p._loose = true return o end
workspace.p.GetServerTimeNow = function() return 1e6 + R.now end
Random = { new = function(seed) local s = (seed or 4711) % 2147483647 if s == 0 then s = 1 end local function nxt() s = s * 16807 % 2147483647 return s / 2147483647 end nxt() nxt()
	return { NextNumber = function(_, a, b) local k = nxt() return a and a + (b - a) * k or k end, NextInteger = function(_, a, b) return a + math.floor(nxt() * (b - a + 1)) end } end }
said = { worth = 0 } loaded.Guns = { on = function() return true end, target = function(box, o) said.guns = said.guns or {} table.insert(said.guns, o) end }
loaded.Luxe = { fire = function() end, levelBoost = function(_, n) return n end } loaded.OnFoot = {}
loaded.Rob = { on = function(k) return k ~= "Base" end, cap = function() return 15000 end, letgo = function() end, pocket = function(_, n) said.worth = said.worth + n return math.floor(n) end, pocketed = function(p, n, kind) said[p] = (said[p] or 0) + 1 said.sum, said.kind = n, kind end, openLock = function() error("the old hand game opened") end,
	addLoot = function() error("an ATM fills the bag") end }
local CD = require("CrimeData")
local starts
remotes.RedPackPush = { FireClient = function() end, FireAllClients = function(_, m) if m.kind == "start" then starts = m end end }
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
	local had = require("PlayerData").get(p).Cash
	quiet.Triggered.fire(p)
	check("honest", "quiet: no star, both buttons gone", (wanted[p] or 0) == 0 and not quiet.Enabled and not rip.Enabled)
	quiet.Triggered.fire(p) rip.Triggered.fire(p) check("cheat", "pressed again meanwhile: nothing", (wanted[p] or 0) == 0)
	for _ = 1, 400 do R.run(.1) end
	check("honest", "the notes are gone: the ATM is shut", workspace:GetAttribute("Rob_" .. a.id) ~= nil and not quiet.Enabled)
	local PD = require("PlayerData") local function cash(q) return PD.get(q).Cash end
	check("honest", "1 Jan: no bag for it", p:GetAttribute("Loot") == nil)
	check("honest", "standing still pays less than the whole ATM", cash(p) - had < CD.Atm.Max, cash(p) - had)
	check("honest", "what flew into his hands is in his cash, and told once", (cash(p) - had == 0 and said[p] == nil) or (said[p] == 1 and said.sum == cash(p) - had and said.kind == "atm"), cash(p) - had)
	for _ = 1, CD.Atm.Closed * 2 + 4 do R.run(.5) end
	check("honest", "four minutes later it is open again, both buttons", quiet.Enabled and rip.Enabled and workspace:GetAttribute("Rob_" .. a.id) == nil)
	rip.Triggered.fire(p) check("honest", "loud: a star at once", wanted[p] == 1, wanted[p])
	-- he runs after the notes: his cash grows while the ATM is still open
	local D2, before, grew, top = require("RedPackData"), cash(p), 0, 0
	local plan = starts and D2.plan(starts.seed, true)
	local t0, last = R.now, before
	for _ = 1, 900 do
		if workspace:GetAttribute("Rob_" .. a.id) then break end
		local t = R.now - t0
		for i, q in ipairs(plan.notes) do if not q.red then local x, z = D2.at(plan, q, t) if x and math.abs(t - q.t - D2.Air) < 0.6 then
			local w, h0 = D2.world(a.pos, a.face, x, 3, z), root.Position local d = w - h0 local m = d.Magnitude root.Position = m > 1.3 and h0 + d * (1.3 / m) or w break end end end
		R.run(.05)
		if cash(p) > last then grew = grew + 1 last = cash(p) end
	end
	check("honest", "every bundle is his at once: his cash went up bundle by bundle", grew >= 3, grew)
	check("honest", "the whole ATM is never more than one ATM", cash(p) - before <= CD.Atm.Max + 30, cash(p) - before)
	check("honest", "told once more, and he stays a criminal", said.sum == cash(p) - before and p:GetAttribute("Criminal") == true and p:GetAttribute("Loot") == nil)
	-- shot open by somebody else while he robs it: both have theirs, together not more than one ATM
	for _ = 1, CD.Atm.Closed * 2 + 4 do R.run(.5) end
	local x = newPlayer(3, "X") local hx, hp = cash(x), cash(p)
	root.Position = a.pos + Vector3.new(0, 3, 0) + a.face * 4
	rip.Triggered.fire(p) R.run(3)
	for _, g in ipairs(said.guns) do if g.at and (g.at() - a.pos).Magnitude < 12 then check("honest", "a full bag doesn't matter here", g.may(x) == true) g.hit(x, 1e6) break end end
	R.run(1)
	check("honest", "shot open: into the cash of who shot", cash(x) > hx and x:GetAttribute("Loot") == nil and x:GetAttribute("Criminal") == true, cash(x) - hx)
	check("cheat", "two at one ATM: not more than one ATM", (cash(x) - hx) + (cash(p) - hp) <= CD.Atm.Max * require("RobData").LoudPay + 30, (cash(x) - hx) + (cash(p) - hp))
end
finish()
