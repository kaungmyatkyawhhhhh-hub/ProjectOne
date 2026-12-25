-- offline check: lune run check.luau . Real Roblox class definitions (a wrong property name or type stops it), our own clock.
local fs, luau, r, stdio = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox"), require("@lune/serde")
local V = r.Vector3
-- (lune's own lookAt ignores the direction: found 26 Dec, every camera check had passed for nothing)
local function lookAt(from, at)
	local back = (from - at).Unit
	local right = V.yAxis:Cross(back).Unit
	local up = back:Cross(right)
	return r.CFrame.new(from.X, from.Y, from.Z, right.X, up.X, back.X, right.Y, up.Y, back.Y, right.Z, up.Z, back.Z)
end
local CF = setmetatable({ lookAt = lookAt }, { __index = r.CFrame })
local bad = 0
local function ok(n, v, x) if not v then bad += 1 end print((if v then "PASS  " else "FAIL  ") .. n .. "  " .. tostring(x or "")) end

local NOW -- the world that is running
r.implementMethod("ParticleEmitter", "Emit", function(e, n) table.insert(NOW.emits, { t = NOW.t, e = e, n = n, parent = e.Parent.Name, at = if e.Parent:IsA("BasePart") then e.Parent.CFrame else nil }) end)
r.implementMethod("Workspace", "Raycast", function(_, p) return { Position = V.new(p.X, 0, p.Z) } end)
r.implementMethod("Camera", "WorldToViewportPoint", function(c, p)
	local q = NOW.cam:Inverse() * p
	local f = 720 / (2 * math.tan(math.rad(35))) / math.max(-q.Z, 0.01)
	return V.new(640 + q.X * f, 360 - q.Y * f, -q.Z), -q.Z > 0
end)
r.implementMethod("Model", "GetPivot", function(m) return m:FindFirstChild("HumanoidRootPart").CFrame end)
r.implementMethod("Model", "PivotTo", function(m, to)
	local was = m:FindFirstChild("HumanoidRootPart").CFrame
	for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.CFrame = to * (was:Inverse() * p.CFrame) p.Position = p.CFrame.Position end end
end)
local function world(opts)
	local W = { t = 0, emits = {}, tweens = {}, later = {}, steps = {}, errors = {} }
	NOW = W
	local function go(f, ...) local co = coroutine.create(f) local good, e = coroutine.resume(co, ...) if not good then table.insert(W.errors, e) end end
	local task_ = { spawn = go, delay = function(s, f) table.insert(W.later, { at = W.t + s, f = f }) end }
	local GUI = { ScreenGui = true }
	local game_ = r.Instance.new("DataModel")
	local ws = game_:GetService("Workspace")
	local cam = r.Instance.new("Camera") cam.Parent = ws ws.CurrentCamera = cam
	W.ws, W.camera = ws, cam
	local size = opts.view or { 1280, 720 }
	cam.ViewportSize = r.Vector2.new(size[1], size[2])
	function W.look(from, at) W.cam = CF.lookAt(from, at) cam.CFrame = W.cam end
	local lp = r.Instance.new("Player") lp:SetAttribute("FirstMinute", opts.on)
	local pg = r.Instance.new("Folder") pg.Name = "PlayerGui" pg.Parent = lp
	W.player, W.pg = lp, pg
	local signals = { RenderStepped = W.steps }
	local function sig(list) return { Connect = function(_, f) local c = { f = f } table.insert(list, c) function c.Disconnect() local i = table.find(list, c) if i then table.remove(list, i) end end return c end } end
	local removing = {}
	W.removing = removing
	-- the few things lune's instances do not have: signals, positions on screen
	local playerProxy = setmetatable({}, { __index = function(_, k) if k == "CharacterRemoving" then return sig(removing) end
		if k == "GetAttribute" then return function(_, n) return lp:GetAttribute(n) end end if k == "WaitForChild" then return function(_, n) return pg end end return lp[k] end })
	local Tween = { Create = function(_, i, info, props)
		return { Play = function(tw) for n, v in props do local old = i[n] table.insert(W.tweens, { i = i, n = n, a = old, b = v, t0 = W.t, len = info.Time, tw = tw }) end end,
			Completed = { Once = function(_, f) table.insert(W.later, { at = W.t + info.Time, f = function() f(r.Enum.PlaybackState.Completed) end }) end } }
	end }
	local shared = { UI = { Theme = "Theme" }, LowEnd = "LowEnd" }
	local services = { Players = { LocalPlayer = playerProxy }, RunService = { RenderStepped = sig(W.steps) }, TweenService = Tween,
		ReplicatedStorage = { WaitForChild = function() return shared end }, GuiService = { GetGuiInset = function() return r.Vector2.new(0, 36) end } }
	local env = { game = { GetService = function(_, n) return services[n] end }, workspace = ws, task = task_, os = { clock = function() return W.t end },
		require = function(m) return if m == "Theme" then { ReducedMotion = function() return opts.calm == true end } else { IsLowEnd = function() return opts.low == true end } end,
		TweenInfo = { new = function(t, s, d) return { Time = t, s = s, d = d } end }, RaycastParams = { new = function() return {} end },
		UserSettings = function() error("no") end }
	for _, k in { "Color3", "Enum", "NumberRange", "NumberSequence", "NumberSequenceKeypoint", "ColorSequence", "Vector3", "Vector2", "UDim2" } do env[k] = (r :: any)[k] end
	env.CFrame = CF
	W.made = {}
	env.Instance = { new = function(c)
		if c == "NumberValue" then -- (slide.Changed)
			local v, list = { Value = 0 }, {}
			return setmetatable({}, { __index = function(_, k) if k == "Changed" then return sig(list) end if k == "Destroy" then return function() end end return v[k] end,
				__newindex = function(_, k, x) v[k] = x for _, c in table.clone(list) do c.f(x) end end })
		end
		local i = r.Instance.new(c) table.insert(W.made, i) return i end }
	W.FX = luau.load(fs.readFile("FirstMinuteFX.luau"), { environment = env, debugName = "FirstMinuteFX" })()
	function W.run(sec, each)
		local stop = W.t + sec
		while W.t < stop - 1e-6 do
			W.t += 1 / 60
			for k = #W.later, 1, -1 do local x = W.later[k] if x.at <= W.t then table.remove(W.later, k) go(x.f) end end
			for k = #W.tweens, 1, -1 do local x = W.tweens[k]
				local a = math.clamp((W.t - x.t0) / x.len, 0, 1) local e = 1 - (1 - a) ^ 2
				pcall(function() x.i[x.n] = if type(x.a) == "number" then x.a + (x.b - x.a) * e else x.a:Lerp(x.b, e) end)
				if x.i == cam and x.n == "CFrame" then W.cam = cam.CFrame end
				if a >= 1 then table.remove(W.tweens, k) end
			end
			for _, c in table.clone(W.steps) do go(c.f, 1 / 60) end
			if each then each(W) end
		end
	end
	return W
end
local function body(W, name, at, parts)
	local m = r.Instance.new("Model") m.Name = name
	for n, o in parts do local p = r.Instance.new("Part") p.Name = n p.Size = if n == "Head" then V.new(1.2, 1.2, 1.2) else V.new(0.9, 1, 0.9) p.CFrame = CF.new(at + o) p.Position = at + o p.Anchored = true p.Parent = m end
	m.PrimaryPart = m:FindFirstChild("HumanoidRootPart") m.Parent = W.ws return m
end
local function bench(W) return body(W, "Me", V.new(0, 0, 0), { Head = V.new(0, 2.4, 2), HumanoidRootPart = V.new(0, 2.2, 0), LeftHand = V.new(-1.4, 4.2, 1), RightHand = V.new(1.4, 4.2, 1), LeftLowerArm = V.new(-1.3, 3.4, 1), RightLowerArm = V.new(1.3, 3.4, 1) }) end
local function stand(W, name, at) return body(W, name, at, { Head = V.new(0, 4.4, 0), HumanoidRootPart = V.new(0, 2.6, 0), LeftHand = V.new(-1.4, 1.6, 0), RightHand = V.new(1.4, 1.6, 0), LeftLowerArm = V.new(-1.4, 2.2, 0), RightLowerArm = V.new(1.4, 2.2, 0) }) end
local function count(W, class, name) local n = 0 for _, d in W.ws:GetDescendants() do if d.ClassName == class and (not name or d.Name:find(name, 1, true)) then n += 1 end end return n end
do -- the camera itself
	local c = CF.lookAt(V.new(3, 6, -7), V.new(0, 3, 0))
	ok("stand-in camera looks where it is told", (c.LookVector - (V.new(0, 3, 0) - V.new(3, 6, -7)).Unit).Magnitude < 1e-4 and c.UpVector.Y > 0.5)
end
local out = {}
-- every coin on a picture of the screen: never over the face
local CAMS = { above = { V.new(0.6, 10.5, 4), V.new(0, 3, 0.8) }, side = { V.new(7, 6, 6), V.new(0, 3, 0.8) }, front = { V.new(0, 7.5, -8), V.new(0, 3, 1) } }
local function screenOf(W, p) local v = W.camera:WorldToViewportPoint(p) return v end

for _, mode in { "normal", "low", "calm" } do
	for camName, c in CAMS do
		local W = world({ on = true, low = mode == "low", calm = mode == "calm" })
		W.look(c[1], c[2])
		local me = bench(W)
		local hits, frames, most, late, seen = 0, 0, 0, 0, 0
		local film = {}
		for n = 1, 10 do
			ok2 = W.FX.Rep(me, { n = n, coins = 40 })
			W.run(0.7, function()
				local hp = screenOf(W, me.Head.Position)
				local rad = 0.62 * 720 / (2 * math.tan(math.rad(35))) / hp.Z
				local live, shot = 0, {}
				for _, d in W.ws:GetDescendants() do
					if d.ClassName == "Attachment" and d.Parent.Name == "FirstMinuteCoins" then
						live += 1
						local s = screenOf(W, d.Position)
						if s.Z > 0 and s.X > 0 and s.X < 1280 and s.Y > 0 and s.Y < 720 then seen += 1 end
						if (r.Vector2.new(s.X, s.Y) - r.Vector2.new(hp.X, hp.Y)).Magnitude < rad and s.Z < hp.Z then hits += 1 end
						if n == 1 then table.insert(shot, { d.Position.X, d.Position.Y, d.Position.Z }) end
					end
				end
				frames += 1 most = math.max(most, live)
				if n == 1 then table.insert(film, shot) end
			end)
		end
		ok(mode .. " / " .. camName .. ": no coin in front of the face", hits == 0, hits .. " of " .. frames .. " frames")
		ok(mode .. " / " .. camName .. ": the coins are on the picture", seen > frames, seen)
		do -- control: a coin held between camera and face must be noticed
			local h = screenOf(W, me.Head.Position) local near = screenOf(W, W.cam.Position:Lerp(me.Head.Position, 0.7))
			ok(mode .. " / " .. camName .. ": control, a coin before the face is noticed", (r.Vector2.new(h.X, h.Y) - r.Vector2.new(near.X, near.Y)).Magnitude < 5 and near.Z < h.Z and h.Z > 0)
		end
		ok(mode .. " / " .. camName .. ": coins on the floor", most <= (if mode == "low" then 12 else 24) and most > 4, most)
		if camName == "above" then
			if mode == "normal" then out.rep = film end
			local first, second, tenth = 0, 0, 0
			for _, e in W.emits do local n = 1 + math.floor((e.t + 0.01) / 0.7) if n == 1 then first += e.n elseif n == 2 then second += e.n elseif n == 10 then tenth += e.n end
				late = math.max(late, e.e.Lifetime.Max) end
			ok(mode .. ": rep 1 biggest, then building up", first >= tenth and tenth > second, first .. " > " .. tenth .. " > " .. second .. " pieces")
			ok(mode .. ": over in under a second", late <= 0.75, late)
			ok(mode .. ": pieces per rep", first <= (if mode == "normal" then 40 else 22), first)
			W.run(1) ok(mode .. ": the loop sleeps when the coins lie still", #W.steps == 0, #W.steps)
			local lamp = me.LeftLowerArm:FindFirstChild("FirstMinuteArm") ok(mode .. ": arm light is out again", lamp and lamp.Brightness < 0.01)
			-- Ned, with the pile and the counter
			local ned = stand(W, "Ned", V.new(6, 0, 2))
			local counter = setmetatable({}, { __index = function(_, k) return ({ Parent = true, AbsolutePosition = r.Vector2.new(600, 10), AbsoluteSize = r.Vector2.new(90, 30), FindFirstAncestorWhichIsA = function() return nil end })[k] end })
			local got, of, done, doneAt, star = 0, 0, 0, 0, 0
			local t0 = W.t
			W.FX.NedLoses(me, ned, { coins = 40, counter = counter, onCoin = function(i, n) got, of = i, n end, done = function() done += 1 doneAt = W.t - t0 end })
			W.run(3.2, function() for _, d in W.ws:GetDescendants() do if d.ClassName == "BillboardGui" and d.Name == "FirstMinute_star" then
				local good, y = pcall(function() return d.Parent.WorldPosition.Y end) if not good or y < 4.4 + 0.6 + 0.3 then star += 1 end end end end)
			ok(mode .. ": stars over his hair, not his face", star == 0, star)
			ok(mode .. ": every coin arrives, once", got == of and done == 1 and got > 0, got .. " of " .. of .. ", done after " .. string.format("%.2f s", doneAt))
			ok(mode .. ": Ned's stars and coins are gone", count(W, "BillboardGui") == 0 and #W.pg:GetDescendants() <= 1, count(W, "BillboardGui"))
			W.FX.Clear() ok(mode .. ": nothing left after Clear", count(W, "Part", "FirstMinute") == 0 and count(W, "PointLight") == 0 and count(W, "ParticleEmitter") == 0 and #W.steps == 0)
		end
		ok(mode .. " / " .. camName .. ": no script errors", #W.errors == 0, W.errors[1])
	end
	-- cleared in the middle of the payout: done still comes, once
	local W = world({ on = true, low = mode == "low", calm = mode == "calm" }) W.look(CAMS.above[1], CAMS.above[2])
	local me, ned, done = bench(W), nil, 0 ned = stand(W, "Ned", V.new(6, 0, 2))
	W.FX.Rep(me, { n = 1, coins = 9 }) W.FX.NedLoses(me, ned, { coins = 9, done = function() done += 1 end }) W.run(0.3) W.removing[1].f() W.run(3)
	ok(mode .. ": left in the middle of the payout", done == 1 and #W.errors == 0 and count(W, "Part", "FirstMinute") == 0, done .. " " .. tostring(W.errors[1]))
	-- the growth
	local G = world({ on = true, low = mode == "low", calm = mode == "calm" })
	local new = stand(G, "Me", V.zero) local old = stand(G, "Old", V.zero)
	G.look(V.new(0.6, 2.9, -7.2), V.new(0, 2.1, 0))
	local o = G.FX.Before(old) ok(mode .. ": old self waits out of sight", old:GetPivot().Position.Y < -40)
	local flips, last, lastDir, shots = 0, 0, 0, {}
	local len = o:Reveal({ base = V.zero, height = 5, camera = G.camera }) G.cam = G.camera.CFrame
	local overFace, maxB = 0, 0
	G.run(len, function()
		local lamp = 0 for _, d in G.ws:GetDescendants() do if d.ClassName == "PointLight" then lamp = d.Brightness end end
		local dir = math.sign(lamp - last) if dir ~= 0 and dir ~= lastDir then flips += 1 lastDir = dir end last = lamp maxB = math.max(maxB, lamp)
	end)
	local a, b = screenOf(G, V.new(0, 3, 0)), screenOf(G, old:GetPivot().Position)
	local top, foot = screenOf(G, V.new(0, 5.3, 0)), screenOf(G, V.new(0, 0, 0))
	ok(mode .. ": close shot: heads on the picture, bodies big", top.Y > 20 and foot.Y - top.Y > 650, string.format("hair at %d of 720, body %d px tall", top.Y, foot.Y - top.Y))
	for name, size in { phone = { 844, 390 }, pc = { 1280, 720 }, tablet = { 1024, 768 } } do
		local T = world({ on = true, calm = true, view = size }) local o2 = stand(T, "Old", V.zero) T.look(V.new(0.6, 2.9, -6.8), V.new(0, 2.1, 0))
		T.FX.Before(o2):Reveal({ base = V.zero, height = 5, camera = T.camera }) T.cam = T.camera.CFrame
		local half = size[1] / 2 / (size[2] / 720) -- (half the width, on a picture 720 high)
		local l, m = screenOf(T, o2:GetPivot().Position), screenOf(T, V.new(0, 3, 0)) local arm = 1.55 * 720 / (2 * math.tan(math.rad(35))) / m.Z
		ok(mode .. " / " .. name .. ": both bodies fit, old left, new right", l.X - arm > 640 - half and m.X + arm < 640 + half and m.X - l.X > arm * 1.9, string.format("%d to %d, room %d to %d", l.X - arm, m.X + arm, 640 - half, 640 + half))
	end
	NOW = G
	ok(mode .. ": one soft rise of light, no flicker", flips <= 1, flips .. ", up to " .. maxB)
	ok(mode .. ": no picture fills the screen", #G.pg:GetDescendants() == 0)
	o:Destroy() G.run(1) ok(mode .. ": growth leaves nothing", count(G, "Part", "FirstMinute") == 0 and count(G, "Highlight") == 0 and G.ws:FindFirstChild("FirstMinuteOldSelf") == nil)
	ok(mode .. ": growth without script errors", #G.errors == 0, G.errors[1])
end
do -- the switch off; no coins paid
	local W = world({ on = nil }) W.look(CAMS.above[1], CAMS.above[2]) local me = bench(W)
	ok("switch off: nothing at all", W.FX.Rep(me, { n = 1, coins = 5 }) == false and W.FX.Before(nil) == nil and W.FX.NedLoses(me, me, {}) == false and #W.emits == 0 and count(W, "Part", "FirstMinute") == 0)
	W.player:SetAttribute("FirstMinute", true) W.FX.Rep(me, { n = 1 }) W.run(0.5) ok("no coins paid: no coins drawn", count(W, "BillboardGui") == 0 and #W.emits > 0)
end
do -- the edits fit GrowthFX (copy of 24 Dec) and it still compiles
	local path = "C:/Users/kaung/AppData/Local/Temp/claude/s/366977622355/scratchpad/GrowthFX_24dec.luau"
	if fs.isFile(path) then
		local s = fs.readFile(path) local edits = luau.load(fs.readFile("growth_edits.luau"))()
		for i, e in edits do local n, at = 0, 1 while true do local a, b = s:find(e[1], at, true) if not a then break end n += 1 at = b + 1 end
			ok("growth edit " .. i .. " fits once", n == 1, n) local a, b = s:find(e[1], 1, true) if a then s = s:sub(1, a - 1) .. e[2] .. s:sub(b + 1) end end
		local good, e = pcall(luau.compile, s) ok("GrowthFX compiles after them", good, if good then #s else e)
	else print("SKIP  no copy of GrowthFX here") end
	for n, t in luau.load("return " .. fs.readFile("FirstMinuteFX.luau"):match("local TEX = (%b{})"))() do ok("picture " .. n, fs.isFile("../../Bought packs/files/VFX Pack TU/pictures by id/" .. string.format("%d", t) .. ".png")) end
end
local function dump(W, t0, t1) local list = {} for _, x in W.emits do if x.t >= t0 and x.t <= t1 and x.at then local e = x.e local sz, tr = {}, {}
	for _, k in e.Size.Keypoints do table.insert(sz, { k.Time, k.Value }) end for _, k in e.Transparency.Keypoints do table.insert(tr, { k.Time, k.Value }) end
	local c0, c1 = e.Color.Keypoints[1].Value, e.Color.Keypoints[#e.Color.Keypoints].Value
	table.insert(list, { t = x.t - t0, n = x.n, tex = e.Texture, at = { x.at:GetComponents() }, dir = e.EmissionDirection.Name, spread = { e.SpreadAngle.X, e.SpreadAngle.Y }, life = { e.Lifetime.Min, e.Lifetime.Max }, speed = { e.Speed.Min, e.Speed.Max },
		drag = e.Drag, acc = e.Acceleration.Y, size = sz, fade = tr, c0 = { c0.R, c0.G, c0.B }, c1 = { c1.R, c1.G, c1.B }, le = e.LightEmission, br = e.Brightness, grid = e.FlipbookLayout.Name, along = e.Orientation.Name == "VelocityParallel", spin = e.RotSpeed.Max }) end end return list end
do
	local W = world({ on = true }) W.look(CAMS.above[1], CAMS.above[2]) W.FX.Rep(bench(W), { n = 1, coins = 40 }) out.repEmits = dump(W, 0, 0.1)
	local G = world({ on = true }) local old = stand(G, "Old", V.zero) G.look(V.new(0.6, 2.9, -6.8), V.new(0, 2.1, 0)) G.FX.Before(old):Reveal({ base = V.zero, height = 5, camera = G.camera }) out.growFilm = {} G.run(2.6, function() table.insert(out.growFilm, { cam = { G.camera.CFrame:GetComponents() }, old = old:GetPivot().Position.X }) end) out.growEmits = dump(G, 0, 1)
	local N = world({ on = true }) N.look(CAMS.above[1], CAMS.above[2]) local me, ned = stand(N, "Me", V.zero), stand(N, "Ned", V.new(3.2, 0, -3.2)) N.FX.NedLoses(me, ned, { coins = 12, counter = nil }) out.nedEmits = dump(N, 0, 0.1) out.ned = {}
	N.run(1.4, function() local shot = { coin = {}, star = {} } for _, d in N.ws:GetDescendants() do if d.ClassName == "BillboardGui" and d.Enabled then local a = d.Parent local at = if d.Name:find("coin") then a.Position else a.WorldPosition table.insert(shot[if d.Name:find("coin") then "coin" else "star"], { at.X, at.Y, at.Z }) end end table.insert(out.ned, shot) end)
end
fs.writeFile("C:/Users/kaung/AppData/Local/Temp/claude/s/366977622355/scratchpad/film.json", stdio.encode("json", out))
print(if bad == 0 then "ALL PASS" else bad .. " FAILED")
