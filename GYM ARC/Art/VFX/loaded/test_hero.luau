-- lune run test_hero.luau : LoadedAura + LoadedReveal on a fake clock (no Studio), with lune's real Roblox instances
local fs, luau, rbx = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox")
local clock, calm, touch, steps, emitted, tweens, waits = 100, false, false, {}, {}, 0, nil
local V, CF = rbx.Vector3, rbx.CFrame
rbx.implementMethod("ParticleEmitter", "Emit", function(e, n) emitted[e.Name] = (emitted[e.Name] or 0) + n end)
rbx.implementMethod("Instance", "WaitForChild", function(i, n) return i:FindFirstChild(n) end)
rbx.implementMethod("Model", "PivotTo", function() end)
local spawned = 0
local signal = { Connect = function(_, f) local c c = { f = f, Disconnect = function() local i = table.find(steps, c) if i then table.remove(steps, i) end end } table.insert(steps, c) return c end }
local workspace_ = rbx.Instance.new("Folder")
local vfx = rbx.Instance.new("Folder")
local meshes = rbx.Instance.new("Folder") meshes.Name = "LoadedMeshes" meshes.Parent = vfx
local legend = rbx.Instance.new("Model") legend.Name = "legend" legend.Parent = meshes
for n, d in { PlateGold = { V.new(5.2, 4.85, .5), V.new(0, .196, 0) }, PlateDark = { V.new(4.7, 4.39, .54), V.new(0, .317, 0) }, PlateLit = { V.new(4.5, 3.88, .66), V.new(0, .519, 0) },
	WreathGold = { V.new(7.05, 4.84, .28), V.new(0, .864, -.035) }, WreathStem = { V.new(5.76, 4.43, .1), V.new(0, .523, 0) } } do
	local p = rbx.Instance.new("Part") p.Name, p.Size = n, d[1] p:SetAttribute("Off", d[2]) p.Parent = legend
end
local function body(k)
	local m = rbx.Instance.new("Model")
	local function part(n, size, y) local p = rbx.Instance.new("Part") p.Name, p.Size, p.CFrame = n, size * k, CF.new(0, y * k, 0) p.LocalTransparencyModifier = 0 p.Parent = m end
	part("HumanoidRootPart", V.new(2, 2, 1), 3) part("UpperTorso", V.new(2, 1.6, 1), 3.2) part("Head", V.new(1.2, 1.2, 1.2), 4.6)
	local h = rbx.Instance.new("Humanoid") h.HipHeight = 2 * k h.Parent = m
	m.Archivable = true
	return m
end
local char = body(1)
local Theme = { ReducedMotion = function() return calm end }
function Theme.New(class, props, kids)
	local i = rbx.Instance.new(class) local parent = props.Parent
	for k, v in props do if k ~= "Parent" then i[k] = v end end
	for _, c in kids or {} do c.Parent = i end
	i.Parent = parent return i
end
local Kit = { Text = function(p) local q = table.clone(p) q.Font = nil return Theme.New("TextLabel", q) end, RarityTag = function(_, _, p) return Theme.New("Frame", p) end }
local services = { RunService = { RenderStepped = signal }, UserInputService = setmetatable({}, { __index = function(_, k) return k == "TouchEnabled" and touch end }),
	Players = { LocalPlayer = { Character = char } }, TweenService = { Create = function(_, o, _, goal) return { Play = function() tweens += 1 for k, v in goal do o[k] = v end end } end } }
local function frame(dt) clock += dt for _, c in table.clone(steps) do c.f(dt) end end
local mods = {}
local function key(name) return setmetatable({}, { __index = function(_, k) return key(k) end, __tostring = function() return name end }) end
local shared = key("Shared")
local script_ = { Parent = setmetatable({ Parent = shared, WaitForChild = function(_, n) return vfx:FindFirstChild(n) end }, { __index = function(_, k) return key(k) end }) }
local env = { script = script_, workspace = workspace_, game = { GetService = function(_, n) return services[n] end }, os = { clock = function() return clock end },
	require = function(k) return assert(mods[tostring(k)], tostring(k)) end,
	task = { wait = function() waits() end, spawn = function() end }, Instance = rbx.Instance, Enum = rbx.Enum, Color3 = rbx.Color3, CFrame = CF, Vector3 = V, Vector2 = rbx.Vector2, UDim2 = rbx.UDim2, UDim = rbx.UDim,
	NumberSequence = rbx.NumberSequence, NumberSequenceKeypoint = rbx.NumberSequenceKeypoint, NumberRange = rbx.NumberRange, ColorSequence = rbx.ColorSequence, TweenInfo = { new = function() end } }
