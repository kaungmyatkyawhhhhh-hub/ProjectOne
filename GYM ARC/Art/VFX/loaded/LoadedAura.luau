--!nonstrict
-- LoadedAura (22 Dec 2026, vault GYM ARC/VFX direction.md: "LOADED" = power is weight). CLIENT ONLY.
-- v2 "ECLIPSE": one solid back plate (own Blender meshes) that IS the light source: light burns off its groove on both faces,
-- pours from its two lower ends and pools on the floor. Six Beams with our own art, plus a few knurl chips.
-- Same handle API as AuraVFX, which hands over any look listed in LoadedAura.Looks:
--   Build(character, look, {others}) / :SetPower(0..1) / :SetLOD(0 full, 1 no particles, 2 off) / :Burst() / :Destroy()
--   LoadedAura.Rig(look, scale) -> { model, place(cf, open, swing), dress(k) }  the back piece alone (the roll reveal uses it)
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = script.Parent.Parent
local MESHES = script.Parent:WaitForChild("LoadedMeshes")

local C = Color3.fromHex
local CHIP = "rbxassetid://85326621530302"
local CHALK = "rbxassetid://90288362701344"

local LoadedAura = {}
LoadedAura.__index = LoadedAura
-- each mesh: group (plate | wreath), material, colour. tongue = flame flipbook with its colours baked in.
LoadedAura.Looks = {
	living_legend = {
		live = true, hero = true, gold = true, mesh = "legend", light = C("#FFC24A"), chip = { C("#FFF3C8"), C("#FFC24A") },
		corona = { "rbxassetid://74537064602955", "rbxassetid://111611155868249" }, fall = "rbxassetid://115535465048627", pool = "rbxassetid://128182171702101",
		parts = {
			PlateGold = { "plate", Enum.Material.Metal, C("#B9791F") },
			PlateDark = { "plate", Enum.Material.Metal, C("#1E1A16") },
			PlateLit = { "plate", Enum.Material.Neon, C("#FFE2A0") },
			WreathGold = { "wreath", Enum.Material.Metal, C("#A8691A") },
			WreathStem = { "wreath", Enum.Material.Metal, C("#5A3A12") },
		},
	},
	-- (23 Dec) half cracked basalt, half ice (vault Art/VFX/elemental). falls = left, right; a lit part's 4th value = its three build-up colours
	elemental = {
		live = true, hero = true, mesh = "elemental", bright = 1.1, light = C("#FFD2B0"), chip = { C("#FFE0B0"), C("#FF7A2E") },
		corona = { "rbxassetid://105022238227439", "rbxassetid://109253080879901" }, falls = { "rbxassetid://128409772171352", "rbxassetid://127491416628606" }, pool = "rbxassetid://114794290861531", room = { C("#8A8480"), C("#DCD6D0") },
		parts = {
			BasaltRing = { "plate", Enum.Material.SmoothPlastic, C("#6A6664") },
			BasaltWing = { "wreath", Enum.Material.SmoothPlastic, C("#6A6664") },
			MoltenRing = { "plate", Enum.Material.Neon, C("#FF7A1C"), { C("#3A1404"), C("#8A3406"), C("#C2500E") } },
			MoltenWing = { "wreath", Enum.Material.Neon, C("#FF7A1C"), { C("#3A1404"), C("#8A3406"), C("#C2500E") } },
			IceRing = { "plate", Enum.Material.SmoothPlastic, C("#BFE6FA") },
			IceWing = { "wreath", Enum.Material.SmoothPlastic, C("#BFE6FA") },
			CoreRing = { "plate", Enum.Material.Neon, C("#BDEFFF"), { C("#04122E"), C("#0A3C8A"), C("#2A86D8") } },
			CoreWing = { "wreath", Enum.Material.Neon, C("#BDEFFF"), { C("#04122E"), C("#0A3C8A"), C("#2A86D8") } },
			Steel = { "plate", Enum.Material.Metal, C("#77777C") },
			SteelLit = { "plate", Enum.Material.Neon, C("#FFF1E0") },
		},
	},
	-- (23 Dec) the two Legendaries (vault Art/VFX/legendary_back.py): smaller, one light sheet fewer, and the roll keeps its card (hero = the big scene, Mythic only)
	forged = {
		live = false, quiet = true, mesh = "forged", bright = 1.0, light = C("#FFB070"), chip = { C("#FFD9A0"), C("#FF6A1E") },
		corona = { "rbxassetid://133402459134481" }, fall = "rbxassetid://108138841035849", pool = "rbxassetid://73018654684123",
		parts = {
			Iron = { "plate", Enum.Material.Metal, C("#747A83") },
			Web = { "plate", Enum.Material.Metal, C("#6E7682") },
			IronWarm = { "plate", Enum.Material.Metal, C("#FFC8A0") },
			Molten = { "plate", Enum.Material.Neon, C("#FF6A1E") },
			Tip = { "plate", Enum.Material.Neon, C("#FF9A3C") },
			Steel = { "plate", Enum.Material.Metal, C("#8B929B") },
			Head = { "wreath", Enum.Material.Metal, C("#92979C") },
			Collar = { "wreath", Enum.Material.Metal, C("#868D95") },
			Grip = { "wreath", Enum.Material.SmoothPlastic, C("#8E5C34") },
			Leather = { "wreath", Enum.Material.SmoothPlastic, C("#5E3724") },
		},
	},
	gemstone = {
		live = false, quiet = true, mesh = "gemstone", bright = 1.0, light = C("#C9A6FF"), chip = { C("#E6D6FF"), C("#9A5CFF") },
		corona = { "rbxassetid://80999473842191" }, fall = "rbxassetid://108049821647105", pool = "rbxassetid://136099085529414",
		parts = {
			Silver = { "plate", Enum.Material.Metal, C("#B2B6BE") },
			Tray = { "plate", Enum.Material.SmoothPlastic, C("#4A4D54") },
			Spark = { "plate", Enum.Material.SmoothPlastic, C("#F4F7FF") },
			Gem = { "wreath", Enum.Material.SmoothPlastic, C("#CDA6F4") },
			Bezel = { "wreath", Enum.Material.Metal, C("#C9CCD2") },
		},
	},
}
local IRON = C("#26221F")
local function art(d) -- every light picture of a look
	return { d.corona[1], d.corona[2] or d.corona[1], if d.falls then d.falls[1] else d.fall, if d.falls then d.falls[2] else d.fall, d.pool }
