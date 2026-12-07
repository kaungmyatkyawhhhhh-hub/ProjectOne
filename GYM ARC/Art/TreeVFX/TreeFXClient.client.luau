-- TreeFXClient (LocalScript, StarterPlayer.StarterPlayerScripts). (7 Dec 2026, worker lift-fx)
-- Owner, 7 Dec: "the tree should have 3d vfx and glow too". The Winter Yard tree (Workspace.Gym.StarterGym.Xmas.LandmarkTree)
-- gets Blender-mesh VFX (vault GYM ARC/Art/TreeVFX: sheet, build_tree_vfx.py -> ReplicatedStorage.GymAssets.TreeVFX, TX_*):
--   STAR     a gold halo (TX_Halo) and a ray burst (TX_Rays) behind the star, turning opposite ways and facing you, a soft
--            glow shell round the star, the star's light pulsing softly
--   LIGHTS   every bulb of the string (positions read from the Bulbs mesh: Shared.Config.TreePoints) glows (TX_Bulb) in a
--            chasing warm white / red / gold pattern; a few cool PointLights down the tree (not one per bulb)
--   BAUBLES  a sparkle (TX_Sparkle) pops on a random bauble now and then; the red baubles get a slight sheen
--   SPIRAL   sparkles and snowflakes (TX_Sparkle, TX_Flake) spiral up round the tree to the star
--   GROUND   a soft gold glow ring (TX_GlowRing) under the presents
-- After dark (Config.DayNight) everything is brighter. Reduced Motion: half speed, no chase (a slow breathe), no pops.
-- Phones / low graphics: fewer spiral pieces, 1 tree light. Nothing runs while the camera is further than FAR studs.
-- Every piece: anchored, non-colliding, client-only (parented under the camera), moved in ONE RenderStepped.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LowEnd = require(Shared:WaitForChild("LowEnd"))
local ClientData = require(Shared:WaitForChild("ClientData"))
local POINTS = require(Shared:WaitForChild("Config"):WaitForChild("TreePoints"))
local DayNight = nil
pcall(function() DayNight = require(Shared.Config.DayNight) end)

local C = Color3.fromHex
local GOLD, WARM, RED, SOFTGOLD = C("#FFC94D"), C("#FFF3D6"), C("#E8383D"), C("#FFD98A")
local CHASE = { WARM, RED, GOLD }
local NEON, SP = Enum.Material.Neon, Enum.Material.SmoothPlastic
local FAR, NEAR = 260, 150 -- studs: nothing past FAR; past NEAR the lights only (no spiral, no pops)

local THEME = nil
pcall(function() THEME = require(Shared:WaitForChild("UI"):WaitForChild("Theme")) end)
local function reducedMotion(): boolean -- the game's Reduce Motion (settings.reduceMotion or Roblox's own), via Theme
	if not THEME or not THEME.ReducedMotion then return false end
	local ok, v = pcall(THEME.ReducedMotion)
	return ok and v == true
end

local function lowGraphics(): boolean
	if LowEnd.IsLowEnd() then return true end
	local ok, v = pcall(function()
		local data = ClientData.IsLoaded() and ClientData.Get()
		return data and data.settings and data.settings.lowGraphics == "On"
	end)
	return ok and v == true
end

local function night(): number
	if DayNight and DayNight.NightAmount then
		local ok, n = pcall(DayNight.NightAmount, Lighting.ClockTime)
		if ok and type(n) == "number" then return math.clamp(n, 0, 1) end
	end
	local t = Lighting.ClockTime
	return (t < 6 or t > 18.5) and 1 or 0
end

local LIB
local function piece(name: string, longest: number, colour: Color3, material, transparency: number, parent)
	local t = LIB and LIB:FindFirstChild(name)
	local p
	if t then
		p = t:Clone()
		local m = math.max(t.Size.X, t.Size.Y, t.Size.Z)
		p.Size = t.Size / m * longest
	else
		p = Instance.new("Part")
		p.Shape = Enum.PartType.Ball
		p.Size = Vector3.one * longest
	end
	for _, c in p:GetChildren() do c:Destroy() end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Color, p.Material, p.Transparency = colour, material, transparency
	p.Name = name
	p.Parent = parent
	return p