mods.Theme, mods.Kit, mods.LowEnd = Theme, Kit, { IsLowEnd = function() return false end }
local function load(f) return luau.load(luau.compile(fs.readFile(f)), { environment = env, injectGlobals = true, debugName = f })() end
local Aura = load("LoadedAura.luau") mods.LoadedAura = Aura
local Reveal = load("LoadedReveal.luau")
local ran, fails = 0, 0
local function check(n, ok, got) ran += 1 if not ok then fails += 1 end print((ok and "PASS " or "FAIL ") .. n .. "  " .. tostring(got)) end
local function parts() local t = {} for _, d in workspace_:GetDescendants() do t[d.Name] = d end return t end

-- AURA ---------------------------------------------------------------
local BUDGET = { own = 26, half = 13 }
local function live(h) -- average alive = rate x mean lifetime
	return h._chip.Rate * 1.35
end
for _, case in { { "own", false, false, "own" }, { "others", true, false, "half" }, { "phone", false, true, "half" } } do
	touch = case[3]
	local h = Aura.Build(char, "living_legend", { others = case[2] }) h:SetPower(1)
	local idle = live(h) emitted = {} h:Burst() for _ = 1, 40 do frame(1 / 60) end
	local peak = live(h) + (emitted.Chip or 0) + (emitted.Chalk or 0)
	check("aura " .. case[1] .. " idle particles <= " .. BUDGET[case[4]], idle <= BUDGET[case[4]], idle)
	check("aura " .. case[1] .. " burst particles <= " .. BUDGET[case[4]], peak <= BUDGET[case[4]], peak)
	h:Destroy()
end
touch = false
for _, fps in { 60, 20 } do
	local h = Aura.Build(char, "living_legend", {}) local w0 = parts().WreathGold.Size.X
	emitted = {} h:Burst() local t0, widest, hitAt, ended = clock, 0, nil, nil
	for _ = 1, fps * 1 do frame(1 / fps) widest = math.max(widest, parts().WreathGold.Size.X / w0)
		if h._hit and not hitAt then hitAt = clock - t0 end if not h._burst and not ended then ended = clock - t0 end end
	check(fps .. " fps: wreath opens then hits at 0.2 s (+1 frame)", widest > 1.2 and hitAt and hitAt <= 0.2 + 1 / fps + 1e-6, hitAt)
	check(fps .. " fps: back to its real size", math.abs(parts().WreathGold.Size.X - w0) < 0.01, parts().WreathGold.Size.X / w0)
	h:Burst() h:Burst() h:Burst() emitted = {} for _ = 1, fps do frame(1 / fps) end
	check(fps .. " fps: three bursts on one frame = one hit", emitted.Chip and emitted.Chip <= 7, emitted.Chip)
	h:Destroy()
