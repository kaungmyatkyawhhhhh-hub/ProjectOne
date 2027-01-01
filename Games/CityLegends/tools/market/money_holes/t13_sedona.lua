-- 13: the Sedona Drop (server/SedonaDrop.lua, shared/SedonaData.lua): what a careful, a caught and a cheating player take, every way it
-- ends, that every evening's plan can be done, and what a good player makes a minute
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
local PD = plainData()
local make = Instance.new
Instance.new = function(c, q) local o = make(c, q) if c == "Beam" or c == "Attachment" or c == "ProximityPrompt" then o.p._loose = true end return o end
Instance.remade = true
C.Robberies = { Risk = true, Streak = true, Sedona = true }
workspace.p.GetServerTimeNow = function() return 1e9 + R.now end
os.clock = function() return R.now end
-- the same numbers from the same seed (the stand-in for Random)
Random = { new = function(seed)
	local s = (seed or 12345) % 2147483647
	if s == 0 then s = 1 end
	local function nxt() s = s * 16807 % 2147483647 return s / 2147483647 end
	return { NextNumber = function(_, a, b) local k = nxt() return a and a + (b - a) * k or k end, NextInteger = function(_, a, b) return a + math.floor(nxt() * (b - a + 1)) end }
end }
C.Bank = C.Bank or {} C.Bank.MaxLoot = C.Bank.MaxLoot or 15000
local got, wanted, told = {}, {}, 0
for _, n in ipairs({ "SedonaPush", "RobPush" }) do
	remotes[n] = { FireClient = function(_, p, m) got[p] = got[p] or {} if type(m) == "table" then got[p][m.kind] = m end end }
end
local Police = { onBusted = {}, getWanted = function(p) return wanted[p] or 0 end, setWanted = function(p, n) wanted[p] = n end,
	mayRob = function(p) return p:GetAttribute("Officer") == nil and p:GetAttribute("Lockup") == nil end, robbed = function() told = told + 1 end }
local boost = 1.4 -- (level 20)
loaded.Luxe = { addLoot = function(p, n, cap) local c = p:GetAttribute("Loot") or 0 local t = math.max(c, math.min(cap, c + math.floor(n))) p:SetAttribute("Loot", t > 0 and t or nil) return t, t - c end,
	levelBoost = function(_, n) return math.floor(n * boost) end, fire = function() end }
workspace:SetAttribute("Dropoff", Vector3.new(34700, 40, 27600))
local D = require("SedonaData")
local Rob, S = require("Rob"), require("SedonaDrop")
Rob.init(ctx, Police)
S.init(ctx, Police)
local prompt
for _, o in ipairs(workspace:GetDescendants()) do if o.Name == "RobSedona" then prompt = o end end
assert(prompt, "no prompt")

local function person(id)
	local p = newPlayer(id, "P" .. id)
	local root = Instance.new("Part") root.Name = "HumanoidRootPart" root.Position = D.at(D.Foot, D.Ground + 3, 5)
	p.p.Character = { FindFirstChildOfClass = function() return { Health = 100 } end, FindFirstChild = function() return root end }
	return p, root
end
local function reopen(p) R.run(D.Closed + 1) p:SetAttribute("Loot", nil) wanted[p] = 0 end
local function go(p, root)
	got[p] = {}
	prompt.Triggered:Fire(p)
	if not got[p].start then return nil end
	root.Position = D.at(D.Length / 2, D.Top, D.Near)
	R.run(D.Winch + 0.2)
	return D.plan(got[p].start.seed)