end

local fx = nil -- the running build

local function build(tree: Model)
	LIB = ReplicatedStorage:WaitForChild("GymAssets"):WaitForChild("TreeVFX", 30)
	local star = tree:WaitForChild("Star", 30)
	local base = tree:GetPivot()
	local folder = Instance.new("Folder")
	folder.Name = "TreeFX"
	folder.Parent = Workspace.CurrentCamera
	local low = lowGraphics()
	local self = { tree = tree, folder = folder, base = base, low = low, t0 = os.clock() }
	local ground = base * CFrame.new(POINTS.ground)
	self.ground = ground

	-- star: halo + rays behind it (they face the camera), a glow shell, the light
	local starCF = star.CFrame
	self.starPos = starCF.Position
	self.halo = piece("TX_Halo", 9, GOLD, NEON, 0.35, folder)
	self.rays = piece("TX_Rays", 10, WARM, NEON, 0.55, folder) -- (founder 7 Dec: 30% shorter/thinner, the gold star stays the focus)
	self.haloSize, self.raysSize = self.halo.Size, self.rays.Size
	self.shells = {}
	for _, name in { "Star", "Star90" } do
		local s = tree:FindFirstChild(name)
		if s then
			local g = s:Clone()
			for _, c in g:GetChildren() do c:Destroy() end
			g.Name = name .. "Glow"
			g.Anchored, g.CanCollide, g.CanQuery, g.CanTouch, g.CastShadow = true, false, false, false, false
			g.Material, g.Color, g.Transparency = NEON, SOFTGOLD, 0.6
			g.Size = s.Size * 1.12
			g.CFrame = s.CFrame
			g.Parent = folder
			table.insert(self.shells, { part = g, size = g.Size, src = s })
		end
	end
	self.starLight = star:FindFirstChildWhichIsA("PointLight")
	if not self.starLight then
		self.starLight = Instance.new("PointLight")
		self.starLight.Parent = star
	end
	self.starLight.Color, self.starLight.Shadows = SOFTGOLD, false

	-- string lights: a glow shell on every bulb
	self.bulbs = {}
	for i, p in POINTS.bulbs do
		local b = piece("TX_Bulb", 0.62, CHASE[(i - 1) % 3 + 1], NEON, 0.3, folder)
		b.CFrame = base * CFrame.new(p)
		table.insert(self.bulbs, b)
	end
	-- a few tree lights (not one per bulb): 3 up the trunk, 1 on phones
	self.lights = {}
	for i, f in (low and { 0.45 } or { 0.25, 0.5, 0.72 }) do
		local a = Instance.new("Attachment")
		a.WorldPosition = (ground * CFrame.new(0, POINTS.height * f, 0)).Position
		a.Parent = Workspace.Terrain
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows = CHASE[i % 3 + 1], 16, 0.6, false
		l.Parent = a
		table.insert(self.lights, { att = a, light = l, i = i })
	end

	-- baubles: the red ones get a slight sheen; sparkle pops on random baubles
	local red = tree:FindFirstChild("BaubleRed")
	if red then red.Reflectance = 0.12 end
	self.pops = {}
	for i = 1, (low and 2 or 4) do
		table.insert(self.pops, { part = piece("TX_Sparkle", 1, WARM, NEON, 1, folder), t = 1e9 })
	end
	self.nextPop = os.clock() + 0.5

	-- the spiral: sparkles + snowflakes climbing round the tree to the star
	self.spiral = {}
	local n = low and 5 or 10
	for i = 1, n do
		local flake = i % 3 == 0
		local p = piece(flake and "TX_Flake" or "TX_Sparkle", flake and 1.1 or 0.9, flake and WARM or (i % 2 == 0 and GOLD or WARM), NEON, 1, folder)
		table.insert(self.spiral, { part = p, phase = (i - 1) / n, spin = 1 + (i % 4) * 0.35 })
	end

	-- ground glow ring under the presents
	self.ring = piece("TX_GlowRing", POINTS.ringD, GOLD, NEON, 0.75, folder)
	self.ring.CFrame = ground * CFrame.new(0, 0.07, 0)
	self.ringSize = self.ring.Size

	self.active = true
	return self