end
LoadedAura.ArtReady = {} -- [look] = true once its light pictures are here
LoadedAura.Here = {} -- [look] = true once everything is downloaded (the roll plays the card scene until then)
local loading = {}
function LoadedAura.Use(look: any): boolean
	if LoadedAura.Looks[look] == nil then return false end
	-- the switch: live = false keeps the classic aura; in Studio the workspace attribute TestLoaded turns it on for captures
	local on = LoadedAura.Looks[look].live or (RunService:IsStudio() and workspace:GetAttribute("TestLoaded") == true)
	if on and not loading[look] then -- the art is ready before the first roll or burst needs it
		loading[look] = true
		task.spawn(function()
			-- PreloadAsync answers "Failure" for the rest of the visit once a picture has failed, even after it has arrived (seen in Play, 23 Dec).
			-- An ImageLabel keeps trying by itself, so tiny labels are the judge of the pictures.
			local gui = Instance.new("ScreenGui")
			gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "LoadedArt", false, -10
			local list = { CHIP, CHALK }
			for _, id in art(LoadedAura.Looks[look]) do table.insert(list, id) end
			for i, id in list do
				local l = Instance.new("ImageLabel")
				l.BackgroundTransparency, l.ImageTransparency, l.Image = 1, 0.98, id
				l.Size, l.Position = UDim2.fromOffset(2, 2), UDim2.fromOffset(i * 3, 0)
				l.Parent = gui
			end
			gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
			local function pictures(): boolean
				for _, l in gui:GetChildren() do if not l.IsLoaded then return false end end
				return true
			end
			task.spawn(function()
				local meshes = MESHES[LoadedAura.Looks[look].mesh]:GetChildren()
				while true do
					local failed = 0
					local ok = pcall(function()
						game:GetService("ContentProvider"):PreloadAsync(meshes, function(_, status)
							if status ~= Enum.AssetFetchStatus.Success then failed += 1 end
						end)
					end)
					if ok and failed == 0 then break end
					task.wait(2)
				end
				while not LoadedAura.ArtReady[look] and not pictures() do task.wait(0.1) end
				LoadedAura.Here[look] = true
			end)
			-- (a Beam whose picture isn't here yet draws a solid white square: no light until it is)
			while not pictures() do task.wait(0.1) end
			LoadedAura.WarmUp(look)
			LoadedAura.ArtReady[look] = true
			gui:Destroy()
		end)
	end
	return on
end

local function calm(): boolean
	local ok, Theme = pcall(require, Shared.UI.Theme)
	return ok and Theme.ReducedMotion and Theme.ReducedMotion() or false
end
local function NS(points)
	local k = {}
	for _, p in points do table.insert(k, NumberSequenceKeypoint.new(p[1], p[2], p[3] or 0)) end
	return NumberSequence.new(k)
end
local function backOut(t: number): number
	local u = t - 1
	return 1 + 2.4 * u * u * u + 1.4 * u * u
end

-- the back piece. open: 0 = locked together, 1 = wreath spread wide and plate small; swing in radians
function LoadedAura.Rig(look: string, scale: number)
	local def = LoadedAura.Looks[look]
	local model = MESHES[def.mesh]:Clone()
	model.Name = "LoadedBack"
	local pieces = {}
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			local d = def.parts[part.Name]
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow, part.Massless = true, false, false, false, false, true
			part.Material, part.Color = d[2], d[3]
			table.insert(pieces, { part = part, wreath = d[1] == "wreath", lit = d[2] == Enum.Material.Neon, color = d[3], steps = d[4],
				size = part.Size, off = part:GetAttribute("Off") })
		end
	end
	local rig = { model = model, pieces = pieces }
	local lastOpen, lastPlate
	function rig.place(cf: CFrame, open: number, swing: number, plate: number?)
		local plateOpen = plate or open
		for _, p in pieces do
			local k = scale * (if p.wreath then 1 + 0.38 * open else 1 - 0.22 * plateOpen)
			if open ~= lastOpen or plateOpen ~= lastPlate then p.part.Size = p.size * k end
			local at = cf * CFrame.Angles(0, 0, if p.wreath then -swing * 0.5 else swing) * CFrame.new(p.off * k)
			if p.weld then p.weld.C0 = at else p.part.CFrame = at end
		end
		lastOpen, lastPlate = open, plateOpen
	end
	function rig.weld(root: BasePart)
		for _, p in pieces do
			p.part.Anchored = false
			local w = Instance.new("Weld")
			w.Part0, w.Part1 = root, p.part
			w.Parent = p.part
			p.weld = w
		end
	end
	-- 0 = cold iron, unlit; 1 = its real metal
	function rig.dress(k: number)
		for _, p in pieces do p.part.Color = IRON:Lerp(p.color, k) end
	end
	function rig.fade(t: number)
		for _, p in pieces do p.part.LocalTransparencyModifier = t end
	end
	return rig
end

-- a flat sheet of light on a Beam (additive, seen from both sides). Length runs along the attachments' X, width along their Y (tested in Studio)
local function sheet(a: BasePart, b: BasePart, texture: string, props)
	local a0, a1, beam = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
	a0.Parent, a1.Parent = a, b
	beam.Texture, beam.TextureMode, beam.TextureLength, beam.TextureSpeed = texture, Enum.TextureMode.Stretch, 1, 0
	beam.LightInfluence, beam.LightEmission, beam.Brightness, beam.Segments, beam.FaceCamera = 0, 0.6, 1.5, 1, false
	beam.Transparency, beam.Color = NumberSequence.new(0), ColorSequence.new(Color3.new(1, 1, 1))
	beam.Attachment0, beam.Attachment1 = a0, a1
	for k, v in props or {} do beam[k] = v end
	beam.Parent = a0
	return { beam = beam, a0 = a0, a1 = a1 }
end
local UPRIGHT = CFrame.fromMatrix(Vector3.zero, Vector3.new(0, -1, 0), Vector3.new(1, 0, 0), Vector3.new(0, 0, 1)) -- X down, Y right
local FLAT = CFrame.fromMatrix(Vector3.zero, Vector3.new(1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, -1, 0)) -- lying on the floor
-- a picture's left half lands on the attachments' +Y: a look with two different sides needs its sheets turned to match the back piece
local UPRIGHT2 = UPRIGHT * CFrame.Angles(math.pi, 0, 0)
local FLAT2 = CFrame.fromMatrix(Vector3.zero, Vector3.new(0, 0, 1), Vector3.new(-1, 0, 0), Vector3.new(0, -1, 0))

-- a Beam only fetches its picture once it is really drawn (downloading it isn't enough: seen in Play, 2 s of white):
-- draw all of them for a moment, a hair wide and all but clear, right in front of the camera
function LoadedAura.WarmUp(look: string)
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "LoadedWarm", Vector3.new(0.05, 0.05, 0.05), 1
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	for _, id in art(LoadedAura.Looks[look]) do
		local q = sheet(part, part, id, { Width0 = 0.03, Width1 = 0.03 })
		q.a0.CFrame, q.a1.CFrame = CFrame.new(-0.015, 0, 0), CFrame.new(0.015, 0, 0)
		q.beam.LocalTransparencyModifier = 0.97
	end
	part.Parent = workspace
	local conn = RunService.RenderStepped:Connect(function()
		part.CFrame = workspace.CurrentCamera.CFrame * CFrame.new(0, 0, -1.5)
	end)
	task.wait(4)
	conn:Disconnect()
	part:Destroy()
end

local function emitter(parent, props)
	local e = Instance.new("ParticleEmitter")
	e.LightInfluence, e.Rate = 0, 0
	for k, v in props do e[k] = v end
	e.Parent = parent
	return e
end

function LoadedAura.Build(character: Model, look: string, opts)
	local def = LoadedAura.Looks[look]
	local root = character:FindFirstChild("HumanoidRootPart")
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local hum = character:FindFirstChildOfClass("Humanoid")
	if not def or not root or not torso or not hum then return nil end
	local head = character:FindFirstChild("Head")
	-- sized by the body itself (never by hats or held items)
	local floorY = -(hum.HipHeight + root.Size.Y / 2)
	local neckY = root.CFrame:PointToObjectSpace(torso.CFrame.Position).Y + torso.Size.Y * 0.5
	local tall = neckY - floorY
	local s = math.max(tall / 4, 0.5)
	local neck = torso.Size.Y * 0.5 + 0.1 * s
	local depth = torso.Size.Z * 0.5 + (if head then 0.35 else 0.3) * s + 0.25

	local self = setmetatable({ _own = {}, _conns = {}, _lod = 0, _power = 0, _s = s }, LoadedAura)
	local function own(x) table.insert(self._own, x) return x end
	local folder = workspace:FindFirstChild("AuraLocal")
	if not folder then folder = Instance.new("Folder") folder.Name = "AuraLocal" folder.Parent = workspace end

	local rig = LoadedAura.Rig(look, 0.76 * s)
	own(rig.model)
	rig.weld(torso)
	self._rig = rig

	-- the floor pad: the light pools on it, chips lift off
	local pad = own(Instance.new("Part"))
	pad.Name, pad.Transparency, pad.Size = "LoadedPad", 1, Vector3.new(3.4 * s, 0.1, 2.4 * s)
	pad.CanCollide, pad.CanQuery, pad.CanTouch, pad.Massless, pad.CastShadow = false, false, false, true, false
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0 = root, pad, CFrame.new(0, floorY + 0.06, 0.25 * s)
	w.Parent = pad
	local share = if UserInputService.TouchEnabled then 0.5 else 1
	local okLow, LowEnd = pcall(require, Shared.LowEnd)
	if okLow and LowEnd.IsLowEnd() then share = 0.5 end
	if opts and opts.others then share = 0.5 end
	self._share = share
	local GRID, ONCE = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot
	local BOX, SURF = Enum.ParticleEmitterShape.Cylinder, Enum.ParticleEmitterShapeStyle.Surface
	-- the light. gain = how strong the sheet is at full power
	local base = CFrame.new(0, neck, depth)
	local K = 0.76 * s -- (same scale as the rig; the art is 10 x 10 at scale 1, its groove on the plate's groove)
	local sheets = {
		{ q = sheet(torso, torso, def.corona[1]), z = 0, gain = 1, amp = 0.10, hz = 0.43, turn = 1 }, -- inside the plate: the leaves stay solid from both sides
		{ q = sheet(torso, torso, def.corona[1], { ZOffset = 0.05 }), z = -0.26, gain = 0.20, amp = 0.05, hz = 0.43, turn = 1 },
		{ q = sheet(torso, torso, def.corona[1]), z = 0.26, gain = 0.10, amp = 0.05, hz = 0.43, turn = 1 },
	}
	if share == 1 and not def.quiet then table.insert(sheets, { q = sheet(torso, torso, def.corona[2]), z = 0.04, gain = 0.80, amp = 0.22, hz = 0.31, turn = -1 }) end
	for _, l in sheets do l.q.beam.Brightness = def.bright or 1.5 end
	local falls = {}
	for i, side in { -1, 1 } do
		local f = sheet(torso, pad, art(def)[2 + i], { TextureMode = Enum.TextureMode.Wrap, TextureLength = 4 * s, TextureSpeed = 0.55, Segments = 4,
			Width0 = 0.55 * s, Width1 = 1.35 * s, Transparency = NS({ { 0, 0.35 }, { 0.12, 0 }, { 0.7, 0.15 }, { 1, 0.75 } }) })
		f.a0.CFrame = base * CFrame.new(side * 1.42 * K, -1.62 * K, 0) * UPRIGHT
		f.a1.CFrame = CFrame.new(side * 1.75 * s, 0, depth - 0.25 * s + 0.15) * UPRIGHT
		table.insert(falls, f)
	end
	local pool = sheet(pad, pad, def.pool, { Width0 = 6.6 * s, Width1 = 6.6 * s })
	local flat, upright = if def.falls then FLAT2 else FLAT, if def.falls then UPRIGHT2 else UPRIGHT
	pool.a0.CFrame, pool.a1.CFrame = flat * CFrame.new(-3.3 * s, 0, 0), flat * CFrame.new(3.3 * s, 0, 0)
	self._beams = { falls[1].beam, falls[2].beam, pool.beam }
	for _, l in sheets do table.insert(self._beams, l.q.beam) end
	for _, b in self._beams do own(b.Attachment0) own(b.Attachment1) end
	self._chip = emitter(pad, {
		Name = "Chip", Texture = CHIP, LightEmission = 0.5, Brightness = 1.6, Color = ColorSequence.new(def.chip[1], def.chip[2]),
		Shape = BOX, ShapeStyle = SURF, Size = NS({ { 0, 0 }, { 0.12, 0.3 * s, 0.08 * s }, { 0.7, 0.22 * s }, { 1, 0 } }),
		Lifetime = NumberRange.new(1.1, 1.6), Speed = NumberRange.new(2 * s, 3.2 * s), Drag = 0.8, EmissionDirection = Enum.NormalId.Top,
		SpreadAngle = Vector2.new(10, 10), Rotation = NumberRange.new(-20, 20), RotSpeed = NumberRange.new(-50, 50),
	})
	self._chalk = emitter(pad, {
		Name = "Chalk", Texture = CHALK, FlipbookLayout = GRID, FlipbookMode = ONCE, LightEmission = 0, Transparency = NS({ { 0, 0.15 }, { 1, 0.35 } }),
		Shape = BOX, ShapeStyle = SURF, Size = NS({ { 0, 1.2 * s }, { 1, 2.4 * s } }), Lifetime = NumberRange.new(0.5, 0.75),
		Speed = NumberRange.new(3 * s, 5 * s), Drag = 5, EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(80, 80),
		Rotation = NumberRange.new(0, 360),
	})
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows = def.light, 11 * s, 0, false
	light.Parent = own(Instance.new("Attachment"))
	light.Parent.CFrame = CFrame.new(0, 2 * s, 1.2 * s)
	light.Parent.Parent = pad
	self._light = light

	local lying = 0
	local clock = math.random() * 10
	table.insert(self._conns, RunService.RenderStepped:Connect(function(dt)
		if self._lod >= 2 then return end
		clock += dt
		local still = calm()
		-- a slow heavy swing with a clunk every 4 s: it drops 8 degrees and catches
		local c = clock % 4
		local clunk = if c < 0.35 then backOut(c / 0.35) else 1 - math.clamp((c - 0.35) / 3.65, 0, 1)
		local swing = if still then 0 else math.rad(8) * (clunk - 0.5)
		local open = 0
		if self._burst then
			local b = os.clock() - self._burst
			if b < 0.2 then open = 1 - (1 - b / 0.2) ^ 2
			elseif b < 0.28 then open = 1 - backOut((b - 0.2) / 0.08)
			else self._burst = nil end
			if b >= 0.2 and not self._hit then
				self._hit = true
				self._chip:Emit(math.floor(7 * share))
				self._chalk:Emit(math.floor(3 * share))
				self._kick = os.clock()
			end
		end
		local kick = if self._kick then math.max(0, 1 - (os.clock() - self._kick) / 0.5) else 0
		-- the breath in: the light is sucked back into the groove, then the hit throws it out half as far again
		local suck = if self._burst and open > 0 then open else 0
		local power = 0.72 + 0.28 * self._power
		light.Brightness = 2.2 * power * (1 - 0.7 * suck) + 4 * kick * kick
		-- lying on a bench or tipped over: the back piece would cut through the floor, so it folds away
		local up = torso.CFrame.UpVector.Y
		lying = math.clamp(lying + (if up < 0.55 then dt else -dt) * 6, 0, 1)
		-- (also gone whenever your body is: first person, the title screen, cutscenes)
		local hide = math.max(lying, torso.LocalTransparencyModifier)
		rig.fade(hide)
		self._chip.LocalTransparencyModifier, self._chalk.LocalTransparencyModifier = hide, hide
		light.Enabled = hide < 1
		rig.place(base, open, swing)
		local shown = if LoadedAura.ArtReady[look] then 1 - hide else 0
		for _, l in sheets do
			local wave = if still then 0 else math.sin(clock * l.hz * math.pi * 2)
			local k = 5 * K * (1 + 0.035 * wave * l.turn - 0.32 * suck + 0.42 * kick * kick)
			local at = base * CFrame.new(0, 0, l.z * K) * CFrame.Angles(0, 0, swing * 0.5 * l.turn) * upright
			l.q.a0.CFrame, l.q.a1.CFrame = at * CFrame.new(-k, 0, 0), at * CFrame.new(k, 0, 0)
			local b = l.q.beam
			b.Width0, b.Width1 = 2 * k, 2 * k
			local g = l.gain * power * (1 - 0.75 * suck) * (1 - l.amp * (0.5 + 0.5 * wave * l.turn)) + 0.25 * kick * kick
			b.LocalTransparencyModifier = 1 - math.clamp(g, 0, 1) * shown
		end
		for _, f in falls do f.beam.LocalTransparencyModifier = 1 - (0.9 * power * (1 - suck)) * shown end
		pool.beam.LocalTransparencyModifier = 1 - (0.8 * power * (1 - 0.6 * suck)) * shown
		falls[1].beam.TextureSpeed = if still then 0 else 0.55 + 0.5 * kick
		falls[2].beam.TextureSpeed = falls[1].beam.TextureSpeed
	end))

	rig.place(base, 0, 0)
	rig.model.Parent = folder
	pad.Parent = folder
	self:SetPower(0.15)
	return self
end

function LoadedAura:_apply()
	local on = self._lod == 0 and not calm()
	self._chip.Rate = if on then (3 + 3 * self._power) * self._share else 0
	self._light.Enabled = self._lod < 2
	for _, b in self._beams do b.Enabled = self._lod < 2 end
	for _, p in self._rig.pieces do p.part.Transparency = if self._lod < 2 then 0 else 1 end
end
function LoadedAura:SetPower(p: number)
	self._power = math.clamp(p, 0, 1)
	self:_apply()
end
function LoadedAura:SetLOD(l: number)
	if l == self._lod then return end
	self._lod = l
	self:_apply()
end
function LoadedAura:Burst()
	if self._lod > 0 or calm() or self._burst then return end
	self._hit = false
	self._burst = os.clock()
end
function LoadedAura:Destroy()
	for _, c in self._conns do c:Disconnect() end
	for _, x in self._own do x:Destroy() end
end
return LoadedAura