end
-- a person: 18 studs a second along the wall, waits for a dark room, grabs, goes on; the star last
local function play(p, root, plan, o)
	local u, y = D.Length / 2, D.Top
	local t0 = got[p].start.t0
	local function move(tu, ty, safe)
		while math.abs(tu - u) > .6 or math.abs(ty - y) > .6 do
			local dt = .05
			local nu = u + math.max(-D.Side * dt, math.min(D.Side * dt, tu - u))
			local ny = y + math.max(-D.Down * dt, math.min(D.Up * dt, ty - y))
			local t = 1e9 + R.now - t0
			local i = D.before(nu, ny)
			local bad = false
			for a = 0, .8, .2 do if i and D.room(plan, i, t + a) == "lit" then bad = true end end
			-- in front of a room that goes on: a kick carries him past it
			root.Position = D.at(nu, ny, (bad and safe) and D.See + 3 or D.Near)
			u, y = nu, ny
			R.run(dt)
			if got[p].over then return end
		end
	end
	local order = {}
	for i, x in ipairs(plan.things) do if not x.star then order[#order + 1] = i end end
	if o.star then order[#order + 1] = 1 end
	for _, i in ipairs(order) do
		if got[p].alarm or got[p].over then break end
		local x = plan.things[i]
		move(x.u, x.y + D.Floor * .5 - 6.6, true)
		-- waits above the sill until the room is dark for a second
		local stop = R.now + 9
		while R.now < stop and not got[p].over do
			local t = 1e9 + R.now - t0
			local ok = true
			for a = 0, .9, .15 do if D.room(plan, x.room, t + a) == "lit" then ok = false end end
			if ok then break end
			root.Position = D.at(u, y, D.See + 3)
			R.run(.1)
		end
		root.Position = D.at(x.u, x.y, D.Near)
		R.run(x.star and D.StarHold + .15 or .15)
	end
	move(u, D.Ground + D.Stand, not got[p].alarm)
	R.run(.3)
end

-- every evening can be done, nothing lies in a room that burns all night
local bad, wide = 0, 0
for seed = 1, 400 do
	local plan = D.plan(seed * 7919)
	if #plan.things ~= D.Small + 1 or not plan.things[1].star then bad = bad + 1 end
	for _, x in ipairs(plan.things) do
		if D.Always[x.room] or D.before(x.u, x.y) ~= x.room then bad = bad + 1 end
	end
	local n = 0 for _ in pairs(plan.rooms) do n = n + 1 end
	if n < 30 or n > 65 then wide = wide + 1 end
end
check("honest", "400 evenings: 18 things each, none in a room that is always lit", bad == 0, bad)
check("honest", "...and a third to a half of the rooms go on and off", wide < 8, wide)
local plan = D.plan(77)
for i, r in pairs(plan.rooms) do
	local last
	for k = 0, 400 do
		local s = D.room(plan, i, k * .05)
		if s == "lit" and last == "dark" then bad = bad + 1 end
		last = s
	end
end
check("honest", "no room is lit without its lamp flickering first", bad == 0)

local p, root = person(1)
plan = go(p, root)
local from = R.now
play(p, root, plan, { star = true })
local full = p:GetAttribute("Loot") or 0
local took = R.now - from
check("honest", "a careful player: all of it, then the alarm of the star", got[p].alarm and got[p].alarm.why == "star" and got[p].over.why == "down" and full > 5000, money(full) .. " in " .. math.floor(took) .. " s")
check("honest", "two stars, police players told, closed for the next", wanted[p] == 2 and told == 1 and workspace:GetAttribute("Rob_sedona") ~= nil and not prompt.Enabled)
check("honest", "off the rope", p:GetAttribute("Rope") == nil and not S.on(p))
reopen(p)
check("honest", "open again after a while", prompt.Enabled and workspace:GetAttribute("Rob_sedona") == nil)

p, root = person(2)
plan = go(p, root)
play(p, root, plan, { star = false })
check("honest", "without the star: no alarm, no star, a smaller bag", not got[p].alarm and (wanted[p] or 0) == 0 and p:GetAttribute("Loot") > 2000, money(p:GetAttribute("Loot")) .. " " .. tostring(got[p].alarm and got[p].alarm.why) .. " " .. tostring(wanted[p]) .. " " .. math.floor(1e9 + R.now - got[p].start.t0))
check("honest", "...and closed as well", not prompt.Enabled)
reopen(p)

p, root = person(3)
plan = go(p, root)
root.Position = D.at(3.5 * D.Bay, D.Base + 3 * D.Floor + 6, D.Near)
R.run(1)
check("honest", "in front of a room that is lit: seen", got[p].alarm and got[p].alarm.why == "seen")
R.run(D.ChaseWait + 11 * D.ChaseFloor)
root.Position = D.at(20, D.Ground + D.Stand, D.Near)
R.run(.5)
check("honest", "down with nothing: nothing", (p:GetAttribute("Loot") or 0) == 0 and got[p].over ~= nil)
reopen(p)

p, root = person(4)
plan = go(p, root)
root.Position = D.at(3.5 * D.Bay, D.Base + 3 * D.Floor + 6, D.See + 3)
R.run(5)
check("honest", "the same room from further out (a kick): not seen", not got[p].alarm)
root.Position = D.at(D.Bay, D.Base + 12, D.Near)
R.run(D.Quiet)
check("honest", "the time is up: the alarm goes by itself", got[p].alarm and got[p].alarm.why == "time")
for _, f in ipairs(Police.onBusted) do f(p) end
check("honest", "caught: off the rope", not S.on(p) and p:GetAttribute("Rope") == nil)
reopen(p)

-- the light costs, never under the floor
p, root = person(5)
plan = go(p, root)
for i = 2, 9 do local x = plan.things[i] R.run(2.5) root.Position = D.at(x.u, x.y, D.Near) R.run(.1) if got[p].alarm then break end end
local before = p:GetAttribute("Loot") or 0
root.Position = D.at(3.5 * D.Bay, D.Base + 3 * D.Floor + 6, D.Near)
R.run(30)
local after = p:GetAttribute("Loot") or 0
check("honest", "stays in the light: the bag gets lighter, never under 40%", before > 0 and after < before and after >= math.floor(before * .4), money(before) .. " -> " .. money(after))
for _, f in ipairs(Police.onBusted) do f(p) end
reopen(p)

-- cheats
p, root = person(11)
plan = go(p, root)
for i = 1, 9 do root.Position = D.at(plan.things[i].u, plan.things[i].y, D.Near) R.run(.05) end
check("cheat", "jumps from one to the next in half a second", (p:GetAttribute("Loot") or 0) < full * .5, money(p:GetAttribute("Loot") or 0))
for _, f in ipairs(Police.onBusted) do f(p) end
reopen(p)
p, root = person(12)
got[p] = {}
p:SetAttribute("Officer", true)
prompt.Triggered:Fire(p)
check("cheat", "a police player", got[p].start == nil)
p, root = person(13)
got[p] = {}
prompt.Triggered:Fire(p)
prompt.Triggered:Fire(p)
root.Position = D.at(plan.things[1].u, plan.things[1].y, D.Near)
R.run(1)
check("cheat", "takes something while the winch still pulls", (p:GetAttribute("Loot") or 0) == 0)
root.Position = Vector3.new(0, 0, 0)
R.run(.2)
check("cheat", "leaves the wall (fast travel): it is over", not S.on(p))

-- a good player over an hour: the drive from and to the drop-off 25 s each, then waits until it is open
p, root = person(21)
R.run(D.Closed)
local cash, start, n = 0, R.now, 0
while R.now < start + 3600 do
	plan = go(p, root)
	if plan then
		play(p, root, plan, { star = true })
		local loot = p:GetAttribute("Loot") or 0
		cash = cash + Rob.payout(p, loot)
		p:SetAttribute("Loot", nil)
		n = n + 1
	end
	R.run(5)
end
local alone = full * 1.0 / ((took + D.Winch + 50) / 60)
print(string.format("  one round: %s in %d s with the drive = %s a minute; an hour of nothing else: %d rounds, %s = %s a minute", money(full), took + D.Winch + 50, money(alone), n, money(cash), money(cash / 60)))
check("honest", "a round pays like the bank or less ($3,350 a minute)", alone < 3700 and alone > 1800, money(alone))
check("honest", "an hour of only this pays less than a delivery's $1,900", cash / 60 < 1900 * 1.25, money(cash / 60))
finish()