end
do
	local n, meshN = 0, 0
	local h = Aura.Build(char, "living_legend", {})
	for _, d in workspace_:GetDescendants() do n += 1 if d.ClassName == "Part" then meshN += 1 end end
	check("aura: 5 meshes + 1 pad", meshN == 6, meshN)
	h:SetLOD(1) check("LOD 1: no particles, meshes stay", h._chip.Rate == 0 and parts().PlateGold.Transparency == 0, h._chip.Rate)
	check("light: 7 sheets for you", #h._beams == 7, #h._beams)
	local g = Aura.Build(char, "living_legend", { others = true }) check("light: 6 sheets for others", #g._beams == 6, #g._beams) g:Destroy()
	frame(1 / 60) local none = true for _, b in h._beams do none = none and b.LocalTransparencyModifier == 1 end check("light: hidden until its art has loaded (no white squares)", none, none) Aura.ArtReady = true
	frame(1 / 60) local on = true for _, b in h._beams do on = on and b.Enabled and b.LocalTransparencyModifier < 0.96 end check("light: every sheet shows at rest", on, h._beams[4].LocalTransparencyModifier)
	h:SetLOD(2) check("LOD 2: meshes and light off", parts().PlateGold.Transparency == 1 and not h._light.Enabled, parts().PlateGold.Transparency)
	h:SetLOD(0)
	local torso = char:FindFirstChild("UpperTorso") local was = torso.CFrame
	torso.CFrame = was * CF.Angles(-math.pi / 2, 0, 0) for _ = 1, 30 do frame(1 / 60) end
	check("lying down: the back piece is hidden", parts().PlateGold.LocalTransparencyModifier == 1, parts().PlateGold.LocalTransparencyModifier)
	torso.CFrame = was for _ = 1, 30 do frame(1 / 60) end check("standing up: it is back", parts().PlateGold.LocalTransparencyModifier == 0, parts().PlateGold.LocalTransparencyModifier)
	torso.LocalTransparencyModifier = 1 frame(1 / 60) check("body hidden (first person, title screen): the back piece hides too", parts().PlateGold.LocalTransparencyModifier == 1, parts().PlateGold.LocalTransparencyModifier)
	local dark = true for _, b in h._beams do dark = dark and b.LocalTransparencyModifier == 1 end check("body hidden: the light hides too", dark, dark)
	torso.LocalTransparencyModifier = 0 frame(1 / 60) check("body shown again: it is back", parts().PlateGold.LocalTransparencyModifier == 0, parts().PlateGold.LocalTransparencyModifier)
	calm = true h:SetPower(1) h:Burst() emitted = {} local a = nil local moved = 0
	for _ = 1, 300 do frame(1 / 60) local c = parts().PlateGold:FindFirstChildOfClass("Weld").C0 if a and (c.Position - a.Position).Magnitude > 1e-4 then moved += 1 end a = c end
	check("ReducedMotion: still, no particles, no burst", moved == 0 and h._chip.Rate == 0 and next(emitted) == nil, moved)
	calm = false h:Destroy()
	local att = 0 for _, d in char:GetDescendants() do if d.ClassName == "Attachment" or d.ClassName == "Beam" then att += 1 end end check("Destroy leaves nothing on the body", att == 0, att)
	check("Destroy leaves nothing and no loop", #parts() == 0 and #steps == 0 and #workspace_:GetDescendants() == 1, #workspace_:GetDescendants() .. " (the folder)")
	for _, k in { 1, 1.09, 1.3 } do local c2 = body(k) local g = Aura.Build(c2, "living_legend", {})
		local w = parts().PlateGold:FindFirstChildOfClass("Weld").C0.Position local bottom = 3.2 * k + w.Y - parts().PlateGold.Size.Y / 2
		check("body x" .. k .. ": plate clears the floor", bottom > 0.2, bottom) g:Destroy() end
end
-- REVEAL -------------------------------------------------------------
local function reveal(fps, tapAt)
	local parent, root = rbx.Instance.new("Frame"), rbx.Instance.new("Frame")
	local log, t, flashes = {}, 0, 0
	waits = function() frame(1 / fps) t += 1 / fps assert(t < 10, "the reveal never ends") end
	local h = Reveal.Play({ parent = parent, root = root, look = "living_legend", rarity = "Mythic", color = rbx.Color3.new(1, 0, 0), name = "Living Legend", odds = "1 in 400", perk = "+40% Coins",
		result = "NEW!", sound = function(k) table.insert(log, { k, t + 1 / fps }) end, flash = function() flashes += 1 end, skip = function() return tapAt ~= nil and t >= tapAt end })
	local wordsAt = t
	for _ = 1, fps * 2 do frame(1 / fps) end
	local chips, chipMax = 0, 0
	for _, d in parent:GetDescendants() do if d.Name == "Chip" then chips += 1 if d.Visible then chipMax += 1 end end end
	h.Destroy() h.Destroy()
	return { log = log, words = wordsAt, flashes = flashes, chips = chips, chipsLeft = chipMax, left = #parent:GetDescendants() + #root:GetDescendants(), loops = #steps }
end
for _, fps in { 60, 20 } do
	local r = reveal(fps)
	local hits, clunks, hitAt = 0, 0, 0 for _, l in r.log do if l[1] == "hit" then hits += 1 hitAt = l[2] else clunks += 1 end end
	check("reveal " .. fps .. " fps: words by 1.83 s (+2 frames)", r.words <= 1.83 + 2 / fps, r.words)
	check("reveal " .. fps .. " fps: 3 clunks, 1 hit at 1.58 s, no white flash", clunks == 3 and hits == 1 and r.flashes == 0 and math.abs(hitAt - 1.58) <= 2 / fps, hitAt)
	check("reveal " .. fps .. " fps: chips <= 26, none left after 2 s", r.chips <= 26 and r.chipsLeft == 0, r.chips .. " / " .. r.chipsLeft)
	check("reveal " .. fps .. " fps: cleans up", r.left == 0 and r.loops == 0, r.left)
end
local r = reveal(60, 0.3) local c = 0 for _, l in r.log do if l[1] == "clunk" then c += 1 end end
check("tap at 0.3 s: words by 0.6 s, no clunk pile", r.words <= 0.6 and c <= 1, r.words .. " s, " .. c .. " clunks")
calm = true r = reveal(60) check("ReducedMotion: straight to the picture, no flash, no chips", r.words < 0.1 and r.flashes == 0 and r.chips == 0, r.words)
-- BUILD-UP (v3): light from the first frame, climbing with each piece, never falling back before the breath
calm = false
do
	local parent, root = rbx.Instance.new("Frame"), rbx.Instance.new("Frame")
	local tt, light, drops, first, seen, locked = 0, 0, 0, nil, {}, true
	waits = function()
		frame(1 / 60) tt += 1 / 60
		local best, view = 0, nil
		for _, d in parent:GetDescendants() do if d.Name == "Glow" then best = math.max(best, 1 - d.ImageTransparency) elseif d.Name == "LoadedStage" then view = d end end
		first = first or best
		if tt < 1.38 then if best < light - 0.03 then drops += 1 end light = best end
		for _, d in view:GetDescendants() do if d.Name:sub(1, 5) == "Plate" and d.Transparency == 0 and not seen[d.Name] then seen[d.Name] = tt end
			if d.Name == "PlateDark" and tt > 0.40 and tt < 1.3 and math.abs(d.CFrame.Position.X) > 0.01 then locked = false end end
	end
	local h = Reveal.Play({ parent = parent, root = root, look = "living_legend", rarity = "Mythic", color = rbx.Color3.new(1, 0, 0), name = "x", odds = "x", result = "x", sound = function() end, skip = function() return false end })
	check("build-up: lit on the very first frame", first >= 0.3, first)
	check("build-up: light only climbs, near full by the third piece", drops == 0 and light >= 0.85, drops .. " drops, " .. light)
	check("build-up: pieces come one after another", seen.PlateDark < 0.1 and seen.PlateGold > 0.33 and seen.PlateLit > 0.68, seen.PlateGold .. " / " .. seen.PlateLit)
	check("build-up: a locked piece stays put", locked, locked)
	h.Destroy()
end
for _, c in { false, true } do
	calm = c
	local parent, root = rbx.Instance.new("Frame"), rbx.Instance.new("Frame")
	local tt, early, covered = 0, 0, true
	waits = function()
		frame(1 / 60) tt += 1 / 60 assert(tt < 9, "never ends")
		if tt < 0.98 then local k = parent:FindFirstChild("Cover") covered = covered and k ~= nil and k.BackgroundTransparency == 0 end
	end
	local h = Reveal.Play({ parent = parent, root = root, look = "living_legend", rarity = "Mythic", color = rbx.Color3.new(1, 0, 0), name = "x", odds = "x", result = "x",
		sound = function() if tt < 0.98 then early += 1 end end, go = function() return tt >= 1 end, skip = function() return tt > 0.2 and tt < 0.4 end })
	check("waits behind its cover (calm " .. tostring(c) .. "): no sound, no words, then plays in full", covered and early == 0 and tt >= (if c then 1 else 2.8) and tt < (if c then 1.1 else 2.95), tt)
	h.Destroy() check("... and cleans up", #parent:GetDescendants() + #root:GetDescendants() + #steps == 0, #steps)
end
calm = false
print(ran .. " checks ran, " .. fails .. " failed")