end

local function profileR(y: number): number -- the tree's radius at height y over the ground (from TreePoints)
	local prof = POINTS.profile
	for i = 2, #prof do
		local a, b = prof[i - 1], prof[i]
		if y <= b[1] then
			local f = (y - a[1]) / math.max(b[1] - a[1], 0.01)
			return a[2] + (b[2] - a[2]) * math.clamp(f, 0, 1)
		end
	end
	return prof[#prof][2]
end

local function setVisible(self, on: boolean)
	if self.active == on then return end
	self.active = on
	if not on then
		for _, b in self.bulbs do b.Transparency = 1 end
		for _, s in self.spiral do s.part.Transparency = 1 end
		for _, p in self.pops do p.part.Transparency = 1 end
		for _, s in self.shells do s.part.Transparency = 1 end
		self.halo.Transparency, self.rays.Transparency, self.ring.Transparency = 1, 1, 1
		for _, l in self.lights do l.light.Enabled = false end
	else
		for _, l in self.lights do l.light.Enabled = true end
	end
end

local lastChase = 0
local function step(self, dt)
	local camera = Workspace.CurrentCamera
	if not camera then return end
	local eye = camera.CFrame.Position
	local d = (eye - self.starPos).Magnitude
	if d > FAR or eye.Y < -6 then setVisible(self, false) return end
	setVisible(self, true)
	local calm = reducedMotion()
	local k = calm and 0.5 or 1
	local nt = night()
	local now = os.clock() - self.t0
	local glow = 1 + 0.6 * nt -- brighter after dark

	-- star
	local pulse = 0.5 + 0.5 * math.sin(now * k * 2.2)
	local face = CFrame.lookAt(self.starPos, Vector3.new(eye.X, self.starPos.Y, eye.Z))
	local back = face * CFrame.new(0, 0, 3.4) -- behind the star (away from you), past the crossed Star90 arms (half-width 3.1)
	local s = 1 + (calm and 0.03 or 0.06) * pulse
	self.halo.Size = self.haloSize * Vector3.new(s, s, 1)
	self.halo.CFrame = back * CFrame.Angles(0, 0, now * k * 0.35) -- (upright pieces: face = X/Y, so a lookAt faces you)
	self.halo.Transparency = math.clamp(0.6 - 0.3 * nt - 0.08 * pulse, 0.15, 0.9) -- (by day softer: it washed the star out)
	self.rays.Size = self.raysSize * Vector3.new(s, s, 1)
	self.rays.CFrame = back * CFrame.new(0, 0, 0.1) * CFrame.Angles(0, 0, -now * k * 0.22)
	self.rays.Transparency = math.clamp(0.84 - 0.3 * nt - 0.06 * pulse, 0.35, 0.95)
	for _, sh in self.shells do
		sh.part.CFrame = sh.src.CFrame -- the star may turn (cutscenes): follow it
		sh.part.Transparency = math.clamp(0.66 - 0.18 * nt - 0.1 * pulse, 0.3, 0.95)
	end
	self.starLight.Brightness = (2.2 + 0.8 * pulse) * glow
	self.starLight.Range = 20 + 8 * nt

	-- string lights: chasing three colours (calm: all breathe together, no hard steps)
	local chaseStep = math.floor(now * (calm and 0 or 3))
	if chaseStep ~= lastChase or calm then
		lastChase = chaseStep
		for i, b in self.bulbs do
			if calm then
				b.Color = CHASE[(i - 1) % 3 + 1]
				b.Transparency = math.clamp(0.35 - 0.15 * nt - 0.1 * math.sin(now * 0.8 + i * 0.3), 0.08, 0.9)
			else
				local c = (i + chaseStep) % 3
				b.Color = CHASE[c + 1]
				b.Transparency = (c == 0) and math.max(0.05, 0.12 - 0.07 * nt) or math.max(0.15, 0.38 - 0.18 * nt)
			end
		end
	end
	for _, l in self.lights do
		l.light.Brightness = (0.55 + 0.25 * math.sin(now * k * 1.3 + l.i * 2)) * glow
		l.light.Range = 14 + 6 * nt
	end

	-- the near-only extras
	local near = d < NEAR
	-- bauble pops
	if near and not calm and os.clock() > self.nextPop and #POINTS.baubles > 0 then
		self.nextPop = os.clock() + 0.35 + math.random() * 0.5
		for _, p in self.pops do
			if p.t > 0.7 then
				local bb = POINTS.baubles[math.random(1, #POINTS.baubles)]
				local wp = (self.base * CFrame.new(bb.p)).Position
				local out = (wp - (self.ground.Position + Vector3.new(0, wp.Y - self.ground.Position.Y, 0)))
				p.t, p.at = 0, wp + (out.Magnitude > 0 and out.Unit * 0.75 or Vector3.zero) + Vector3.new(0, 0.3, 0)
				break
			end
		end
	end
	for _, p in self.pops do
		p.t += dt
		local u = p.t / 0.7
		if u >= 1 or not near then
			p.part.Transparency = 1
		else
			local sz = math.sin(u * math.pi)
			p.part.Size = Vector3.new(1, 1, 0.3) * (0.3 + 0.9 * sz)
			p.part.CFrame = CFrame.lookAt(p.at, eye) * CFrame.Angles(0, 0, u * 2)
			p.part.Transparency = 0.1 + 0.6 * (1 - sz)
		end
	end
	-- spiral
	local H = POINTS.height
	for i, sp in self.spiral do
		if not near then
			sp.part.Transparency = 1
		else
			local u = (sp.phase + now * k / 9) % 1
			local y = H * (0.04 + 0.9 * u)
			local r = profileR(y) + 1.6
			local a = u * math.pi * 2 * 3 + sp.phase * 6.28
			local pos = (self.ground * CFrame.new(math.cos(a) * r, y, math.sin(a) * r)).Position
			sp.part.CFrame = CFrame.lookAt(pos, eye) * CFrame.Angles(0, 0, now * k * sp.spin)
			local fade = math.min(1, u / 0.12, (1 - u) / 0.15)
			sp.part.Transparency = 1 - math.clamp(fade, 0, 1) * (0.85 + 0.1 * nt)
		end
	end
	-- ground ring
	self.ring.Transparency = math.clamp(0.78 - 0.18 * nt - 0.05 * pulse, 0.45, 0.95)
end

-- the tree streams in: wait for it, rebuild if it is replaced
task.spawn(function()
	while true do
		local gym = Workspace:FindFirstChild("Gym")
		local tree = gym and gym:FindFirstChild("StarterGym") and gym.StarterGym:FindFirstChild("Xmas") and gym.StarterGym.Xmas:FindFirstChild("LandmarkTree")
		if tree and tree:FindFirstChild("Star") and (not fx or fx.tree ~= tree) then
			if fx then fx.folder:Destroy() for _, l in fx.lights do l.att:Destroy() end end
			local ok, r = pcall(build, tree)
			if ok then fx = r else warn("[TreeFXClient] " .. tostring(r)) end
		elseif fx and not fx.tree.Parent then
			fx.folder:Destroy()
			for _, l in fx.lights do l.att:Destroy() end
			fx = nil
		end
		task.wait(2)
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if fx and fx.tree.Parent then step(fx, dt) end
end)
