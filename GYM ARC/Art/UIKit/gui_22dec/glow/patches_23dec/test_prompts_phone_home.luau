-- Offline: lune run test_prompts_phone_home.luau <place folder> <this folder>. Runs the real patch 4 on the saved scripts, then the game's own changed
-- lines, before and after. HOME and Genetics run on the real gym's part boxes (geo.json in the place folder).
local fs, luau, process, serde, R = require("@lune/fs"), require("@lune/luau"), require("@lune/process"), require("@lune/serde"), require("@lune/roblox")
local D, HERE = process.args[1] .. "/", process.args[2] .. "/"
local Vector3, Vector2, CFrame, UDim2 = R.Vector3, R.Vector2, R.CFrame, R.UDim2
local function script(n, name, kids)
	local s = { Name = name, Source = fs.readFile(D .. "src/" .. n .. ".luau") }
	s.GetFullName = function() return name end
	for k, v in kids or {} do s[k] = v end
	return s
end
local S = { bus = script(336, "UIBus"), key = script(26, "MachineKeyClient"), story = script(103, "StoryClient"), guide = script(68, "GuideClient"), dex = script(358, "CoachDialog"),
	skip = script(362, "SkipPill"), pc2 = script(211, "ProgressClient.Round2"), rc2 = script(340, "RightColumn.Round2"), top = script(341, "TopBar"), walk = script(411, "GlowWalk"), stats = script(38, "StatsLabelsClient"),
	home = script(105, "HomeClient"), genes = script(18, "GeneticsClient") }
S.pc, S.rc = script(35, "ProgressClient", { Round2 = S.pc2 }), script(339, "RightColumn", { Round2 = S.rc2 })
local old = {}
for k, s in S do old[k] = s.Source end
local made = nil
local UI = { UIBus = S.bus, CoachDialog = S.dex, SkipPill = S.skip, RightColumn = S.rc, TopBar = S.top, GlowWalk = S.walk, FindFirstChild = function() return made end }
local env = { game = { StarterPlayer = { StarterPlayerScripts = { MachineKeyClient = S.key, StoryClient = S.story, GuideClient = S.guide, ProgressClient = S.pc, StatsLabelsClient = S.stats, HomeClient = S.home,
	GeneticsClient = S.genes } }, ReplicatedStorage = { Shared = { UI = UI } } }, Instance = { new = function() made = {} return made end },
	loadstring = function(s) local ok, f = pcall(luau.compile, s, { optimizationLevel = 0, debugLevel = 0 }) return if ok then f else nil, f end }
local patch = fs.readFile(HERE .. "4_prompts_phone_home.luau")
print(luau.load(patch, { environment = env })())
assert(not pcall(function() luau.load(patch, { environment = env })() end), "a second run must stop")
if fs.isFile(HERE .. "check_prompts_phone_home.luau") then luau.compile(fs.readFile(HERE .. "check_prompts_phone_home.luau")) end

local bad = 0
local function say(what, before, after)
	print(what, "before " .. (if before then "PASS" else "FAIL"), "after " .. (if after then "PASS" else "FAIL"))
	if before or not after then bad += 1 end
end
local function keep(what, before, after) print(what, if before and after then "same, PASS" else "FAIL") if not (before and after) then bad += 1 end end
local function part(src, from, to)
	local a = assert(src:find(from, 1, true), from)
	local _, b = src:find(to, a, true)
	return src:sub(a, assert(b, to))
end
local function run(src, e) return luau.load(src, { environment = e }) end
-- a mock gui object: children by name
local function gui(t)
	t.Visible, t.Enabled = t.Visible ~= false, t.Enabled ~= false
	t.IsA = function(_, c) return c == "GuiObject" or c == "ScreenGui" or c == "LayerCollector" end
	t.kids = t.kids or {}
	t.FindFirstChild = function(self, n, deep)
		if self.kids[n] then return self.kids[n] end
		if deep then for _, k in self.kids do local f = k:FindFirstChild(n, true) if f then return f end end end
		return nil
	end
	for n, k in t.kids do t[n], k.Parent, k.Name = k, t, n end
	return t
