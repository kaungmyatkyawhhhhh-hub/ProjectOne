-- Shared.VFX.LiftKits.AbsoluteZero (8 Dec 2026, worker lift-fx). The ABSOLUTE ZERO aura's HD FROST lift kit
-- (limited drop 2, live Sat 19 Dec). Config.LiftFX.Sets.AbsoluteZero has custom = "AbsoluteZero": LiftFX hands Rep and
-- Critical to this module (Drive / set done stay LiftFX's own, with the Frost pieces in ABSOLUTE ZERO colours).
-- Meshes: ReplicatedStorage.GymAssets.AbsoluteZeroVFX (asset 75395849328358, vault Art/LiftFX/absolutezero/build_az.py,
-- roblox-3d-model-from-sheet: sheet + build_spec + IoU gates). Every piece is an HD pair like the Frost Titan set: a
-- clear ice SHELL (SmoothPlastic #6FD3F7, 0.58) round a dim NEON core (#2FB8F5, 0.42). Glows are EEVEE renders
-- (white sprites, tinted here): az_flash, az_glint, az_ring.
--   Rep       a crystal tink (glint star at the hands + tink sound, yours only) and a thin frost ring at the feet
--   Critical  ~1.3 s: white-hot freeze flash, frost ring shock + ring glow, 6 ice spikes erupt in the far 240 degrees
--             (camera side clear), shards fly up, HANG a beat, then shatter into chips (+ sound), a soft frost patch fades
-- Reduce Motion (LiftFX look()): 0.65 size, 0.7 speed, a dim flash, no camera kick.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local LIB = ReplicatedStorage:WaitForChild("GymAssets"):FindFirstChild("AbsoluteZeroVFX")

local ID = {
	flash = "rbxassetid://119792313445119", glint = "rbxassetid://81209078865265", ring = "rbxassetid://131447541702802",
	patch = "rbxassetid://79965927356277", tink = "rbxassetid://81970327954728", shatter = "rbxassetid://98827333247343",
}
local ICE, CORE, WHITE, NAVY = Color3.fromHex("6FD3F7"), Color3.fromHex("2FB8F5"), Color3.fromHex("F4FCFF"), Color3.fromHex("0B1E3F")
local SP, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
-- the HD look (Frost Titan, v3042): clear shell + dim core; never a tube light
local LOOK = { Shell = { ICE, SP, 0.58 }, Core = { CORE, NEON, 0.42 }, Chip = { ICE, SP, 0.5 } }

-- each group's pieces in the Blender frame (glb, Y up, base on y = 0): bbox centre + size (gate/az_report.json)
local GROUPS = {
	Spike = { h = 7.21, { "AZS_Shell", Vector3.new(0.04, 3.401, 0.03), "Shell" }, { "AZS_Core", Vector3.new(0.002, 2.585, 0), "Core" } },
	Ring = { h = 12.115, { "AZR_Shell", Vector3.new(0, 0.321, 0), "Shell" }, { "AZR_Core", Vector3.new(0, 0, 0), "Core" } },
	Shard = { h = 2.393, { "AZH_Shell", Vector3.new(0.003, 1.398, 0.002), "Shell" }, { "AZH_Core", Vector3.new(0.001, 1.4, 0), "Core" } },
}
-- group size reference axis: Spike / Shard by height (Y), Ring by width (X)
local AXIS = { Spike = "Y", Ring = "X", Shard = "Y" }

local Kit = {}
local live = {}
local conn = nil

local function tick()
	local now = os.clock()
	for i = #live, 1, -1 do
		local e = live[i]
		local t = (now - e.t0) * e.speed
		if t < 0 then continue end
		if t >= e.dur or not e.root.Parent then
			e.root:Destroy()
			table.remove(live, i)
			if e.onDone then e.onDone(e) end
			continue
		end
		e.update(t, e)
	end
	if #live == 0 and conn then conn:Disconnect() conn = nil end
end

local function run(e)
	e.t0 = os.clock() + (e.delay or 0)
	e.speed = e.speed or 1
	table.insert(live, e)
	if not conn then conn = RunService.RenderStepped:Connect(tick) end
	return e
end

local function ease(x) x = math.clamp(x, 0, 1) return 1 - (1 - x) ^ 3 end
local function fade(t, a, b) return 1 - math.clamp((t - a) / (b - a), 0, 1) end -- 1 until a, 0 by b

-- an HD group (Shell + Core) as a Model of anchored parts; set(e, cf, scale, alpha) poses it every frame
local function group(kind: string, size: number, parent)
	local g = GROUPS[kind]
	local model = Instance.new("Model")
	model.Name = "AZ_" .. kind
	local parts = {}
	for _, row in ipairs(g) do
		local tmpl = LIB and LIB:FindFirstChild(row[1])
		if tmpl then
			local p = tmpl:Clone()
			local look = LOOK[row[3]]
			p.Color, p.Material = look[1], look[2]
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Transparency = 1
			p.Parent = model
			table.insert(parts, { p = p, size = tmpl.Size, off = row[2], base = look[3] })
		end
	end
	-- unit = studs per Blender unit of this upload (the shell's measured axis / its Blender size)
	local unit = 1
	if parts[1] then unit = parts[1].size[AXIS[kind]] / g.h end
	local k = size / (g.h * unit) -- scale so the group's reference size = `size` studs
	model.Parent = parent
	return model, function(cf: CFrame, scale: Vector3 | number, alpha: number)
		local sv = typeof(scale) == "number" and Vector3.one * scale or scale
		for _, q in ipairs(parts) do
			local m = sv * k
			q.p.Size = Vector3.new(math.max(q.size.X * m.X, 0.02), math.max(q.size.Y * m.Y, 0.02), math.max(q.size.Z * m.Z, 0.02))
			q.p.CFrame = cf * CFrame.new(q.off * unit * m)
			q.p.Transparency = 1 - (1 - q.base) * math.clamp(alpha, 0, 1)
		end
	end
end

local function chip(i: number, size: number, parent)
	local tmpl = LIB and LIB:FindFirstChild("AZC" .. i)
	if not tmpl then return nil end
	local p = tmpl:Clone()
	p.Color, p.Material = LOOK.Chip[1], LOOK.Chip[2]
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Size = tmpl.Size / math.max(tmpl.Size.X, tmpl.Size.Y, tmpl.Size.Z) * size
	p.Transparency = 1
	p.Parent = parent
	return p
end

-- a camera-facing glow sprite (EEVEE render, white, tinted)
local function sprite(id: string, color: Color3, parent)
	local anchor = Instance.new("Part")
	anchor.Name = "AZ_Glow"
	anchor.Transparency, anchor.Size = 1, Vector3.new(0.1, 0.1, 0.1)
	anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.CastShadow = true, false, false, false, false
	local bb = Instance.new("BillboardGui")
	bb.LightInfluence, bb.AlwaysOnTop, bb.Adornee = 0, false, anchor
	bb.Brightness = 1.4
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency, img.Size, img.Image, img.ImageColor3 = 1, UDim2.fromScale(1, 1), id, color
	img.ImageTransparency = 1
	img.Parent = bb
	bb.Parent = anchor
	anchor.Parent = parent
	return anchor, bb, img
end

-- a flat soft decal on the floor (frost patch, ring glow): never a hard-edged slab
local function floorDecal(id: string, color: Color3, parent)
	local p = Instance.new("Part")
	p.Name = "AZ_FloorGlow"
	p.Transparency, p.Size = 1, Vector3.new(1, 0.05, 1)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	local d = Instance.new("Decal")
	d.Face, d.Texture, d.Color3, d.Transparency = Enum.NormalId.Top, id, color, 1
	d.Parent = p
	p.Parent = parent
	return p, d
end

local function sound(id: string, at: Vector3, volume: number, parent)
	local holder = Instance.new("Attachment")
	holder.WorldPosition = at
	local s = Instance.new("Sound")
	s.SoundId, s.Volume = id, volume
	s.RollOffMinDistance, s.RollOffMaxDistance = 8, 80
	s.Parent = holder
	holder.Parent = workspace.Terrain
	s:Play()
	game:GetService("Debris"):AddItem(holder, 2)
	return s
end

local function handsAt(character): Vector3?
	local a, b = character:FindFirstChild("LeftHand"), character:FindFirstChild("RightHand")
	if a and b then return (a.Position + b.Position) / 2 end
	local root = character:FindFirstChild("HumanoidRootPart")
	return root and root.Position + Vector3.new(0, 1.5, 0)
end

-- =========================================================================== Rep
function Kit.Rep(character, set, api)
	if not LIB then return false end
	local ground = api.floorAt(character)
	if not ground then return false end
	local calm, k, speed = api.look()
	local s = api.bodyScale(character) * k
	local folder = api.folder()
	-- thin frost ring at the feet: expands 0.45 -> 1, flat, fades by 0.5 s
	local model, pose = group("Ring", 3.8 * s, folder)
	local turn = CFrame.new(ground + Vector3.new(0, 0.06, 0)) * CFrame.Angles(0, math.random() * 6.28, 0)
	run({ root = model, dur = 0.5, speed = speed, update = function(t)
		local g = 0.45 + 0.55 * ease(t / 0.3)
		pose(turn, Vector3.new(g, 0.45, g), (calm and 0.55 or 0.85) * fade(t, 0.18, 0.5))
	end })
	-- crystal tink: a glint star at the bar (hands) + the tink sound
	local at = handsAt(character)
	if at then
		local anchor, bb, img = sprite(ID.glint, WHITE, folder)
		anchor.Position = at + Vector3.new((math.random() - 0.5) * 0.8, 0.3, 0)
		run({ root = anchor, dur = 0.32, speed = speed, update = function(t)
			local g = (t < 0.06 and t / 0.06 or 1 - (t - 0.06) / 0.26)
			bb.Size = UDim2.new(1.6 * s * (0.6 + 0.4 * g), 0, 1.6 * s * (0.6 + 0.4 * g), 0)
			img.Rotation = t * 140
			img.ImageTransparency = 1 - math.clamp(g, 0, 1) * (calm and 0.6 or 0.95)
		end })
		-- (10 Dec) the kit's rep sound now comes from Shared.VFX.LiftFX (Config.LiftFX.Sfx: LiftKitAbsoluteZeroRep)
	end
	return true
end

-- =========================================================================== Critical
function Kit.Critical(character, set, api, isLocal)
	if not LIB then return false end
	local ground = api.floorAt(character)
	if not ground then return false end
	local calm, k, speed = api.look()
	local s = api.bodyScale(character) * k
	local folder = api.folder()
	local flat = CFrame.new(ground)
	local camera = workspace.CurrentCamera
	local toCam = camera and (camera.CFrame.Position - ground) or Vector3.new(0, 0, 1)
	local camA = math.atan2(toCam.Z, toCam.X)
	local chest = ground + Vector3.new(0, 2.6 * s, 0)

	-- 1) white-hot freeze flash: a cyan halo + a white core (dim with Reduce Motion), gone by 0.35 s
	for i, layer in ipairs({ { ICE, 7.5, 0.85 }, { WHITE, 3.6, 1 } }) do
		local anchor, bb, img = sprite(ID.flash, layer[1], folder)
		anchor.Position = chest
		run({ root = anchor, dur = 0.38, speed = speed, update = function(t)
			local g = t < 0.04 and t / 0.04 or fade(t, 0.06, 0.38)
			local w = layer[2] * s * (0.75 + 0.35 * ease(t / 0.2))
			bb.Size = UDim2.new(w, 0, w, 0)
			img.Rotation = (i == 1 and 1 or -1) * t * 30
			img.ImageTransparency = 1 - g * layer[3] * (calm and 0.35 or 1)
		end })
	end

	-- 2) frost ring shock: the HD ring sweeps out (0.4 -> 1 in 0.22 s) + a flat ring glow under it
	local turn = flat * CFrame.Angles(0, math.random() * 6.28, 0)
	local rModel, rPose = group("Ring", 8.6 * s, folder)
	run({ root = rModel, dur = 0.75, speed = speed, update = function(t)
		local g = 0.4 + 0.6 * ease(t / 0.22)
		rPose(turn * CFrame.new(0, 0.08, 0), Vector3.new(g, 0.7, g), fade(t, 0.3, 0.75))
	end })
	local gPart, gDecal = floorDecal(ID.ring, ICE, folder)
	run({ root = gPart, dur = 0.6, speed = speed, update = function(t)
		local w = 9.5 * s * (0.45 + 0.55 * ease(t / 0.22))
		gPart.Size = Vector3.new(w, 0.05, w)
		gPart.CFrame = turn * CFrame.new(0, 0.1, 0)
		gDecal.Transparency = 1 - (calm and 0.5 or 0.9) * fade(t, 0.12, 0.6)
	end })

	-- 3) soft frost patch: in by 0.12 s, holds, fades by 1.4 s (the soft decal of the Frost Titan feet; no hard edge)
	local pPart, pDecal = floorDecal(ID.patch, Color3.fromHex("DFF6FF"), folder)
	pPart.Size = Vector3.new(7.4 * s, 0.05, 7.4 * s)
	pPart.CFrame = turn * CFrame.new(0, 0.05, 0)
	run({ root = pPart, dur = 1.4, speed = speed, update = function(t)
		pDecal.Transparency = 1 - 0.55 * math.clamp(t / 0.12, 0, 1) * fade(t, 0.7, 1.4)
	end })

	-- 4) ice spikes erupt in a ring, the far 240 degrees only (nothing between the camera and the lifter); knee-to-waist
	local n = calm and 4 or 6
	for i = 1, n do
		local a = camA + math.rad(60) + ((i - 0.5) / n) * math.rad(240) + (math.random() - 0.5) * 0.2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local at = ground + dir * (2.7 + math.random() * 0.5) * s
		local h = (1.9 + math.random() * 0.8) * s
		local base = CFrame.lookAt(at, at + dir) * CFrame.Angles(-0.38, 0, 0) -- lean outward
			* CFrame.Angles(0, math.random() * 6.28, 0) * CFrame.new(0, -0.15 * s, 0)
		local model, pose = group("Spike", h, folder)
		run({ root = model, dur = 1.15, delay = (i % 2) * 0.03, speed = speed, update = function(t)
			local up = t < 0.12 and ease(t / 0.12) * 1.08 or (t < 0.2 and 1.08 - 0.08 * (t - 0.12) / 0.08 or 1)
			local sink = math.clamp((t - 0.8) / 0.35, 0, 1)
			local g = up * (1 - 0.55 * sink)
			pose(base * CFrame.new(0, -h * (1 - math.min(up, 1)) * 0.35, 0), Vector3.new(1 - 0.2 * sink, g, 1 - 0.2 * sink), fade(t, 0.8, 1.15))
		end })
	end

	-- 5) shards: fly up out of the frost, HANG a beat (slow spin + bob), then SHATTER into chips (+ sound)
	local mine = isLocal ~= false
	local count = mine and (calm and 3 or 5) or 3
	local hang, burst = 0.2, 0.62
	for i = 1, count do
		local a = camA + math.rad(75) + ((i - 0.5) / count) * math.rad(210) + (math.random() - 0.5) * 0.3
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local from = ground + dir * 1.2 * s
		local to = ground + dir * (2.2 + math.random() * 0.8) * s + Vector3.new(0, (2.6 + math.random() * 1.6) * s, 0)
		local tilt = CFrame.Angles(math.random() * 0.9 - 0.45, math.random() * 6.28, math.random() * 0.9 - 0.45)
		local L = (0.95 + math.random() * 0.35) * s
		local model, pose = group("Shard", L, folder)
		local where = to
		run({ root = model, dur = burst, speed = speed, update = function(t)
			local f = ease(t / hang)
			where = from:Lerp(to, f) + Vector3.new(0, t > hang and math.sin((t - hang) * 9) * 0.06 * s or 0, 0)
			local spin = CFrame.Angles(0, t * (t < hang and 9 or 1.5), 0)
			-- a white-hot flicker on the last frames before it breaks
			local g = t > burst - 0.06 and 1.15 or 1
			pose(CFrame.new(where) * tilt * spin * CFrame.new(0, -L * 0.55, 0), g * math.min(1, 0.3 + f), 1)
		end, onDone = function()
			if not mine and i > 2 then return end
			for c = 1, 3 do
				local p = chip(c, (0.32 - c * 0.06) * s * 1.6, folder)
				if p then
					local d = (dir + Vector3.new((math.random() - 0.5) * 1.4, 0, (math.random() - 0.5) * 1.4)).Unit
					local out, up = (4 + math.random() * 3) * s, (3 + math.random() * 3) * s
					local rot = CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
					local start = where
					run({ root = p, dur = 0.6, speed = speed, update = function(t)
						local pos = start + d * out * t + Vector3.new(0, up * t - 22 * t * t, 0)
						if pos.Y < ground.Y + 0.1 then pos = Vector3.new(pos.X, ground.Y + 0.1, pos.Z) end
						p.CFrame = CFrame.new(pos) * rot * CFrame.Angles(t * 12, t * 7, 0)
						p.Transparency = 1 - (1 - LOOK.Chip[3]) * fade(t, 0.3, 0.6)
					end })
				end
			end
		end })
	end
	if mine then
		-- (10 Dec) the sting (frost whomp + shatter) now comes from Shared.VFX.LiftFX (LiftKitAbsoluteZeroSting)
		api.cameraKick(0.8)
	end
	return true
end

Kit.Colors = { ice = ICE, core = CORE, white = WHITE, navy = NAVY }
return Kit
