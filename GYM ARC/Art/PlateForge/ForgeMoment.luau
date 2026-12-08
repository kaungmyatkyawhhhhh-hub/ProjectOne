------------------------------------------------------------------------
-- The FORGE MOMENT v2 (8 Dec 2026, worker lift-fx; owner: "the plate forging animation is so bad")
-- Study: vault GYM ARC/Research/forge_moment_study_2026-12-08. Meshes: GymAssets.PlateForgeFX (asset 89735201813435,
-- vault Art/PlateForge/build_forge.py, roblox-3d-model-from-sheet: Gemini sheet + build spec + IoU gates).
-- ~2.2 s, one hot thing on a dark stage, every hit SEEN:
--   0.00  a light dim (never catches taps: the shop's BUY keeps working), the stage pops in, the plate drops on the anvil,
--         already orange-hot with an ember glow behind it
--   0.30 / 0.62 / 0.94  the hammer swings down (wind-up -> fast strike), impact frame: white-orange flash, spark streak
--         meshes + ember chips fly, the plate squashes, a 3 px shake, a clank (3 pitches); each hit heats it more
--   1.05-1.55  the quench: the hammer lifts away, a hiss + steam, the plate cools from white-hot to its tier colour, a
--         ring flash in the tier colour
--   1.50  the reveal card (kit card): the plate name in its tier colour + "+N heavier weights on every machine"
--   2.20  fades out (2.45 gone). Tap the stage = jump to the reveal. A new buy restarts it on the new plate at once.
-- Reduced Motion: no swing, shake or sparks: the plate cools on the anvil (0.35 s) and the card shows.
------------------------------------------------------------------------
local PF_LIB = ReplicatedStorage:WaitForChild("GymAssets"):FindFirstChild("PlateForgeFX")
local PF_SND = { Clank = { "rbxassetid://88601470237415", "rbxassetid://123841450172423", "rbxassetid://77537735316339" }, Hiss = "rbxassetid://84772219842702" }
local PF_FLASH = "rbxassetid://119792313445119" -- (EEVEE glow render, the ABSOLUTE ZERO kit's flash, white: tinted here)
local PF_RING = "rbxassetid://131447541702802"
local PF_PUFF = "rbxassetid://103857845686175" -- the toon puff flipbook (4x4)
local HOT, WHITE_HOT = Color3.fromHex("#FF5A10"), Color3.fromHex("#FFE9B0")

local momentGui = Theme.ScreenGui({ Name = "ForgeMoment", DisplayOrder = 60, Enabled = false, Parent = player:WaitForChild("PlayerGui") })
momentGui.ScreenInsets = Enum.ScreenInsets.None
-- a light dim that never takes input (Active false): repeat buys go straight through to the shop
local dim = New("Frame", { Name = "Dim", Active = false, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
	Size = UDim2.fromScale(1, 1), Parent = momentGui })
local momentRoot = Kit.Root(momentGui)
-- the stage: tap it to skip (only the stage takes the tap)
local holder = New("TextButton", { Name = "StageHolder", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.36), Size = UDim2.fromOffset(380, 270), Parent = momentRoot })
local holderScale = New("UIScale", { Parent = holder })
local glowBack = AlterFX.Image(holder, "ember", { Name = "HeatGlow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(300, 300), ImageTransparency = 1, ZIndex = 1 })
local stage = New("ViewportFrame", { Name = "Stage", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1), Ambient = Color3.fromHex("#6A6470"), LightColor = Color3.fromHex("#FFD2A0"), LightDirection = Vector3.new(-0.4, -1, 0.5),
	ZIndex = 2, Parent = holder })
local stageCam = Instance.new("Camera")
stageCam.FieldOfView = 32
stageCam.CFrame = CFrame.lookAt(Vector3.new(-9.5, 5.2, 7.0), Vector3.new(0, 1.0, 0))
stageCam.Parent = stage
stage.CurrentCamera = stageCam
-- glow sprites over the stage (UI: a ViewportFrame can't glow)
local function overlay(name: string, image: string, z: number)
	return New("ImageLabel", { Name = name, BackgroundTransparency = 1, Image = image, ImageTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(160, 160), ZIndex = z, Parent = holder })
end
local flash = overlay("Flash", PF_FLASH, 4)
local ringFlash = overlay("Ring", PF_RING, 3)
local steam = {}
for i = 1, 3 do
	local s = overlay("Steam" .. i, PF_PUFF, 4)
	s.ImageRectSize = Vector2.new(256, 256) -- (1024 flipbook / 4)
	steam[i] = s
end

-- the anvil + hammer (MeshParts in one frame each; offsets = the glb's piece centres, gate/report)
local PIECES = {
	Anvil = { { "PF_Anvil", Vector3.new(0.025, 2.219, -0.005) }, { "PF_AnvilFace", Vector3.new(-0.148, 4.178, 0.005) } },
	Hammer = { { "PF_HammerHead", Vector3.new(-5.25, 0, 0) }, { "PF_HammerHandle", Vector3.new(-3.0, 0, 0) }, { "PF_HammerWrap", Vector3.new(-0.85, 0, 0) } },
}
local COLORS = { PF_Anvil = "#2E3138", PF_AnvilFace = "#5A606B", PF_HammerHead = "#5B616C", PF_HammerHandle = "#8A5A32", PF_HammerWrap = "#3B2A20" }
-- studs per glb unit of this upload (the anvil's measured length / its Blender length 7.98)
local UNIT = 1
do local t = PF_LIB and PF_LIB:FindFirstChild("PF_Anvil") if t then UNIT = t.Size.X / 7.98 end end
local function rig(kind: string, scale: number)
	scale = scale / UNIT
	local list = {}
	for _, row in ipairs(PIECES[kind]) do
		local t = PF_LIB and PF_LIB:FindFirstChild(row[1])
		if t then
			local p = t:Clone()
			p.Size = t.Size * scale
			p.Color = Color3.fromHex(COLORS[row[1]])
			p.Material = Enum.Material.SmoothPlastic
			p.Reflectance = 0.08
			p.Anchored = true
			p.Parent = stage
			table.insert(list, { p = p, off = row[2] * scale * UNIT })
		end
	end
	return function(cf: CFrame)
		for _, q in ipairs(list) do q.p.CFrame = cf * CFrame.new(q.off) end
	end
end
local ANVIL_S = 0.42 -- (8 x 4.4 studs -> 3.4 x 1.85 on the stage)
local ANVIL_TOP = 4.375 * ANVIL_S
local poseAnvil = rig("Anvil", ANVIL_S)
poseAnvil(CFrame.new(0, -1.2, 0) * CFrame.Angles(0, math.rad(90), 0)) -- horn toward the camera's left
local poseHammer = rig("Hammer", 0.4)
local FACE_Y = -1.2 + ANVIL_TOP -- the anvil's working face
-- the hand, off stage at the back: the head (centre 5.25 x 0.4 = 2.1 from the grip, half height 0.57) lands on the plate
local GRIP = Vector3.new(0, FACE_Y + 0.12 + 0.57, -2.1)
-- the hammer swings about the grip: angle 0 = head down on the plate, positive = raised
local function hammerAt(angle: number)
	-- the handle points from the grip toward the plate (local -X), the striking face down (-Y) at angle 0
	local toPlate = CFrame.lookAt(GRIP, Vector3.new(0, GRIP.Y, 0)) * CFrame.Angles(0, math.rad(-90), 0) -- local -X -> the plate
	poseHammer(toPlate * CFrame.Angles(0, 0, -angle))
end
hammerAt(math.rad(70))

local stamp = Kit.Card({ Name = "Reveal", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.fromOffset(330, 62), ZIndex = 6, Parent = holder })
local revealScale = New("UIScale", { Parent = stamp })
local revealName = Kit.Text({ Name = "Name", Text = "", Font = "Title", TextSize = 26, Upper = true, AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.new(1, -16, 0, 30), ZIndex = 7, Parent = stamp })
revealName:SetAttribute("KeepColor", true)
local revealSub = Kit.Text({ Name = "Sub", Text = "", Font = "Strong", TextSize = 13, AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 37), Size = UDim2.new(1, -16, 0, 17), ZIndex = 7, Parent = stamp })
local skipHint = Kit.Text({ Name = "Skip", Text = "TAP TO SKIP", Font = "Label", TextSize = 11, AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, -4), Size = UDim2.fromOffset(200, 14), ZIndex = 6, Parent = holder })

local function sound(id: string, volume: number, pitch: number?)
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed = id, volume, pitch or 1
	s.Parent = game:GetService("SoundService")
	s:Play()
	game:GetService("Debris"):AddItem(s, 2)
end

-- spark streaks + ember chips flying off the impact point (MeshParts in the stage, keyed: out fast, gravity, fade by 0.45 s)
local live = {}
local function burst(at: Vector3, count: number)
	local streak = PF_LIB and PF_LIB:FindFirstChild("PF_Spark")
	for i = 1, count do
		local chip = i % 3 == 0
		local t = PF_LIB and PF_LIB:FindFirstChild(chip and ("PF_Chip" .. (i % 9 // 3 + 1)) or "PF_Spark")
		if t then
			local p = t:Clone()
			p.Anchored = true
			p.Material = Enum.Material.Neon
			p.Color = if chip then Color3.fromHex("#FF9A2E") else Color3.fromHex("#FFD27A")
			p.Size = t.Size * (if chip then 0.16 else 0.07 + math.random() * 0.04)
			p.Parent = stage
			local a = math.random() * math.pi * 2
			local dir = Vector3.new(math.cos(a), 0.55 + math.random() * 0.9, math.sin(a)).Unit
			table.insert(live, { p = p, at = at, dir = dir, v = (5 + math.random() * 4) * (if chip then 0.6 else 1), t0 = os.clock(), life = 0.38 + math.random() * 0.12,
				spin = CFrame.Angles(math.random() * 6, math.random() * 6, 0) })
		end
	end
	local _ = streak
end
RunService.RenderStepped:Connect(function()
	if #live == 0 then return end
	local now = os.clock()
	for i = #live, 1, -1 do
		local e = live[i]
		local t = now - e.t0
		if t > e.life then
			e.p:Destroy()
			table.remove(live, i)
		else
			local pos = e.at + e.dir * e.v * t + Vector3.new(0, -9 * t * t, 0)
			local vel = e.dir * e.v + Vector3.new(0, -18 * t, 0)
			-- streaks fly tip first (the mesh's tip is -X): align -X with the velocity
			e.p.CFrame = CFrame.lookAt(pos, pos + vel) * CFrame.Angles(0, math.rad(-90), 0) * (if e.p.Name == "PF_Spark" then CFrame.identity else e.spin)
			e.p.Transparency = math.clamp((t / e.life - 0.55) / 0.45, 0, 1)
		end
	end
end)

local momentToken = 0
local skipped = false
holder.Activated:Connect(function() skipped = true end)
-- a stage point -> its spot on the stage (own projection: a ViewportFrame camera's WorldToViewportPoint isn't reliable)
local function screenOf(world: Vector3): UDim2
	local rel = stageCam.CFrame:PointToObjectSpace(world)
	local size = stage.AbsoluteSize
	local tanY = math.tan(math.rad(stageCam.FieldOfView / 2))
	local aspect = size.X / math.max(size.Y, 1)
	local depth = math.max(-rel.Z, 0.1)
	return UDim2.fromScale(0.5 + rel.X / (depth * tanY * aspect) / 2, 0.5 - rel.Y / (depth * tanY) / 2)
end

local function playMoment(k: number, info)
	momentToken += 1
	local mine = momentToken
	skipped = false
	local tier = PlateTiers.Get(k)
	local reduced = Theme.ReducedMotion()
	local old = stage:FindFirstChild("ForgePlate")
	if old then old:Destroy() end
	local plate = PlateLook.Build(plateSpec(k), true)
	plate.Name = "ForgePlate"
	plate:ScaleTo(1.55 / PlateLook.Diameter(plateSpec(k)))
	local rest = CFrame.new(0, FACE_Y + 0.08, 0) * CFrame.Angles(0, 0, math.rad(90)) -- lying flat on the face
	local parts, trueColors = {}, {}
	for _, p in ipairs(plate:GetDescendants()) do
		if p:IsA("BasePart") then
			table.insert(parts, p)
			trueColors[p] = p.Color
		end
	end
	plate.Parent = stage
	local function paint(heat: number)
		-- 0 = its own colour, 1 = orange-hot, above 1 toward white-hot
		local c = if heat > 1 then HOT:Lerp(WHITE_HOT, math.clamp(heat - 1, 0, 1)) else nil
		for _, p in ipairs(parts) do
			if p.Transparency < 1 then p.Color = c or trueColors[p]:Lerp(HOT, heat) end
		end
		glowBack.ImageTransparency = 1 - math.clamp(heat, 0, 1.4) / 1.4 * 0.85
		glowBack.ImageColor3 = HOT:Lerp(WHITE_HOT, math.clamp(heat - 1, 0, 1))
	end
	local tc = tierColor(k)
	revealName.Text, revealName.TextColor3 = tier.name .. " PLATES", tc:Lerp(Color3.new(1, 1, 1), 0.25)
	local count = type(info) == "table" and tonumber(info.count) or nil
	revealSub.Text = (if count and count > 1 then "x" .. count .. " · " else "") .. string.format("+%d heavier weights on every machine", PlateTiers.Steps)
	stamp.Visible = false
	skipHint.Visible = not reduced
	flash.ImageTransparency, ringFlash.ImageTransparency = 1, 1
	for _, s in ipairs(steam) do s.ImageTransparency = 1 end
	momentGui.Enabled = true
	TweenService:Create(dim, TweenInfo.new(0.15), { BackgroundTransparency = 0.45 }):Play()
	holderScale.Scale = if reduced then 1 else 0.82
	if not reduced then TweenService:Create(holderScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play() end
	local function alive() return momentToken == mine end
	local function waitOr(seconds: number)
		local t = os.clock()
		while os.clock() - t < seconds do
			if skipped or not alive() then return false end
			RunService.RenderStepped:Wait()
		end
		return true
	end
	local impact = Vector3.new(0, FACE_Y + 0.2, 0)
	if reduced then
		hammerAt(math.rad(70))
		plate:PivotTo(rest)
		local c0 = os.clock()
		while os.clock() - c0 < 0.35 and alive() do paint(1 - (os.clock() - c0) / 0.35) RunService.RenderStepped:Wait() end
	else
		-- the drop (already hot)
		paint(0.75)
		hammerAt(math.rad(70))
		local t0 = os.clock()
		while os.clock() - t0 < 0.2 and not skipped and alive() do
			local f = (os.clock() - t0) / 0.2
			plate:PivotTo(CFrame.new(0, 2.4 * (1 - f * f), 0) * rest)
			RunService.RenderStepped:Wait()
		end
		plate:PivotTo(rest)
		-- three hits: wind-up (0.14 s, 70 -> 95 deg), strike (0.07 s, ease-in to 0), recoil (to 40 deg)
		for hit = 1, 3 do
			if skipped or not alive() then break end
			local w0 = os.clock()
			while os.clock() - w0 < 0.14 and not skipped and alive() do
				hammerAt(math.rad(70 + 25 * ((os.clock() - w0) / 0.14)))
				RunService.RenderStepped:Wait()
			end
			local s0 = os.clock()
			while os.clock() - s0 < 0.07 and not skipped and alive() do
				local f = (os.clock() - s0) / 0.07
				hammerAt(math.rad(95 * (1 - f * f)))
				RunService.RenderStepped:Wait()
			end
			if skipped or not alive() then break end
			hammerAt(0)
			-- the impact frame
			sound(PF_SND.Clank[hit], if hit == 3 then 0.8 else 0.6, 0.95 + math.random() * 0.1)
			paint(0.75 + hit * 0.25)
			burst(impact, if hit == 3 then 14 else 8)
			flash.Position = screenOf(impact)
			flash.ImageColor3 = WHITE_HOT
			flash.Size = UDim2.fromOffset(if hit == 3 then 210 else 150, if hit == 3 then 210 else 150)
			flash.ImageTransparency = 0.05
			TweenService:Create(flash, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 1 }):Play()
			plate:PivotTo(rest * CFrame.new(-0.04, 0, 0))
			holder.Position = UDim2.new(0.5, math.random(-3, 3), 0.36, math.random(2, 4))
			task.delay(0.05, function()
				holder.Position = UDim2.fromScale(0.5, 0.36)
				if plate.Parent then plate:PivotTo(rest) end
			end)
			-- recoil
			local r0 = os.clock()
			while os.clock() - r0 < 0.08 and not skipped and alive() do
				hammerAt(math.rad(70 * ((os.clock() - r0) / 0.08)))
				RunService.RenderStepped:Wait()
			end
		end
		-- the quench: hammer away, hiss + steam, cool to its own colour
		if alive() and not skipped then
			sound(PF_SND.Hiss, 0.55)
			for i, s in ipairs(steam) do
				local p0 = screenOf(impact + Vector3.new((i - 2) * 0.5, 0, 0))
				s.Position = p0
				s.Size = UDim2.fromOffset(110, 110)
				s.ImageColor3 = Color3.fromRGB(235, 240, 245)
				task.spawn(function()
					local t1 = os.clock()
					while os.clock() - t1 < 0.6 and alive() do
						local f = (os.clock() - t1) / 0.6
						local frame = math.min(math.floor(f * 16), 15)
						s.ImageRectOffset = Vector2.new((frame % 4) * 256, (frame // 4) * 256)
						s.Position = p0 - UDim2.fromScale(0, f * 0.22)
						s.ImageTransparency = 0.25 + f * 0.75
						RunService.RenderStepped:Wait()
					end
					s.ImageTransparency = 1
				end)
				task.wait(0.04)
			end
			local c0 = os.clock()
			while os.clock() - c0 < 0.5 and not skipped and alive() do
				local f = (os.clock() - c0) / 0.5
				hammerAt(math.rad(70 * math.min(f * 3, 1)))
				paint(1.75 * (1 - f) ^ 1.6)
				RunService.RenderStepped:Wait()
			end
		end
	end
	if not alive() then return end
	paint(0)
	hammerAt(math.rad(70))
	plate:PivotTo(rest)
	-- the tier ring + the reveal card
	ringFlash.Position = screenOf(impact)
	ringFlash.ImageColor3 = tc
	ringFlash.Size = UDim2.fromOffset(120, 120)
	ringFlash.ImageTransparency = if reduced then 0.6 else 0.15
	TweenService:Create(ringFlash, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 1, Size = UDim2.fromOffset(300, 300) }):Play()
	stamp.Visible = true
	revealScale.Scale = if reduced then 1 else 0.6
	if not reduced then TweenService:Create(revealScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play() end
	skipHint.Visible = false
	Audio.PlayUI("TierUnlocked")
	skipped = false
	waitOr(if reduced then 0.8 else 0.7)
	-- (Studio only, for screenshots: Workspace attribute TestForgeHold holds the reveal for that many seconds)
	local hold = if RunService:IsStudio() then workspace:GetAttribute("TestForgeHold") else nil
	if type(hold) == "number" then waitOr(hold) end
	if not alive() then return end
	TweenService:Create(dim, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(holderScale, TweenInfo.new(0.2), { Scale = 0.9 }):Play()
	task.wait(0.2)
	if not alive() then return end
	plate:Destroy()
	glowBack.ImageTransparency = 1
	momentGui.Enabled = false
end