end

-- 1. Dex's box and the prompts: the real MomentOn, asked the way MachineKeyClient and StoryClient ask
local function momentOn(src, open, ask)
	local pg = gui({ kids = { [open] = gui({ kids = { Root = gui({ kids = if open == "Settings" then {} else { CoachDialog = gui({}) } }) } }) } })
	local me = { GetAttribute = function(_, n) return n == "WindowOpen" and open == "Settings" or nil end, FindFirstChild = function() return pg end }
	local e = { UIBus = { MomentGuis = {} }, os = os, workspace = {}, Enum = { CameraType = {} }, typeof = typeof, ipairs = ipairs, game = { GetService = function() return { LocalPlayer = me } end } }
	run(part(src, "function UIBus.MomentOn(", "\n\treturn false\nend"), e)()
	return run("return " .. ask, e)()
end
local function asks(src) return src:match("UIBus%.InTutorial%(%) and (UIBus%.MomentOn%(.-%))") end
local story = function(src) return src:match("not dying%[id%] and not (UIBus%.MomentOn%(.-%))\n") end
for _, g in { "Guide", "Tour", "CoralTrainers" } do
	say("machine key while Dex talks (" .. g .. ")", not momentOn(old.bus, g, asks(old.key)), not momentOn(S.bus.Source, g, asks(S.key.Source)))
	say("boss prompt while Dex talks (" .. g .. ")", not momentOn(old.bus, g, story(old.story)), not momentOn(S.bus.Source, g, story(S.story.Source)))
	keep("offers still wait for Dex (" .. g .. ")", momentOn(old.bus, g, "UIBus.MomentOn()"), momentOn(S.bus.Source, g, "UIBus.MomentOn()"))
end
keep("no key over an open window", momentOn(old.bus, "Settings", asks(old.key)), momentOn(S.bus.Source, "Settings", asks(S.key.Source)))

-- 2. the key above the item bar (phone 844x390: slots 44 px, 10 px from the bottom)
local function keyBottom(src, x, y, dex)
	local block = part(src, "\ty = math.clamp(y, view.Y * 0.18", "\tlocal target = Vector2.new(x, y)")
	local bar = gui({ AbsolutePosition = Vector2.new(400, 336), AbsoluteSize = Vector2.new(44, 44) })
	local e = { math = math, Vector2 = Vector2, view = Vector2.new(844, 390), gui = { AbsolutePosition = Vector2.new(0, 0) }, x = x, y = y, playerGui = gui({ kids = { Hotbar = gui({ kids = { Slots = bar } }),
			Guide = if dex then gui({ kids = { Root = gui({ kids = { CoachDialog = gui({ AbsolutePosition = Vector2.new(123, 68), AbsoluteSize = Vector2.new(380, 78) }) } }) } }) else nil } }), ipairs = ipairs,
		holder = { AbsoluteSize = Vector2.new(120, 96), Size = UDim2.fromOffset(120, 96), AnchorPoint = Vector2.new(0.5, 0.3) }, keyButton = { Size = UDim2.fromOffset(66, 66) } }
	return run(block:gsub("local target = ", "return ") , e)().Y - 96 * 0.3 + 66 + 4 + 28
end
say("phone: key and its word clear of the shake", keyBottom(old.key, 420, 330) <= 336, keyBottom(S.key.Source, 420, 330) <= 336)
assert(keyBottom(old.key, 200, 330) == keyBottom(S.key.Source, 200, 330), "a key beside the bar must not move")

say("phone: key not under Dex's box", keyBottom(old.key, 420, 60, true) - 98 >= 146, keyBottom(S.key.Source, 420, 60, true) - 98 >= 146)

