-- lune run test <MachineClient source file> : the real registering code (cut out of the file) in a fake gym where signals can
-- be lost and parts come late on purpose. Every case runs on the old text and on the text with edits.luau applied.
local fs, luau, process, R = require("@lune/fs"), require("@lune/luau"), require("@lune/process"), require("@lune/roblox")
local CF, V3 = R.CFrame, R.Vector3
local source = string.gsub(fs.readFile(process.args[1] or "MachineClient.luau"), "\r\n", "\n")
local edits = luau.load(fs.readFile("edits.luau"))()
local function apply(src, undo)
	for _, e in edits do
		if e[4] then continue end
		local old, new = e[2], e[3]
		if undo then old, new = new, old end
		local a, b = string.find(src, old, 1, true)
		assert(a, "not found: " .. e[1])
		assert(not string.find(src, old, b + 1, true), "found twice: " .. e[1])
		src = string.sub(src, 1, a - 1) .. new .. string.sub(src, b + 1)
	end
	return src
end
local fixed = apply(source)
assert(apply(fixed, true) == source, "undo does not give the old text back")
-- (lune's compiler stops at 200 local registers on the old text too, Studio's doesn't: only a real syntax error counts here)
local compiles, why = pcall(luau.compile, fixed, { optimizationLevel = 2 })
assert(compiles or string.find(tostring(why), "Out of local registers", 1, true), tostring(why))

local function cut(src, from, to)
	local a = assert(string.find(src, from, 1, true), "cut: " .. from)
	local b, c = string.find(src, to, a, true)
	assert(b, "cut end: " .. to)
	return string.sub(src, a, b - 1)
end
local function chunk(src)
	return table.concat({
		"local barRest, plateOffsets, posed, repState, stackRest = {}, {}, {}, {}, nil",
		"local bars = { moving = {}, travel = {}, placed = {}, animLoad = {}, propRest = {}, iron = { Flexing = function() return false end } }",
		"function bars.resetProps() end local YARD, current = {}, nil",
		"local function resetPose() end local function userCharacter(m) return m:GetAttribute('UserId') end",
		"local function startRep(m) repState[m] = {} W.reps[m] = (W.reps[m] or 0) + 1 end",
		"bars.alsoAdd = { function(m) W.added[m] = (W.added[m] or 0) + 1 end }",
		cut(src, "local function trackPlate(", "-- Weight stack machines"),
		"local function placeStack() end stackRest = {}",
		cut(src, "local STONE_R =", "function YARD.hand("),
		cut(src, "local function forgetMachine(", "-- (owner, 27 Oct: \"why im still lagging in fps\""),
		cut(src, if string.find(src, "bars.reg = {}", 1, true) then "bars.reg = {}" else "local function setupMachine(", "------------------------------------------------------------------------\n-- Input + session"),
		"return { offsets = plateOffsets, rest = barRest, posed = posed, forget = forgetMachine, bars = bars, step = function(m) if bars.register then bars.register(m, true, true) end end }",
	}, "\n")
end

-- the fake gym
local lost = false -- true: Roblox loses every signal
local function signal()
	local s = { list = {} }
	function s:Connect(f) local c = { f = f } s.list[c] = true return { Disconnect = function() s.list[c] = nil end } end
	function s:Fire(...) if lost then return end local l = {} for c in s.list do table.insert(l, c) end for _, c in l do if s.list[c] then c.f(...) end end end
	function s:Count() local n = 0 for _ in s.list do n += 1 end return n end
	return s
end
local function inst(name, class)
	local o, attr, sig = { Name = name, kids = {}, ChildAdded = signal(), DescendantAdded = signal(), DescendantRemoving = signal() }, {}, {}
	function o:IsA(c) return c == class end
	function o:GetAttribute(k) return attr[k] end
	function o:GetAttributeChangedSignal(k) sig[k] = sig[k] or signal() return sig[k] end
	function o:SetAttribute(k, v) if attr[k] ~= v then attr[k] = v self:GetAttributeChangedSignal(k):Fire() end end
	function o:FindFirstChild(n) for _, k in self.kids do if k.Name == n then return k end end return nil end
	function o:GetDescendants() local out = {} for _, k in self.kids do table.insert(out, k) for _, d in k:GetDescendants() do table.insert(out, d) end end return out end
	function o:IsDescendantOf(p) local x = self.Parent while x do if x == p then return true end x = x.Parent end return false end
	return setmetatable(o, { __index = function(t, k) return t:FindFirstChild(k) end })
end
local function put(o, parent)
	if o.Parent then table.remove(o.Parent.kids, table.find(o.Parent.kids, o)) end
	rawset(o, "Parent", parent)
	if parent then table.insert(parent.kids, o) parent.ChildAdded:Fire(o) local p = parent while p do p.DescendantAdded:Fire(o) p = p.Parent end end
end
local function part(name, y, parent) local p = inst(name, "BasePart") p.CFrame, p.Size = CF.new(0, y, 0), V3.new(1, 1, 1) if parent then put(p, parent) end return p end

local function world(src)
	lost = false
	local W = { reps = {}, added = {}, warns = 0, clock = 0 } W.player = inst("Player") rawset(W.player, "UserId", 1)
	local gym, tagged, came, loops = inst("Workspace"), {}, signal(), {}
	gym.BulkMoveTo = function(_, list, cfs) for i, p in list do p.CFrame = cfs[i] end end
	local CS = { GetTagged = function() local t = {} for m in tagged do table.insert(t, m) end return t end, GetInstanceAddedSignal = function() return came end }
	local tiers = {} for i = 1, 5 do tiers[i] = {} end
	local byId = { FlatBench = { load = "Bar", tiers = tiers }, PullUpBar = { load = "Load", tiers = tiers }, AtlasStone = { load = "Bar", tiers = tiers }, KegToss = { load = "Bar", tiers = tiers } }
	local G = setmetatable({ W = W, workspace = gym, CollectionService = CS, Machines = { ById = byId }, CFrame = CF, Vector3 = V3,
		Enum = { BulkMoveMode = { FireCFrameChanged = 1 } }, player = W.player, MuscleRig = { SetTraining = function() end }, warn = function() W.warns += 1 end,
		os = { clock = function() return W.clock end }, require = function() return { Other = function() end } end, Shared = { VFX = {} }, stackRest = {}, ReplicatedStorage = { GetAttribute = function() return W.off end },
		debug = debug, task = { spawn = function(f, ...) local co = coroutine.create(f) local ok, e = coroutine.resume(co, ...) if not ok then W.warns += 1 W.err = e end if coroutine.status(co) == "suspended" then table.insert(loops, co) end end,
			wait = function() coroutine.yield() end, delay = function() end } }, { __index = getfenv and getfenv() or _G })
	function W.machine(id, parts)
		local m = inst(id, "Model") m:SetAttribute("MachineId", id)
		if parts ~= false then W.fill(m) end
		put(m, gym) return m
	end
	function W.fill(m)
		part(if m.Name == "PullUpBar" then "Load" else "Bar", 3, m)
		local f = inst("Plates", "Folder") put(f, m) part("Plate", 3, f)
	end
	function W.tag(m) tagged[m] = true came:Fire(m) end
	function W.start() W.M = luau.load(chunk(src), { debugName = "MachineClient cut", environment = G, injectGlobals = true })() end
	function W.run(seconds) for _ = 1, seconds * 2 do W.clock += 0.5 for _, co in loops do if coroutine.status(co) == "suspended" then coroutine.resume(co) end end end end
	W.gym = gym
	function W.alive(m) -- set up, and a rep of somebody else starts exactly one rep
		if not W.M.rest[m] then return false end
		local was = lost lost = false
		local n = W.reps[m] or 0
		m:SetAttribute("UserId", 2) m:SetAttribute("Reps", (m:GetAttribute("Reps") or 0) + 1) m:SetAttribute("UserId", nil)
		lost = was
		return (W.reps[m] or 0) - n == 1
	end
	return W
end

local cases = {}
local function case(name, oldToo, f) table.insert(cases, { name, oldToo, f }) end
-- oldToo = true: the old text passes this one as well (nothing that worked may break)
case("everything there before the start", true, function(W) local m = W.machine("FlatBench") W.tag(m) W.start() return W.alive(m) end)
case("arrives later, signal comes", true, function(W) W.start() local m = W.machine("FlatBench") W.tag(m) return W.alive(m) end)
case("THE FAULT: 119 machines, 43 there, 76 arrive while signals are lost", false, function(W)
	local all = {} for i = 1, 43 do local m = W.machine("FlatBench") W.tag(m) all[i] = m end
	W.start() lost = true
	for i = 44, 119 do local m = W.machine(if i % 2 == 0 then "PullUpBar" else "FlatBench") W.tag(m) all[i] = m end
	lost = false W.run(1)
	local n = 0 for _, m in all do if W.alive(m) then n += 1 end end
	W.note = ("alive %d of 119, rescued %s"):format(n, tostring(W.player:GetAttribute("MachinesRescued"))) return n == 119 and W.player:GetAttribute("MachinesRescued") == 76
end)
case("bar and plates arrive late, those signals are lost", false, function(W) W.start() local m = W.machine("FlatBench", false) W.tag(m) lost = true W.fill(m) lost = false W.run(1) return W.alive(m) end)
case("the MachineId comes after the machine", false, function(W) W.start() local m = W.machine("PullUpBar") m:SetAttribute("MachineId", nil) W.tag(m) m:SetAttribute("MachineId", "PullUpBar") W.run(1) return W.alive(m) end)
case("one broken machine: the others work, it heals later", false, function(W)
	local bad = W.machine("AtlasStone") local good = W.machine("FlatBench") W.tag(bad) W.tag(good) W.start() -- (no Rides yet = an error in fitStone)
	W.run(1) local ok = W.alive(good) and W.warns <= 1
	local r = inst("Rides", "Folder") put(r, bad) part("Stone", 3, r) W.run(5)
	return ok and W.alive(bad) and bad:GetAttribute("StoneR") ~= nil
end)
case("a broken machine is not tried every half second", false, function(W) local bad = W.machine("AtlasStone") W.tag(bad) W.start() W.run(60) return W.warns == 1 and W.M.bars.regFail[bad].n <= 8 end)
case("stepping on a missed machine sets it up at once", false, function(W) W.start() lost = true local m = W.machine("PullUpBar") W.tag(m) W.M.step(m) lost = false return W.alive(m) end)
case("60 s of checks, step-ons and a second signal: still set up once", false, function(W) local m = W.machine("FlatBench") W.tag(m) W.start() W.run(60) W.M.step(m) W.tag(m) return W.alive(m) and (W.added[m] or 1) >= 1 end)
case("leaves and comes back (3 times): one listener, same bar place, lift not added twice", false, function(W)
	local m = W.machine("FlatBench") W.tag(m) W.start() m:SetAttribute("PlateLift", 0.4)
	local plate = m.Plates.Plate
	for _ = 1, 3 do put(m, nil) W.M.forget(m) W.run(1) put(m, W.gym) W.run(1) end
	return W.alive(m) and math.abs(m.Bar.CFrame.Y - 3.4) < 1e-4 and math.abs(plate.CFrame.Y - 3.4) < 1e-4 and m:GetAttributeChangedSignal("Reps"):Count() == 1
end)
case("bar and plates come back as new parts", false, function(W)
	local m = W.machine("FlatBench") W.tag(m) W.start() put(m.Bar, nil) put(m.Plates, nil) W.run(1) W.fill(m) W.run(1)
	m:SetAttribute("PlateLift", 0.4) return W.alive(m) and math.abs(m.Plates.Plate.CFrame.Y - 3.4) < 1e-4
end)
case("the lift is already set when a missed machine is set up", true, function(W)
	local m = W.machine("FlatBench") m:SetAttribute("PlateLift", 0.4) m.Plates.Plate.CFrame = CF.new(0, 3.4, 0) W.tag(m) W.start()
	m:SetAttribute("PlateLift", 0.6) return math.abs(m.Bar.CFrame.Y - 3.6) < 1e-4 and math.abs(m.Plates.Plate.CFrame.Y - 3.6) < 1e-4
end)
case("the stone and the keg keep their size after leaving and coming back", false, function(W)
	local good = true
	for id, name in { AtlasStone = "Stone", KegToss = "Cyl" } do
		local m = W.machine(id) local r = inst("Rides", "Folder") put(r, m) local s = part(name, 3, r) m:SetAttribute("Tier", 5) W.tag(m)
		if not W.M then W.start() end W.run(1)
		local size, y, bar = s.Size.X, s.CFrame.Y, m.Bar.CFrame.Y
		for _ = 1, 2 do put(m, nil) W.M.forget(m) put(m, W.gym) W.run(1) end
		good = good and W.alive(m) and size ~= 1 and math.abs(s.Size.X - size) < 1e-4 and math.abs(s.CFrame.Y - y) < 1e-4 and math.abs(m.Bar.CFrame.Y - bar) < 1e-4
	end
	return good
end)
case("goes away for good: no plate is remembered", true, function(W) -- (PlateClient destroys the plates after the machine left)
	local m = W.machine("FlatBench") W.tag(m) W.start() local p = m.Plates.Plate
	put(m, nil) W.M.forget(m) m.Plates.DescendantRemoving:Fire(p) return next(W.M.offsets) == nil
end)
case("a sled with a lift that changes while it is away stays on its bar", true, function(W)
	local m = W.machine("FlatBench") local r = inst("Rides", "Folder") put(r, m) local s = part("Sled", 3, r) W.tag(m) W.start()
	m:SetAttribute("PlateLift", 0.6) put(m, nil) W.M.forget(m) m:SetAttribute("PlateLift", 0.2) put(m, W.gym) W.run(1)
	return math.abs(m.Bar.CFrame.Y - 3.2) < 1e-4 and math.abs(s.CFrame.Y - 3.2) < 1e-4
end)
case("sled parts that come late ride along", false, function(W)
	local m = W.machine("FlatBench") local r = inst("Rides", "Folder") put(r, m) W.tag(m) W.start() local s = part("Sled", 3, r)
	m:SetAttribute("PlateLift", 0.5) return math.abs(s.CFrame.Y - 3.5) < 1e-4
end)
case("switch off: late bar and plates still work by their own signal", true, function(W) W.off = true W.start() local m = W.machine("FlatBench", false) W.tag(m) W.fill(m) return W.alive(m) end)
case("switch off: a missed machine still works once you step on it", false, function(W) W.off = true W.start() lost = true local m = W.machine("FlatBench") W.tag(m) lost = false W.run(5) local asleep = W.M.rest[m] == nil W.M.step(m) return asleep and W.alive(m) end)
case("a machine kept outside the map is left alone", true, function(W) local m = W.machine("FlatBench") W.start() put(m, nil) W.tag(m) W.run(2) return W.warns == 0 end)

case("a good start counts no rescue, stepping on a missed one counts 1", false, function(W)
	for _ = 1, 20 do W.tag(W.machine("FlatBench")) end W.start() for _ = 1, 20 do W.tag(W.machine("FlatBench")) end W.run(3)
	local zero = W.player:GetAttribute("MachinesRescued") == 0
	lost = true local m = W.machine("PullUpBar") W.tag(m) W.M.step(m) lost = false W.M.step(m) W.run(3)
	return zero and W.player:GetAttribute("MachinesRescued") == 1
end)

local bad = 0
for _, c in cases do
	local out = {}
	for i, src in { source, fixed } do
		local W = world(src)
		local ok, res = pcall(c[3], W)
		out[i] = ok and res == true
		out[i + 2] = if not ok then " (" .. tostring(res) .. ")" elseif W.note then " (" .. W.note .. ")" else ""
	end
	local right = out[2] and out[1] == c[2]
	if not right then bad += 1 end
	print(("%s  old %s%s | new %s%s | %s"):format(if right then "ok  " else "BAD ", if out[1] then "pass" else "FAIL", out[3], if out[2] then "pass" else "FAIL", out[4], c[1]))
end
print(#cases - bad .. " of " .. #cases .. " as expected; undo gives the old text back; the new text has no syntax error")
if bad > 0 then process.exit(1) end
