--!strict
-- Reveal: the chest opens in the hall. It jolts once per step of rarity and its light climbs through the colours, then the lid flies open and your unit jumps out.
-- The server has already decided what is inside. Only on this player's screen. Tap = faster.
local LTD = script.Parent
local Cfg, Art, World, FX = require(LTD:WaitForChild("Config")) :: any, require(LTD:WaitForChild("Art")) :: any, require(LTD:WaitForChild("World")) :: any, require(LTD:WaitForChild("FX")) :: any
local me, UIS, Gui = game:GetService("Players").LocalPlayer, game:GetService("UserInputService"), game:GetService("GuiService")
local State = LTD:WaitForChild("State")
local V3, CF, rad, sin, exp = Vector3.new, CFrame.new, math.rad, math.sin, math.exp
local WHITE, FAR = Color3.new(1, 1, 1), CF(0, -200, 0)
local BIG, HINGE = 1.3, V3(0, 2.0, 1.36) * 1.3 -- how big the chest stands there, and where its lid turns
local FLY, LAND = 0.5, -4.1 -- the jump, and how far in front of the chest it ends
local Reveal = { On = false, box = nil :: any }
local root = Instance.new("Folder")
root.Name = "LTD_Reveal"
root.Parent = workspace
local fill = Instance.new("Part") -- the light inside the chest
fill.Name, fill.Anchored, fill.CanCollide, fill.CanQuery, fill.CanTouch, fill.CastShadow = "Fill", true, false, false, false, false
fill.Material, fill.Size, fill.CFrame, fill.Parent = Enum.Material.Neon, V3(3.3, 0.06, 2.2) * BIG, FAR, root
local low, high, shaft = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
low.Parent, high.Parent = workspace.Terrain, workspace.Terrain
shaft.Attachment0, shaft.Attachment1, shaft.FaceCamera, shaft.LightEmission, shaft.LightInfluence, shaft.TextureSpeed = low, high, true, 1, 0, 0
shaft.Texture, shaft.TextureMode, shaft.TextureLength, shaft.Width0, shaft.Width1 = "rbxassetid://95919702944316", Enum.TextureMode.Stretch, 1, 0.02, 0.02 -- always there, hair thin: a beam shows white squares the first time it is drawn
shaft.Brightness, shaft.Enabled, shaft.Parent = 5, false, root
local Content = game:GetService("ContentProvider")
task.spawn(function()
	Content:PreloadAsync({ shaft })
end)
local dim = Instance.new("ColorCorrectionEffect") -- the hall steps back while the chest opens
dim.Name, dim.Enabled, dim.Parent = "LTD_ChestDim", false, game:GetService("Lighting")
local face = Instance.new("Attachment") -- a soft light on his front, the hall lights him from behind
local lamp = Instance.new("PointLight")
lamp.Range, lamp.Color, lamp.Shadows, lamp.Enabled, lamp.Parent, face.Parent = 13, Color3.fromRGB(255, 240, 214), false, false, face, workspace.Terrain
local halo = Instance.new("BillboardGui") -- a soft light in his colour behind him
halo.Size, halo.LightInfluence, halo.Brightness, halo.Enabled = UDim2.fromScale(17, 17), 0, 1.4, false
local disc = Instance.new("ImageLabel")
disc.Size, disc.BackgroundTransparency, disc.Image, disc.ImageTransparency, disc.Parent = UDim2.fromScale(1, 1), 1, FX.Pic.glow, 1, halo
local behind = Instance.new("Attachment")
behind.Parent = workspace.Terrain
halo.Adornee, halo.Parent = behind, root
local s = nil :: any -- the scene that is running