-- 2b. GO TRAIN and the key
for _, k in { "pc", "pc2" } do
	local function shown(src, keyY)
		local block = part(src, "\ttrainButton.Visible = show\n", "\tif not show then stayButton.Visible = false end\n") .. part(src, "\tif show then\n\t\tlocal mobile", "\n\tend\n")
		local e = { show = true, require = function() return { LayoutMode = function() return "phone" end } end, Shared = { UI = {} }, CoachDialog = { BottomClear = function() return 74 end }, UDim2 = UDim2, stayButton = {},
			trainButton = { Position = UDim2.new(), AbsolutePosition = Vector2.new(302, 278), AbsoluteSize = Vector2.new(240, 38) },
			playerGui = gui({ kids = { MachineKey = gui({ kids = { Holder = gui({ AbsolutePosition = Vector2.new(360, keyY), AbsoluteSize = Vector2.new(120, 96) }) } }) } }) }
		run(block, e)()
		return e.trainButton.Visible
	end
	say("GO TRAIN steps aside for the key (" .. k .. ")", not shown(old[k], 232), not shown(S[k].Source, 232))
	keep("GO TRAIN stays when the key is elsewhere (" .. k .. ")", shown(old[k], 100), shown(S[k].Source, 100))
end

-- 3. the growth card and the top row on a phone machine
for _, k in { "rc", "rc2" } do
	local function hidden(src, mode, change)
		local clock, fire = 100, nil
		local label = { Text = "4 REPS: QUEST DONE", IsA = function() return true end, GetPropertyChangedSignal = function() return { Connect = function(_, f) fire = f end } end }
		local lifting = false
		local e = { os = { clock = function() return clock end }, UIBus = { InTutorial = function() return false end }, string = string, ipairs = ipairs,
			Players = { LocalPlayer = { GetAttribute = function() return lifting end } }, require = function() return { LayoutMode = function() return mode end } end,
			game = { GetService = function() return { Shared = { UI = {} } } end }, bottom = { GetDescendants = function() return { label } end, DescendantAdded = { Connect = function() end } } }
		local ask = run(part(src, "\tlocal peekUntil = 0", "\tdo\n\t\tlocal seen = {}") .. part(src, "\t\tlocal function watch(", "\t\tbottom.DescendantAdded:Connect(watch)\n\tend\n") .. "\nreturn liftHidden", e)()
		ask()
		lifting = true
		local sit = ask()
		clock += 5
		label.Text = change
		fire()
		return ask(), sit
	end
	for _, m in { "phone", "pc" } do say("card stays away when only the number ticks (" .. k .. ", " .. m .. ")", (hidden(old[k], m, "3 REPS: QUEST DONE")), (hidden(S[k].Source, m, "3 REPS: QUEST DONE"))) end
	say("new words don't bring it on a phone (" .. k .. ")", (hidden(old[k], "phone", "LEGS FULL")), (hidden(S[k].Source, "phone", "LEGS FULL")))
	say("card stays away on sitting down, phone (" .. k .. ")", select(2, hidden(old[k], "phone", "")), select(2, hidden(S[k].Source, "phone", "")))
	keep("PC still peeks on sitting down (" .. k .. ")", not select(2, hidden(old[k], "pc", "")), not select(2, hidden(S[k].Source, "pc", "")))
	keep("new words still bring it on PC (" .. k .. ")", not hidden(old[k], "pc", "LEGS FULL"), not hidden(S[k].Source, "pc", "LEGS FULL"))
end
local function row(src, mode, on)
	local a = src:find("\tif tileGui then tileGui.Enabled = on", 1, true)
	local from = src:find("\t-- (23 Dec, phone on a machine", 1, true) or a
	local e = { on = true, tileGui = {}, require = function() return { LayoutMode = function() return mode end } end, script = { Parent = {} },
		game = { GetService = function() return { LocalPlayer = { GetAttribute = function(_, n) return n == "OnMachine" and on or nil end } } end } }
	run(src:sub(from, src:find("\tlocal tutorial = UIBus.InQuietStart()", a, true) - 1), e)()
	return e.tileGui.Enabled
end
say("phone machine: top-right row away", not row(old.top, "phone", true), not row(S.top.Source, "phone", true))
keep("phone walking: the row shows", row(old.top, "phone", nil), row(S.top.Source, "phone", nil))
keep("PC machine: the row shows", row(old.top, "pc", true), row(S.top.Source, "pc", true))

-- 4. the Core dot: share of the torso's height from its middle (shorts start at about -0.14 on the 22-23 Dec pictures, the chest's edge is at about 0.17)
local function core(src, r6)
	local t = { CFrame = CFrame.new(0, 0, 0), Size = Vector3.new(2, 2, 1) }
	local block = part(src, "\telseif name == \"Core\" then", "\telseif name == \"Shoulder\""):gsub("^%s*elseif", "if"):gsub("elseif name == \"Shoulder\"$", "end")
	return run(block, { name = "Core", torso = t, waist = t, r6 = r6, Vector3 = Vector3, surfaceSize = function() return t.Size end })().Y / 2
end
say("Core dot on the stomach", core(old.stats, true) > -0.14 and core(old.stats, true) < 0.17, core(S.stats.Source, true) > -0.14 and core(S.stats.Source, true) < 0.17)

-- 5. HOME and Genetics on the real gym
if not fs.isFile(D .. "geo.json") then print("NOTE no geo.json: views not tested") else
	local geo = serde.decode("json", fs.readFile(D .. "geo.json"))
	local parts = {}
	local STEP = 16
	local GX, GZ, GR, c = 0, 0, 0, 0
	for _, g in geo do if g.n:find("^Gym/Machines/[^/]+/") then GX += g.c[1] GZ += g.c[3] c += 1 end end
	GX, GZ = GX / c, GZ / c
	for _, g in geo do if g.n:find("^Gym/Machines/[^/]+/") then GR = math.max(GR, (Vector3.new(g.c[1], 0, g.c[3]) - Vector3.new(GX, 0, GZ)).Magnitude + 20) end end
	for _, g in geo do
		local model = { hits = {} }
		local p = { CFrame = CFrame.new(table.unpack(g.c)), Position = Vector3.new(g.c[1], g.c[2], g.c[3]), Size = Vector3.new(table.unpack(g.s)), Transparency = 0, LocalTransparencyModifier = 0, n = g.n, Parent = "ws" }
		p.IsA = function(_, c) return c == "BasePart" or c == g.k end
		p.IsDescendantOf = function() return false end
		p.Enabled, p.GetDescendants = false, function() return {} end
		p.GetChildren = function() return {} end
		table.insert(parts, p)
	end
	-- (only the gym's own neighbourhood: the town and the backdrops are out of any view here)
	local near = {}
	for _, p in parts do if (p.Position - Vector3.new(GX, 0, GZ)).Magnitude - p.Size.Magnitude / 2 < GR then table.insert(near, p) end end
	parts = near
	print("parts near the gym", #parts)
	local ws = { GetDescendants = function() return parts end }
	for _, p in parts do p.Parent = ws end
	local CS = luau.load(made.Source, { environment = { workspace = ws, game = { GetService = function() return { HasTag = function() return false end, LocalPlayer = nil } end }, Vector3 = Vector3, os = os, math = math, table = table, ipairs = ipairs, pairs = pairs } })()
	CS.Budget = tonumber(process.args[3]) or 20 -- (third argument 0 = no time at all: one view tried)
	print("search time", CS.Budget) -- (offline vectors are many times slower than Roblox's: the time limit is checked in Play)
	local up = Vector3.new(0, 1, 0)
	local size = Vector3.new(5, 7, 2.5)
	local k = 7 / 5.5
	local function home(base, forward)
		local cr = -forward:Cross(up).Unit
		local W, H = tonumber(old.home:match("CANVAS_W, CANVAS_H = (%d+)")) / 100 * k, tonumber(old.home:match("CANVAS_W, CANVAS_H = %d+, (%d+)")) / 100 * k
		local e = { require = function() return CS end, Shared = { UI = {} }, character = {}, base = base, k = k, side = 1, forward = forward, camRight = cr, up = up, size = size, boardW = W, boardH = H, CFrame = CFrame, Vector3 = Vector3,
			rootPart = {}, math = math, table = table, ipairs = ipairs, boardPos = base, camDir = (forward + cr * 0.12).Unit, lookAt = base + cr * (W * 0.36) + up * (0.7 * k), os = os }
		local src = part(S.home.Source, "\tlocal camPos = lookAt", "* reach - 0.8))") .. "\nreturn shots, shot, hits, around, unhide, camPos, lookAt"
		local t = os.clock()
		local shots, shot, hits, around, unhide, eye, look = run(src, e)()
		t = os.clock() - t
		local first = CS.Score(around, shots[1])
		local now = CS.Score(around, shot)
		local again = CS.Score(CS.Around({}, base, 16 * k), shot)
		local left = {}
		for p in hits do if p.LocalTransparencyModifier == 0 then left[p] = true end end
		-- no wall may stand between the camera and what it looks at, even when the search had no time (5k is the old smallest distance)
		local wall = false
		for _, e in around do if left[e.part] and (eye - look).Magnitude > 2.1 and CS.Front({ e }, left, look, eye) < 1 then wall = true end end
		unhide()
		return first, now, again, t, left, wall
	end
	-- a grid over the gym floor (the machines' area), four ways to face; not where a solid part already is
	local lo, hi = Vector3.new(1e9, 0, 1e9), Vector3.new(-1e9, 0, -1e9)
	for _, p in parts do
		if p.n:find("^Gym/Machines/[^/]+/") then
			lo, hi = Vector3.new(math.min(lo.X, p.Position.X), 0, math.min(lo.Z, p.Position.Z)), Vector3.new(math.max(hi.X, p.Position.X), 0, math.max(hi.Z, p.Position.Z))
		end
	end
	local n, clean0, clean1, clean2, slow, worst, total, walls = 0, 0, 0, 0, 0, {}, 0, 0
	local places = {}
	for x = lo.X, hi.X, STEP do for z = lo.Z, hi.Z, STEP do table.insert(places, Vector3.new(x, -5, z)) end end
	-- (23 Dec, seen in Play) beside every rack along the pit's wall: the view went through that wall
	for x = 12, 62, 8 do table.insert(places, Vector3.new(x, -5.5, -52)) end
	for _, base in places do
		do
			local free = true
			for _, p in parts do
				local q = p.CFrame:Inverse() * base
				if math.abs(q.X) < p.Size.X / 2 + 0.6 and math.abs(q.Y) < p.Size.Y / 2 and math.abs(q.Z) < p.Size.Z / 2 + 0.6 then free = false break end
			end
			if free then
				for a = 0, 270, 90 do
					local f = CFrame.fromAxisAngle(up, math.rad(a)) * Vector3.new(0, 0, -1)
					local first, now, after, t, left, wall = home(base, f)
					if wall then walls += 1 end
					if after > 0 then print("   blocked at", base, "facing", a, "score before", first, "now", now, "after hiding", after) end
					n += 1
					total += t
					if first == 0 then clean0 += 1 end
					if now == 0 then clean1 += 1 end
					if after == 0 then clean2 += 1 else for p in left do worst[p.n] = (worst[p.n] or 0) + 1 end end
					slow = math.max(slow, t)
				end
			end
		end
	end
	print("average ms", math.floor(total / n * 1000), "area", lo, hi)
	print(("HOME at %d places on the gym floor: clear view before %d, new view %d, after hiding %d; slowest %.0f ms"):format(n, clean0, clean1, clean2, slow * 1000))
	local list = {}
	for name, c in worst do table.insert(list, { name, c }) end
	table.sort(list, function(a, b) return a[2] > b[2] end)
	for i = 1, math.min(12, #list) do print("   still in the way", list[i][2], list[i][1]) end
	if true then say("HOME has a clear view everywhere tried", clean0 == n, clean2 == n) end
	print("camera behind a wall", walls)
	if walls > 0 then bad += 1 end
	for _, p in parts do assert(p.LocalTransparencyModifier == 0, "everything must come back") end
end
print(if bad == 0 then "TEST PASS" else "TEST FAIL " .. bad)