local function ease(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
local function hidden(on: boolean) -- nobody stands in the picture
	for _, p in game:GetService("Players"):GetPlayers() do
		local c = p.Character
		if c and (p == me or not on or (c:GetPivot().Position - Cfg.Lobby.Chest.Position).Magnitude < 16) then
			for _, d in c:GetDescendants() do
				if d:IsA("BasePart") then
					d.LocalTransparencyModifier = if on then 1 else 0
				end
			end
		end
	end
end
local function dropUnit()
	if s and s.unit then
		for _, q in s.unit.parts do
			q.p:Destroy()
		end
		s.unit = nil
	end
end
local function mid(): Vector3
	local c = me.Character
	return if c then c:GetPivot().Position else Cfg.Spawn
end
function Reveal.stop()
	if not s then
		return
	end
	dropUnit()
	fill.CFrame, shaft.Width0, shaft.Width1, lamp.Enabled, halo.Enabled = FAR, 0.02, 0.02, false, false
	hidden(false)
	dim.Enabled = false
	s.over = 0
	if State:GetAttribute("Phase") ~= "Ready" or Gui.ReducedMotionEnabled then -- you are already somewhere else: no way back to show
		s, Reveal.On = nil, false
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end
end
-- done() is called when the unit has landed: time for its name
function Reveal.play(e: any, done: () -> ())
	local cam, was = workspace.CurrentCamera, s
	if was then
		dropUnit()
	end
	local steps = Cfg.jolts(e.kind)
	s = { t = 0, rate = 1, steps = steps, n = 0, color = steps[#steps], done = done, from = cam.CFrame, back = if was then was.back else cam.CFrame - mid(), glide = if was then 0.2 else 0.45, view = 0 }
	s.open = s.glide + #steps * Cfg.Jolt + 0.12
	local def = Art.Units[e.kind]
	s.unit = World.body(e.kind, def, math.min(def.Size * 1.6, 7.4 / def.High))
	s.great = #steps
	World.pose(s.unit, FAR, {})
	Reveal.On, cam.CameraType = true, Enum.CameraType.Scriptable
end
UIS.InputBegan:Connect(function(i: InputObject)
	if s and not s.over and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
		s.rate = 4
	end
end)
local function burst(at: CFrame)
	local top, c, n = at * V3(0, 3, 0), s.color, s.great
	shaft.Enabled = Content:GetAssetFetchStatus(shaft.Texture) == Enum.AssetFetchStatus.Success -- without its picture it would be a plain box
	Art.sound("prize", 0.55)
	Art.sound("poof", 0.6, 0.8)
	if n >= 4 then
		Art.sound("win", 0.5)
	end
	FX.emit("star", top, c, 1, 1.6 + n * 0.35)
	FX.emit("spark", top, c, 8 + n * 5, 1.3)
	FX.emit("rise", top, c, 5 + n * 4, 1.5)
	for i, q in { c, c:Lerp(WHITE, 0.55), Color3.fromRGB(255, 214, 90) } do -- paper in his colour, white and gold
		FX.emit("paper", top + V3(0, 0.4 * i, 0), q, 3 + 2 * n, 1)
	end
	FX.emit("smoke", at * V3(0, 1, -2), c:Lerp(WHITE, 0.6), 6, 1.5)
	FX.light(top + V3(0, 1, 0), c, 18, 2.2, 0.7)
	for i = 1, math.max(1, n - 2) do
		FX.after(0.09 * (i - 1), function()
			World.ring(at.Position + V3(0, 0.15, 0), 2, 8 + i * 2.5, 0.55, c, 0)
		end)
	end
end
function Reveal.step(dt: number)
	if not s then
		return
	end
	local cam, still = workspace.CurrentCamera, Gui.ReducedMotionEnabled
	local at = Cfg.Lobby.Chest
	if s.over then -- back to where you stood
		s.over += dt / 0.35
		cam.CFrame = s.now:Lerp(s.back + mid(), ease(s.over))
		if s.over >= 1 then
			s, Reveal.On = nil, false
			cam.CameraType = Enum.CameraType.Custom
		end
		return
	end
	if not Reveal.box then
		return
	end
	hidden(true)
	s.dark = (s.dark or 0) + ((if s.t > s.open + FLY then 0.18 else 1) - (s.dark or 0)) * math.min(1, dt * 5)
	dim.Enabled, dim.TintColor = true, WHITE:Lerp(Color3.fromRGB(150, 138, 186), s.dark)
	local before = s.t
	local stop = workspace:GetAttribute("LTD_SceneAt") -- for pictures: hold the scene here
	s.t += if stop and s.t >= stop then 0 else math.min(dt, 0.05) * s.rate
	local t = s.t
	local after = t - s.open
	-- the camera: closer with every jolt, thrown back when it opens
	local near = 12.6 - 0.5 * math.min(s.n, 5)
	local eye = at * CFrame.lookAt(V3(2.6, 4.4, -near), V3(0, 1.5, 0))
	if after > 0 then
		local x = if still then 1 else 1 - exp(-after * 7)
		eye = eye:Lerp(at * CFrame.lookAt(V3(1.9, 4.1, -13.2), V3(0, -0.35, -1.6)), x)
		if not still then
			local k = 0.16 * s.great / 5 * exp(-after * 8)
			eye *= CF(sin(after * 61) * k, sin(after * 73) * k, 0)
		end
	end
	s.now = if still then eye else s.from:Lerp(eye, ease(t / s.glide))
	cam.CFrame, cam.Focus = s.now, at
	-- the jolts
	local u, color, crack, lift, roll, flat = 1, s.color, 0, 0, 0, 0
	if t > s.glide and after < 0 then
		local n = math.min(#s.steps, math.floor((t - s.glide) / Cfg.Jolt) + 1)
		u = (t - s.glide) / Cfg.Jolt - (n - 1)
		if n ~= s.n then
			s.n = n
			Art.sound("creak", 0.4 + 0.08 * n, 0.85 + 0.14 * n)
			Art.sound("pop", 0.35, 0.8 + 0.16 * n)
			local seam = at * V3(0, 2.7, -1.9)
			FX.emit("spark", seam, s.steps[n], 2 + 2 * n)
			FX.emit("rise", seam, s.steps[n], 1 + n)
			FX.light(at * V3(0, 3, -3), s.steps[n], 9 + n, 0.8 + 0.2 * n, Cfg.Jolt)
		end
		color = s.steps[n]
		local pop = if u < 0.45 then sin(u / 0.45 * math.pi) else 0
		crack = (5 + 3 * n) * math.max(pop, 0.35)
		if not still then
			lift, roll = 0.09 * n * pop, (1.2 + n) * sin(u * 26) * (1 - u) ^ 2
			flat = if u >= 0.45 and u < 0.7 then (1 - (u - 0.45) / 0.25) * 0.5 else 0
		end
	end
	if after > 0 then
		if before <= s.open then
			burst(at)
		end
		crack = 108 * (1 - exp(-8 * after) * math.cos(13 * after))
		flat = if after < 0.2 then 1 - after / 0.2 else 0
	end
	local body = at * CF(0, lift, 0) * CFrame.Angles(0, 0, rad(roll))
	World.pose(Reveal.box, body, { Lid = CF(HINGE) * CFrame.Angles(rad(crack), 0, 0) * CF(-HINGE) }, flat)
	fill.CFrame, fill.Color = body * CF(0, 2.06 * BIG * (1 - 0.26 * flat), 0), color:Lerp(WHITE, 0.25)
	-- light out of the open chest
	low.WorldPosition, high.WorldPosition = at * V3(0, 1.6, 0), at * V3(0, 13, 1)
	local strong = if after > 0 then math.min(1, after / 0.08) * (0.72 + 0.28 * exp(-after * 2.2)) else 0
	shaft.Width0, shaft.Width1 = 0.02 + 11 * strong, 0.02 + 13 * strong
	shaft.Color, shaft.Transparency = ColorSequence.new(color:Lerp(WHITE, 0.35), color), NumberSequence.new({ NumberSequenceKeypoint.new(0, 1 - 0.98 * strong), NumberSequenceKeypoint.new(0.55, 1 - 0.75 * strong), NumberSequenceKeypoint.new(0.92, 1), NumberSequenceKeypoint.new(1, 1) })
	if after > 0.3 and s.great >= 3 then
		s.view += dt
		if s.view > 0.3 / (s.great - 2) then
			s.view = 0
			FX.emit("rise", at * V3((math.random() - 0.5) * 3.4, 2.8, 0), color, 1, 1.2)
		end
	end
	halo.Enabled = after > 0
	if after > 0 then
		local x = math.min(1, after / 0.35)
		behind.WorldPosition = at * V3(-0.3, 2.6, LAND * x + 1.6)
		disc.ImageColor3, disc.ImageTransparency = color:Lerp(WHITE, 0.12), 1 - x * (0.5 + 0.1 * s.great) * (0.9 + 0.1 * sin(after * 2.2))
	end
	-- your unit
	if after > 0 and s.unit then
		local x = math.min(1, after / FLY)
		local spot = at * CF(0, (if x < 1 then -1.5 * (1 - x) + 17 * x * (1 - x) else 0), LAND * x)
		if before - s.open < FLY and after >= FLY then
			FX.emit("smoke", spot.Position + V3(0, 0.3, 0), Color3.fromRGB(236, 220, 190), 6, 1.3)
			World.ring(spot.Position + V3(0, 0.15, 0), 1, 5, 0.4, color, 0.2)
			Art.sound("stomp", 0.4, 1.2)
			task.delay(0.12, s.done)
		end
		local on = after - FLY
		face.WorldPosition, lamp.Enabled, lamp.Brightness = at * V3(2.5, 5, -10), true, 2.2 * x
		local squash = if on > 0 and on < 0.24 then 1 - on / 0.24 else 0
		local cheer = if on > 0 then exp(-on * 1.1) else 1 -- arms up, then he just stands and breathes
		local b = if still then 0 else sin(after * 2.6)
		World.pose(s.unit, spot * CF(0, 0.05 + 0.05 * b, 0) * CFrame.Angles(0, if still then 0 else rad(360 * ease(x)), 0), { ArmL = CFrame.Angles(0, 0, rad(-110 * cheer - 3 - 3 * b)), ArmR = CFrame.Angles(0, 0, rad(110 * cheer + 3 + 3 * b)), Head = CFrame.Angles(rad(8 * cheer), 0, 0) }, squash)
	end
end
return Reveal
