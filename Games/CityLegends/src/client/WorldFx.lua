--[[
	WorldFx (client)
	Everything that makes the city feel alive, run locally for smoothness:
	  * traffic-light lamps (synced to server time) + blinking aviation beacons
	  * sweeping searchlight beams over the landmarks
	  * animated billboard gradients and flickering neon signs
	  * the monorail train gliding around the skyline loop
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CityLayout = require(Shared:WaitForChild("CityLayout"))
local LookFx = require(script.Parent:WaitForChild("LookFx"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))

local WorldFx = {}

-- 0 at night .. 1 in full day (DayCycle): street lamps (tag "DayOff") switch off by day and their
-- lamp heads (tag "LampGlow") stop glowing
WorldFx.daylight = 0
local lampsLit = true
-- (27 Dec) glass seen from inside (attribute NightColor: the prison's skylight) must not glow like noon at night
local function setLamp(p: BasePart)
	p.Material = if lampsLit then Enum.Material.Neon else Enum.Material.SmoothPlastic
	local night = p:GetAttribute("NightColor")
	if night then
		local day = p:GetAttribute("DayColor") or p.Color
		p:SetAttribute("DayColor", day)
		p.Color = if lampsLit then night else day
	end
end
function WorldFx.setDaylight(d: number)
	WorldFx.daylight = d
	local lit = d < 0.55
	LowEnd.wearAtNight(lit) -- (before the line below: who joins at night finds lampsLit already true)
	if lit == lampsLit then
		return
	end
	lampsLit = lit
	task.spawn(function()
		for i, p in CollectionService:GetTagged("LampGlow") do
			if p:IsA("BasePart") then
				setLamp(p)
			end
			if i % 400 == 0 then
				task.wait()
			end
		end
		for _, g in CollectionService:GetTagged("LampHalo") do
			if g:IsA("LayerCollector") then -- (27 Nov) also the Dala Bridge pylons' night faces (SurfaceGui)
				g.Enabled = lit
			end
		end
		for i, p in CollectionService:GetTagged("Window") do
			WorldFx.setWindow(p)
			if i % 600 == 0 then
				task.wait()
			end
		end
		for i, p in CollectionService:GetTagged("FacadeNight") do
			WorldFx.setFacadeNight(p)
			if i % 200 == 0 then
				task.wait()
			end
		end
		for _, t in CollectionService:GetTagged("NightTexture") do
			WorldFx.setNightTexture(t)
		end
		for _, p in CollectionService:GetTagged("LandmarkGlow") do
			WorldFx.setLandmarkGlow(p)
		end
		for _, p in CollectionService:GetTagged("NightGold") do
			WorldFx.setNightGold(p)
		end
		WorldFx.stupaGlow()
	end)
end

-- (27 Nov, owner: "at night ... shwedagon pagoda reflects golden light ... shiny & glossy & bright") Shwedagon's gold
-- (tag "NightGold", tools/yangon/ShwedagonNight.luau): at night a part wears a copy of the glossy emissive gold
-- SurfaceAppearance ReplicatedStorage.NightGold[<attribute NightSA>] (glows from across the city with no real light),
-- by day it is taken off (the part's own gold variant shows); tagged ParticleEmitters (the hti sparkle) run at night only
local nightGold: { [SurfaceAppearance]: { part: BasePart, glow: number, far: number, tint: Color3 } } = {}
local DEEP_GOLD = Color3.fromRGB(255, 176, 74) -- (27 Dec: the photos' gold; the pale far tint made a flat lemon cone of the pagoda from People's Park)
local nightHalo: { [BillboardGui]: true } = {}
function WorldFx.setNightGold(p: Instance)
	if p:IsA("ParticleEmitter") then
		p.Enabled = lampsLit
		return
	end
	if p:IsA("BillboardGui") then -- the far halo: shown at night, faded in with distance by the loop below
		p.Enabled = lampsLit
		nightHalo[p] = if lampsLit then true else nil
		return
	end
	if not p:IsA("BasePart") then
		return
	end
	local cur = p:FindFirstChild("NightGoldSA")
	if lampsLit and not cur then
		local lib = ReplicatedStorage:FindFirstChild("NightGold")
		local sa = lib and lib:FindFirstChild(p:GetAttribute("NightSA") or "")
		if sa then
			local c = sa:Clone()
			c.Name = "NightGoldSA"
			c.Parent = p
			nightGold[c] = { part = p, glow = c.EmissiveStrength, far = sa:GetAttribute("FarGlow") or c.EmissiveStrength, tint = c.EmissiveTint }
		end
	elseif not lampsLit and cur then
		nightGold[cur] = nil
		cur:Destroy()
	end
end
CollectionService:GetInstanceAddedSignal("NightGold"):Connect(function(p)
	WorldFx.setNightGold(p)
end)
-- far away the haze swallows the glow: the emissive grows from its near value (within NEAR) to the template's FarGlow
-- (at FAR), checked twice a second (a few hundred SurfaceAppearances at most)
-- (28 Nov, coordinator: "the brightest thing in the view with a halo", "the golden reflection on Kandawgyi lake")
-- a halo BillboardGui (tag NightGold, attributes HaloAlpha / FarScale; its ImageLabel "Glow") fades in from NEAR to FAR and
-- grows FarScale x; when its anchor part has attribute Reflect, a local gold streak lies on the water between the camera
-- and the anchor while the camera is at a shore (a run of terrain Water starting within 220 studs along the line of sight)
-- the streak: 6 flat pieces from the shore under the camera out over the lake, each wider than the last (the mirror image
-- of the stupa keeps about the same width on screen, so it narrows toward the viewer); each wears the soft round lamp-glow
-- sprite (soft sides and ends) and overlaps its neighbours by a quarter so they blend into one tapering streak; each piece
-- sits 0.1 higher than the one before (overlapping coplanar pictures would flicker). Tested 28 Nov: one 1,200-stud piece
-- read as a round blob at the far shore, 3 hard-edged bands read as a road arrow.
local streak: Folder? = nil
local STREAK_SPLIT = { 0, 0.06, 0.14, 0.26, 0.42, 0.65, 1 }
local STREAK_W = 260 -- the reflection's width = this x (distance along the streak / distance to the stupa)
local STREAK_IMAGE = "rbxassetid://83825952241880" -- the street lamps' soft glow sprite (tools/yangon/city/lamp_glow.py)
local function hideStreak()
	if streak then
		streak.Parent = nil
	end
end
local waterRay = RaycastParams.new()
waterRay.FilterType = Enum.RaycastFilterType.Include
waterRay.IgnoreWater = false
local function placeStreak(src: Vector3, cam: Vector3, color: Color3)
	local flat = Vector3.new(src.X - cam.X, 0, src.Z - cam.Z)
	local dist = flat.Magnitude
	if dist < 400 or dist > 7000 then
		return hideStreak()
	end
	local d = flat.Unit
	waterRay.FilterDescendantsInstances = { workspace.Terrain }
	local s0, s1, wy = nil, nil, 0
	for s = 8, math.min(dist - 300, 1600), 24 do
		local p = cam + d * s
		local hit = workspace:Raycast(Vector3.new(p.X, cam.Y + 300, p.Z), Vector3.new(0, -900, 0), waterRay)
		local wet = hit ~= nil and hit.Material == Enum.Material.Water
		if wet and not s0 then
			if s > 220 then
				break
			end
			s0, wy = s, hit.Position.Y
		elseif wet then
			s1 = s
		elseif s0 then
			break
		end
	end
	if not (s0 and s1 and s1 - s0 > 40 and cam.Y - wy < 160) then
		return hideStreak()
	end
	if not streak then
		local f = Instance.new("Folder")
		f.Name = "NightReflection"
		for k = 1, #STREAK_SPLIT - 1 do
			local p = Instance.new("Part")
			p.Name = "Piece" .. k
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Transparency = 1
			local gui = Instance.new("SurfaceGui")
			gui.Face = Enum.NormalId.Top
			gui.LightInfluence = 0
			gui.Brightness = 1.6
			gui.CanvasSize = Vector2.new(256, 64)
			gui.Parent = p
			local img = Instance.new("ImageLabel")
			img.Name = "Glow"
			img.BackgroundTransparency = 1
			img.Size = UDim2.fromScale(1, 1)
			img.Image = STREAK_IMAGE
			img.ImageTransparency = 0.2
			img.Parent = gui
			p.Parent = f
		end
		streak = f
	end
	local f = streak :: Folder
	local len = s1 - s0 + 24
	for k = 1, #STREAK_SPLIT - 1 do
		local p = f:FindFirstChild("Piece" .. k) :: Part
		local a, b = s0 + len * STREAK_SPLIT[k], s0 + len * STREAK_SPLIT[k + 1]
		local grow = (b - a) * 0.25
		a, b = a - grow, b + grow
		local mid = (a + b) / 2
		local c = cam + d * mid
		local y = wy + 0.6 + 0.1 * k
		p.Size = Vector3.new(math.max(2, STREAK_W * mid / dist), 0.2, b - a)
		p.CFrame = CFrame.lookAt(Vector3.new(c.X, y, c.Z), Vector3.new(c.X + d.X, y, c.Z + d.Z))
		local glow = (p:FindFirstChildOfClass("SurfaceGui") :: SurfaceGui):FindFirstChild("Glow") :: ImageLabel
		glow.ImageColor3 = color
	end
	f.Parent = workspace.CurrentCamera
end
-- (26 Dec, vault "Colour that guides the eye", change 7) a soft gold light in the sky behind Kaba Aye and Sule, with the street
-- lamps: a far landmark to drive towards. Shwedagon has its own (NightHalo, above). Nothing touches the pagoda: the picture
-- stands `back` studs behind it, seen from you, so the stupa is always in front; close by it is gone.
-- OFF until both stupas stay in view from afar: the map loads to about 640 studs, so the light would stand over an empty sky
local STUPA_GLOW = false
local STUPA_CLEAR = 0.72 -- how see-through
local STUPA_NEAR, STUPA_FULL = 300, 700 -- studs: nothing up to the first, all of it from the second on
local stupas: { any } = {
	-- the stupa's foot (the notes "Kaba Aye 3D model" and "Sule and Botataung 1 to 1"), its height, and past its outer ring
	{ foot = Vector3.new(34625.7, 77.3, 17793.1), tall = 102, back = 80 },
	{ foot = Vector3.new(35993.2, 18.5, 45130.8), tall = 132, back = 160 },
}
function WorldFx.stupaGlow()
	local cam = workspace.CurrentCamera
	if not STUPA_GLOW or not cam then
		return
	end
	for _, s in stupas do
		local v = Vector3.new(s.foot.X - cam.CFrame.Position.X, 0, s.foot.Z - cam.CFrame.Position.Z)
		local far = v.Magnitude
		local on = lampsLit and far > STUPA_NEAR
		if on and not s.gui then
			local at = Instance.new("Attachment")
			at.Name = "StupaGlow"
			at.Parent = workspace.Terrain
			local g = Instance.new("BillboardGui")
			g.Name = "StupaGlow"
			g.Size = UDim2.fromScale(s.tall * 2, s.tall * 2)
			g.LightInfluence = 0
			g.Brightness = 1
			g.MaxDistance = 12000
			g.AlwaysOnTop = false
			g.Adornee = at
			local img = Instance.new("ImageLabel")
			img.BackgroundTransparency = 1
			img.Size = UDim2.fromScale(1, 1)
			img.Image = STREAK_IMAGE
			img.ImageColor3 = Color3.fromRGB(255, 196, 110)
			img.Parent = g
			g.Parent = at
			s.at, s.gui, s.img = at, g, img
		end
		if s.gui then
			s.gui.Enabled = on
			if on then
				s.at.Position = s.foot + Vector3.new(0, s.tall / 2, 0) + v.Unit * s.back
				s.img.ImageTransparency = 1 - (1 - STUPA_CLEAR) * math.clamp((far - STUPA_NEAR) / (STUPA_FULL - STUPA_NEAR), 0, 1)
			end
		end
	end
end
do
	local NEAR, FAR = 900, 3500 -- (28 Nov: 500 let the glow wash out the tiers from the platform edge)
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.5 then
			return
		end
		acc = 0
		WorldFx.stupaGlow()
		if next(nightHalo) == nil then
			hideStreak()
			if next(nightGold) == nil then
				return
			end
		end
		local cam = workspace.CurrentCamera.CFrame.Position
		for sa, g in nightGold do
			if sa.Parent ~= g.part or not g.part:IsDescendantOf(workspace) then -- (taken off, or streamed out)
				nightGold[sa] = nil
				continue
			end
			local k = math.clamp(((g.part.Position - cam).Magnitude - NEAR) / (FAR - NEAR), 0, 1) ^ 1.6 -- (a straight line gave 2 at 1,300 studs: no tiers left)
			sa.EmissiveStrength = g.glow + (g.far - g.glow) * k
			sa.EmissiveTint = DEEP_GOLD:Lerp(g.tint, k)
		end
		local reflected = false
		for gui in nightHalo do
			local at = gui.Parent
			if not (at and at:IsA("BasePart") and at:IsDescendantOf(workspace)) then
				nightHalo[gui] = nil
				continue
			end
			local k = math.clamp(((at.Position - cam).Magnitude - NEAR) / (FAR - NEAR), 0, 1)
			local base = gui:GetAttribute("BaseSize") or Vector2.new(400, 600)
			local s = 1 + ((gui:GetAttribute("FarScale") or 1) - 1) * k
			gui.Size = UDim2.fromScale(base.X * s, base.Y * s)
			local glow = gui:FindFirstChild("Glow")
			if glow and glow:IsA("ImageLabel") then
				glow.ImageTransparency = 1 - (gui:GetAttribute("HaloAlpha") or 0.6) * k
			end
			if at:GetAttribute("Reflect") and not reflected then
				reflected = true
				placeStreak(at.Position, cam, (glow and glow:IsA("ImageLabel")) and glow.ImageColor3 or Color3.fromRGB(255, 200, 100))
			end
		end
		if not reflected then
			hideStreak()
		end
	end)
end
-- (the Persistent stupa is already there at start; a night start never calls setDaylight's switch)
for _, p in CollectionService:GetTagged("NightGold") do
	WorldFx.setNightGold(p)
end

-- (whole-Yangon landmarks, 14 Nov 2026) the gold of Shwedagon, Sule and the other pagodas (tag "LandmarkGlow", set by
-- tools/yangon/YangonLandmarks.luau): Metal gold by day, a dark-gold Neon at night (a bright Neon blooms into a yellow blob)
function WorldFx.setLandmarkGlow(p: Instance)
	if not p:IsA("BasePart") then
		return
	end
	if lampsLit then
		p.Material = Enum.Material.Neon
		p.Color = p:GetAttribute("NightColor") or Color3.fromRGB(164, 102, 26)
	else
		local m = p:GetAttribute("DayMaterial")
		local ok, mat = pcall(function()
			return (Enum.Material :: any)[m]
		end)
		p.Material = if typeof(m) == "string" and ok and mat then mat else Enum.Material.Metal
		p.Color = p:GetAttribute("DayColor") or Color3.fromRGB(246, 176, 52)
	end
end
function WorldFx.lampsAreLit(): boolean
	return lampsLit
end
CollectionService:GetInstanceAddedSignal("LandmarkGlow"):Connect(function(p)
	WorldFx.setLandmarkGlow(p)
end)

-- (whole-Yangon mesh buildings, 14 Nov 2026) each 256-stud cell's night layer: a copy of its window walls just in front
-- (MeshPart tag "FacadeNight") with a SurfaceAppearance whose emissive mask lights some windows (tag "FacadeGlow").
-- Shown with the street lamps at night, hidden by day (tools/yangon/YangonBuildingMeshes.luau, glow(3) looked right).
local FACADE_GLOW = 1.5 -- (29 Dec: was 3, every window burnt out to orange)
local NIGHT_TINT = Color3.fromRGB(165, 188, 218) -- (the same for the painted night windows of the big buildings)
local ROOM_NEAR = Color3.fromRGB(82, 87, 97) -- (30 Dec) the flats' lit rooms (one glowing mesh a cell, its own warm and cold tints): 150, 168, 210 burnt every one to white
local WINDOW_AMBER, WINDOW_YELLOW = Color3.fromRGB(125, 150, 215), Color3.fromRGB(150, 168, 210)
local FACADE_TINT = Color3.fromRGB(190, 222, 255) -- (the pictures are all yellow; most real rooms at night are cold white)
function WorldFx.setFacadeNight(p: Instance)
	if not p:IsA("BasePart") then
		return
	end
	-- (26 Dec) the shop signs carry the tag too: seen all day (attribute Glow), the lit boxes shine at night
	local sign = p:GetAttribute("Glow")
	local shop = string.sub(p.Name, 1, 4) == "SHO_" -- (30 Dec) the inside of an open shop is the brightest thing in a night street
	if not sign then
		p.Transparency = if lampsLit then 0 else 1
		-- (29 Dec) the towers' amber and yellow window meshes: nearly white, like the rooms in the night photos
		if p.Name == "NWA" then
			p.Color = WINDOW_AMBER
		elseif p.Name == "NWH" then
			p.Color = ROOM_NEAR
		elseif p.Name == "NWY" then
			p.Color = WINDOW_YELLOW
		end
	end
	-- (2 Jan 2027) pale things under white lamps burn out at night: their own night colour (the Dala Bridge cables)
	local night, day = p:GetAttribute("NightColor"), p:GetAttribute("DayColor")
	for _, sa in p:GetChildren() do
		if sa:IsA("SurfaceAppearance") then
			if night and day then
				sa.Color = if lampsLit then night else day
			end
			pcall(function()
				(sa :: any).EmissiveStrength = if lampsLit then (if sign then sign * (if shop then 2.2 else 0.7) else FACADE_GLOW) else 0
				if not sign then
					(sa :: any).EmissiveTint = FACADE_TINT
				end
			end)
		end
	end
end
CollectionService:GetInstanceAddedSignal("FacadeNight"):Connect(function(p)
	WorldFx.setFacadeNight(p)
	-- (2 Jan 2027) a part that streams in can come a moment before its picture: every third sign and window stayed dark
	if not p:FindFirstChildOfClass("SurfaceAppearance") then
		p.ChildAdded:Once(function()
			WorldFx.setFacadeNight(p)
		end)
	end
end)

-- (26 Dec, night at the start) lit rooms and shops of the big buildings by the start: a Texture laid over the day picture
-- (tag NightTexture, tools/yangon/NightWindows.luau; its glow is set in the place, scripts may not write it), clear by day
function WorldFx.setNightTexture(t: Instance)
	if t:IsA("Texture") then
		t.Color3 = NIGHT_TINT
		t.Transparency = if lampsLit then 0 else 1
	end
end
CollectionService:GetInstanceAddedSignal("NightTexture"):Connect(WorldFx.setNightTexture)

-- (a lamp that streams in or is built by day must not glow: only a change of the light used to set it)
CollectionService:GetInstanceAddedSignal("LampGlow"):Connect(function(p)
	if p:IsA("BasePart") then
		setLamp(p)
	end
end)
-- (27 Nov) the lamp heads' glow sprites (tag LampHalo: YangonStreetKit / YangonRoadside lamps) show at night only
CollectionService:GetInstanceAddedSignal("LampHalo"):Connect(function(g)
	if g:IsA("LayerCollector") then
		g.Enabled = lampsLit
	end
end)

-- the Riviera's windows (tag "Window"): about 4 in 10 glow warm at night, picked by position so
-- every player sees the same ones; streamed-in windows are set as they arrive
-- (2026-11-02, realistic lighting: rooms lit from inside, not neon strips) soft warm interiors,
-- a few cool-white rooms and the odd blue TV glow; how many are lit follows the night (DayCycle
-- sets the share: most at dusk, fewer after midnight)
local WINDOW_DARK = Color3.fromRGB(46, 42, 38)
local SHOP_DAY = Color3.fromRGB(70, 64, 56) -- shop windows by day: a dim room behind the glass
-- (29 Dec, 26 night photos: six in ten lit rooms are cold white, few are yellow; ours were nearly all yellow)
local WINDOW_COLD_A, WINDOW_COLD_B = Color3.fromRGB(150, 165, 170), Color3.fromRGB(130, 140, 150)
local WINDOW_WARM_A = Color3.fromRGB(150, 110, 70)
local WINDOW_WARM_B = Color3.fromRGB(170, 132, 92)
local WINDOW_WHITE = Color3.fromRGB(150, 146, 134)
local WINDOW_TV = Color3.fromRGB(64, 84, 136)
local windowShare = 0.42
function WorldFx.setWindow(p: Instance)
	if not p:IsA("BasePart") then
		return
	end
	local pos = p.Position
	local h = math.abs(math.sin(pos.X * 12.9898 + pos.Y * 78.233 + pos.Z * 37.719) * 43758.5453) % 1
	local size = p.Size
	local shop = size.X * size.Y > 60 or size.Z * size.Y > 60
	-- shops stay lit later than homes; the far stand-in's panes stand for two windows each and only
	-- exist where a window can be lit, so more of them are
	local share = if shop then math.max(windowShare, 0.7) elseif p:HasTag("FarWindow") then math.min(0.95, windowShare * 2) else windowShare
	local on = lampsLit and h < share
	p.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
	if not on then
		p.Color = if not lampsLit and shop then SHOP_DAY else WINDOW_DARK
		return
	end
	local kind = (h * 97.31) % 1
	local long = math.max(size.X, size.Z) > 14 -- a whole balcony band of glass: dimmer, never one bright bar
	local big = shop -- shopfronts: always warm
	local c = if kind < 0.07 and not big and not long then WINDOW_TV elseif kind < 0.8 and not big then (if kind < 0.6 then WINDOW_COLD_A else WINDOW_COLD_B) elseif kind < 0.88 and not big then WINDOW_WHITE else WINDOW_WARM_A:Lerp(WINDOW_WARM_B, kind)
	p.Color = if long then c:Lerp(Color3.new(0, 0, 0), 0.3) elseif p:HasTag("FarWindow") then c:Lerp(if kind < 0.8 then Color3.fromRGB(200, 215, 225) else Color3.fromRGB(255, 196, 120), 0.3) else c
end
-- the share of windows lit (0..1); re-sets them all, spread over frames, when it moves
local windowJob = 0
function WorldFx.setWindowShare(share: number)
	if math.abs(share - windowShare) < 0.02 then
		return
	end
	windowShare = share
	windowJob += 1
	local job = windowJob
	task.spawn(function()
		for i, p in CollectionService:GetTagged("Window") do
			if job ~= windowJob then
				return
			end
			WorldFx.setWindow(p)
			if i % 600 == 0 then
				task.wait()
			end
		end
	end)
end
CollectionService:GetInstanceAddedSignal("Window"):Connect(function(p)
	WorldFx.setWindow(p)
end)

---------------------------------------------------------------------
-- Quality: scales LOD distances + traffic density from the player's
-- Roblox graphics setting (and a little lower on phones/tablets)
---------------------------------------------------------------------
-- the main menu's Graphics setting (2026-11-02): Low / Medium / High / Ultra over Roblox's own
local qualityPick: number? = nil
local QUALITY = { Low = 0.6, Medium = 0.8, High = 1, Ultra = 1.15 }
-- (2026-11-14) the scale the light sweep uses; startLod sets it, a Graphics change in the menu updates it
local lightScale: number? = nil
function WorldFx.setQuality(name: string)
	if LowEnd.on then
		name = "Low" -- (2026-11-19) low-end mode keeps the Low look whatever Quality says
	end
	qualityPick = QUALITY[name]
	if lightScale then
		lightScale = WorldFx.qualityScale()
	end
	-- the costly screen effects: depth of field off on Medium (the wind blur; a player's own is LookDof)
	local Lighting = game:GetService("Lighting")
	for _, e in Lighting:GetChildren() do
		if e:IsA("DepthOfFieldEffect") and e.Name ~= "LookDof" then
			e.Enabled = name == "High" or name == "Ultra"
		end
	end
	-- (overnight, 2026-11-06: shadows are the dearest thing left on a phone: off on Low) the level
	-- sets shadows, glow, sun rays, reflections and fog
	LookFx.preset(name)
	pcall(function()
		workspace.Terrain.Decoration = name == "High" or name == "Ultra"
	end)
	LowEnd.applyWorld()
end

-- the level in use: picked by hand, or AUTO's (28 Dec: client/LowEnd, shared/AutoQuality)
function WorldFx.defaultQuality(): string
	return LowEnd.level()
end

local function normalScale(): number
	if qualityPick then
		local touch = game:GetService("UserInputService").TouchEnabled and not game:GetService("UserInputService").KeyboardEnabled
		return qualityPick * (if touch then 0.85 else 1)
	end
	local scale = 1
	local ok, level = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel
	end)
	if ok and level and level ~= Enum.SavedQualitySetting.Automatic then
		local n = tonumber(string.match(level.Name, "%d+")) or 10
		scale = 0.55 + 0.05 * n -- level 1 -> 0.6, level 10 -> 1.05
	end
	local UserInputService = game:GetService("UserInputService")
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		scale *= 0.8
	end
	return scale
end
function WorldFx.qualityScale(): number
	-- (2026-11-19) low-end mode (cheap phones) caps every count / range that follows this
	local s = normalScale()
	return if LowEnd.on then math.min(s, LowEnd.cap()) else s
end

---------------------------------------------------------------------
-- LOD: groups of small details (tag "LOD") are removed from the scene when
-- the camera is far away, and lights (tag "LODLight") are switched off.
-- Work is spread over frames so it never causes a hitch.
---------------------------------------------------------------------
-- (2026-11-02, owner: "on the summit make it so that u can see the city lights") groups with the
-- attribute Far are the far stand-ins (ReplicatedStorage.RivieraFar, see tools/riviera/FarCity.luau):
-- the other way round, shown only PAST their range, or while the real building they stand for
-- (ObjectValue "Real") is streamed out; NoScale keeps the range whatever the graphics level
type LodEntry = { inst: Instance, parent: Instance?, center: Vector3, range: number, shown: boolean, far: boolean, real: ObjectValue? }

local function startLod(scale: number)
	lightScale = scale
	local entries: { LodEntry } = {}
	local known: { [Instance]: boolean } = {}
	local function register(inst: Instance)
		if known[inst] then
			return
		end
		local center = inst:GetAttribute("Center")
		local range = inst:GetAttribute("Range")
		if typeof(center) ~= "Vector3" or type(range) ~= "number" then
			return
		end
		known[inst] = true
		local real = inst:FindFirstChild("Real")
		table.insert(entries, {
			inst = inst,
			parent = inst.Parent,
			center = center,
			range = if inst:GetAttribute("NoScale") then range else range * scale,
			shown = true,
			far = inst:GetAttribute("Far") == true,
			real = if real and real:IsA("ObjectValue") then real else nil,
		})
	end
	for _, inst in CollectionService:GetTagged("LOD") do
		register(inst)
	end
	CollectionService:GetInstanceAddedSignal("LOD"):Connect(register)

	local lights: { Light } = {}
	local knownLight: { [Instance]: boolean } = {}
	local function addLight(l: Instance)
		if l:IsA("Light") and not knownLight[l] then
			knownLight[l] = true
			table.insert(lights, l)
		end
	end
	for _, l in CollectionService:GetTagged("LODLight") do
		addLight(l)
	end
	-- (lights made later: house galleries, showcase cars, anything streamed in)
	CollectionService:GetInstanceAddedSignal("LODLight"):Connect(addLight)

	-- (2026-11-14, phones: on Yangon every venue stands near the start, so their ~150 always-on interior lights
	-- (showroom, palace, shops, the fuel and repair forecourts), 47 of them with shadows, were all on at once)
	-- the venues' own lights not already managed switch off past VENUE_LIGHT_RANGE and cast shadows only within
	-- VENUE_SHADOW_RANGE (none on phones or low graphics); a light that must stay as built sets attribute NoLod
	local VENUE_LIGHT_RANGE = 160
	local VENUE_SHADOW_RANGE = 80
	local function carLight(l: Instance): boolean
		-- (display / showcase cars keep their own lights: CarSkin switches a model's TailGlow off for good)
		local a = l.Parent
		while a and a ~= workspace do
			if a:HasTag("TowerShowcase") or a:FindFirstChild("Chassis") then
				return true
			end
			a = a.Parent
		end
		return false
	end
	local function venueLight(l: Instance, range: number?)
		if not l:IsA("Light") or l:GetAttribute("NoLod") or l:GetAttribute("LodRange") then
			return
		end
		if l.Name == "TailGlow" or carLight(l) then
			return
		end
		-- (exterior floods and lamps, DayOff: they keep the 300 of the street lamps, seen from the road at night)
		if not l:HasTag("DayOff") then
			l:SetAttribute("LodRange", range or VENUE_LIGHT_RANGE)
		end
		if (l :: Light).Shadows or l:HasTag("ShadowLight") then
			l:SetAttribute("ShadowRange", VENUE_SHADOW_RANGE)
			l:AddTag("ShadowLight")
		end
		if not l:HasTag("LODLight") then
			l:AddTag("LODLight")
		end
	end
	local function watchVenues(root: Instance?, range: number?)
		if not root then
			return
		end
		root.DescendantAdded:Connect(function(d)
			venueLight(d, range)
		end)
		task.spawn(function()
			for i, d in root:GetDescendants() do
				venueLight(d, range)
				if i % 2000 == 0 then
					task.wait()
				end
			end
		end)
	end
	task.spawn(function()
		watchVenues(workspace:WaitForChild("City", 30))
		local y = Config.mapRoot()
		watchVenues(y and y:WaitForChild("CarCare", 30))
		-- (2026-11-19, phones) the Persistent landmarks' ~280 small interior / facade lights (Bogyoke Market 112,
		-- Myanmar Centre 144) and the 60 Legends chips were all on from anywhere on the map: by distance now
		watchVenues(workspace:WaitForChild("Activities", 30))
		watchVenues(y and y:WaitForChild("Landmarks", 30), 320)
	end)
	-- the light ranges (worked out each sweep from lightScale, which follows the menu's Graphics choice):
	-- 560 wide enough that lights never visibly pop on/off block by block (past that a lamp's own glowing
	-- head still shows, but its light on the street is too far to see; 900 kept ~360 lights on at once,
	-- owner 2026-10-24: optimise), 300 for the Riviera's and Yangon's dense lamps, and street lamps near
	-- the camera (170) cast shadows, none on low graphics or phones
	local camera = workspace.CurrentCamera

	-- (2026-12-26, owner: "the game is so laggy") a big group, like the inside of the rewards hall (2,300 pieces),
	-- came back in one frame: an 80 ms freeze while driving past. Its pieces now come back SHOW_PER_FRAME a frame.
	-- (a group hidden again meanwhile is out of the scene: the rest just goes back into it, nothing to undo)
	-- (the same evening: three groups of just under 200 still came in one frame, and one folder of 400 is one piece:
	-- so smaller groups wait too, and a big folder is taken apart. Cars, people and models with a main part stay whole)
	local SHOW_PER_FRAME = 120
	local coming: { { piece: Instance, group: Instance, n: number } } = {}
	local comingAt = 1
	local function takeApart(group: Instance)
		for _, piece in group:GetChildren() do
			local n = 1 + #piece:GetDescendants()
			local split = n > SHOW_PER_FRAME and (piece:IsA("Folder") or (piece.ClassName == "Model" and (piece :: Model).PrimaryPart == nil and not piece:FindFirstChildWhichIsA("Humanoid") and not piece:FindFirstChild("Chassis")))
			table.insert(coming, { piece = piece, group = group, n = if split then 1 else n })
			piece.Parent = nil
			if split then
				takeApart(piece)
			end
		end
	end
	-- puts it back; gives how many pieces came in this frame
	local function show(e: LodEntry): number
		local n = #e.inst:GetDescendants()
		if n > SHOW_PER_FRAME / 2 then
			takeApart(e.inst)
			n = 0
		end
		e.inst.Parent = e.parent
		return n
	end
	local function putBack(piece: Instance, group: Instance)
		piece.Parent = group
	end
	local function bringIn()
		local put = 0
		while comingAt <= #coming and put < SHOW_PER_FRAME do
			local c = coming[comingAt]
			comingAt += 1
			pcall(putBack, c.piece, c.group) -- (the server may have destroyed it meanwhile)
			put += c.n
		end
		if comingAt > #coming and comingAt > 1 then
			table.clear(coming)
			comingAt = 1
		end
	end

	local cursor, lightCursor = 1, 1
	RunService.Heartbeat:Connect(function()
		bringIn()
		local camPos = camera.CFrame.Position
		-- ~1/16 of the groups per frame -> a full sweep about four times a second (owner, 2026-11-04: "optimize,
		-- a little glitchy"; driving hitched when many groups came in on one frame, up to 113 ms): at most
		-- 3 groups go in or out per frame, the rest on the next ones
		-- (28 Dec: half as many a frame in low-end mode, a sweep every half second)
		local lazy = if LowEnd.on then 2 else 1
		local budget = math.max(60 / lazy, math.ceil(#entries / 16 / lazy))
		local flips, came = 0, 0
		for _ = 1, math.min(budget, #entries) do
			if cursor > #entries then
				cursor = 1
			end
			local e = entries[cursor]
			cursor += 1
			local want = (e.center - camPos).Magnitude < e.range
			if e.far then
				if want then
					local real = e.real and e.real.Value
					want = real ~= nil and real:FindFirstChild("Body") == nil
				else
					want = true -- (past its range: no need to look the real building up)
				end
			end
			if e.far and e.inst:GetAttribute("Hide") then -- (stand-ins out on the map: taken out, streaming put them back in, so they are made invisible. 1 Jan 2027)
				for _, p in e.inst:GetChildren() do
					if p:IsA("BasePart") then
						p.LocalTransparencyModifier = if want then 0 else 1
					end
				end
				continue
			end
			if want ~= e.shown then
				e.shown = want
				if want then
					came += show(e)
				else
					e.inst.Parent = nil
				end
				flips += 1
				if flips >= 3 or came >= SHOW_PER_FRAME then
					break
				end
			end
		end
		local s = lightScale or scale
		-- (2026-11-18) Settings > Render distance scales the venue lights' LodRange too (MainMenu's player attribute)
		local rd = game:GetService("Players").LocalPlayer:GetAttribute("RenderDist")
		local lodS = s * (if type(rd) == "number" then math.min(rd, 1.5) else 1) -- (21 Nov: Max render distance keeps Ultra's light range)
		local lightRangeNow = 560 * s
		local rivieraLightRangeNow = 300 * s
		local shadowRangeNow = if s >= 0.85 then 170 else 0
		local lbudget = math.max(40 / lazy, math.ceil(#lights / 20 / lazy))
		for _ = 1, math.min(lbudget, #lights) do
			if #lights == 0 then
				break
			end
			if lightCursor > #lights then
				lightCursor = 1
			end
			local l = lights[lightCursor]
			-- (a light streamed out or destroyed: off the list, or the list grows all session; a light that
			-- streams back in is a new instance and is added again)
			if not l:IsDescendantOf(workspace) then
				knownLight[l] = nil
				lights[lightCursor] = lights[#lights]
				lights[#lights] = nil
				continue
			end
			lightCursor += 1
			local part = l.Parent
			-- (27 Nov) street lamps hang their light on an Attachment under the head (YangonStreetKit.lampLight)
			local at = if part and part:IsA("BasePart") then part.Position elseif part and part:IsA("Attachment") then part.WorldPosition else nil
			if at and not l:GetAttribute("NoLod") then
				local dist = (at - camPos).Magnitude
				-- the Riviera's dense lamps: only those near the camera light the street (phones)
				local own = l:GetAttribute("LodRange")
				local range = if type(own) == "number" then own * lodS elseif at.X > 9000 then rivieraLightRangeNow else lightRangeNow
				-- (27 Nov) low-end mode: no real street-lamp lights at all (the heads and glow sprites still show)
				local on = dist < range and (lampsLit or not l:HasTag("DayOff")) and not (LowEnd.on and l:HasTag("DayOff") and not l:HasTag("LowKeep"))
				if l.Enabled ~= on then
					l.Enabled = on
				end
				-- (no shadows at all on phones and low graphics: shadowRange 0)
				if l:HasTag("ShadowLight") then
					local ownShade = l:GetAttribute("ShadowRange")
					local shade = shadowRangeNow > 0 and dist < (if type(ownShade) == "number" then ownShade else shadowRangeNow)
					if l.Shadows ~= shade then
						l.Shadows = shade
					end
				end
			end
		end
	end)
end

local LAMP_ON = {
	R = Color3.fromRGB(255, 35, 35),
	Y = Color3.fromRGB(255, 176, 0),
	G = Color3.fromRGB(40, 255, 120),
}
-- unlit lenses: dark, but still tinted their colour like real glass
local LAMP_OFF = {
	R = Color3.fromRGB(52, 8, 8),
	Y = Color3.fromRGB(56, 38, 4),
	G = Color3.fromRGB(6, 40, 22),
}

---------------------------------------------------------------------
-- Monorail train
---------------------------------------------------------------------
type TrainPart = { part: BasePart, offset: CFrame }
type TrainCar = { parts: { TrainPart }, back: number }

local function buildTrain(folder: Instance): { TrainCar }
	local M = Config.Monorail
	local cars: { TrainCar } = {}
	local function add(list: { TrainPart }, size: Vector3, offset: CFrame, color: Color3, material: Enum.Material, transparency: number?, shape: Enum.PartType?): BasePart
		local p = Instance.new("Part")
		if shape then
			p.Shape = shape
		end
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Size = size
		p.Color = color
		p.Material = material
		p.Transparency = transparency or 0
		p.Reflectance = if material == Enum.Material.SmoothPlastic then 0.2 else 0
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CastShadow = false
		p.Parent = folder
		table.insert(list, { part = p, offset = offset })
		return p
	end
	local L = M.CarLength
	for k = 1, M.Cars do
		local list: { TrainPart } = {}
		-- body sits on top of the guideway; model origin = guideway centre line
		add(list, Vector3.new(4.6, 5, L - 1), CFrame.new(0, 4.3, 0), Color3.fromRGB(225, 228, 235), Enum.Material.SmoothPlastic)
		add(list, Vector3.new(4.7, 1.7, L - 4), CFrame.new(0, 4.9, 0), Color3.fromRGB(255, 226, 180), Enum.Material.Neon, 0.25)
		add(list, Vector3.new(4.75, 0.25, L - 2), CFrame.new(0, 3.2, 0), Config.Theme.Accent, Enum.Material.Neon)
		add(list, Vector3.new(4.2, 0.6, L - 2), CFrame.new(0, 7.05, 0), Color3.fromRGB(40, 42, 48), Enum.Material.Metal)
		-- straddle skirt wrapping the beam
		add(list, Vector3.new(5.2, 2.2, L - 3), CFrame.new(0, 1.0, 0), Color3.fromRGB(30, 32, 36), Enum.Material.Metal)
		local inside = add(list, Vector3.new(0.5, 0.5, 0.5), CFrame.new(0, 4.5, 0), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, 1)
		if k == 2 then
			-- low electric rumble you hear as the train passes overhead
			local hum = Instance.new("Sound")
			hum.SoundId = "rbxasset://sounds/action_falling.ogg"
			hum.Looped = true
			hum.Volume = 0.6
			hum.PlaybackSpeed = 0.5
			hum.RollOffMode = Enum.RollOffMode.InverseTapered
			hum.RollOffMinDistance = 20
			hum.RollOffMaxDistance = 260
			local eq = Instance.new("EqualizerSoundEffect")
			eq.LowGain = 6
			eq.MidGain = -4
			eq.HighGain = -24
			eq.Parent = hum
			hum.Parent = inside
			hum:Play()
		end
		local glow = Instance.new("PointLight")
		glow.Color = Color3.fromRGB(255, 220, 180)
		glow.Range = 16
		glow.Brightness = 1.2
		glow.Shadows = false
		glow.Parent = inside
		if k == 1 then
			-- aerodynamic nose + headlights
			add(list, Vector3.new(4.3, 4.2, 3), CFrame.new(0, 4, -L / 2 - 1), Color3.fromRGB(225, 228, 235), Enum.Material.SmoothPlastic)
			add(list, Vector3.new(4, 1.4, 0.2), CFrame.new(0, 5.2, -L / 2 - 2.55), Color3.fromRGB(20, 26, 36), Enum.Material.Glass, 0.2)
			local head = add(list, Vector3.new(3.4, 0.6, 0.3), CFrame.new(0, 3.6, -L / 2 - 3), Color3.fromRGB(235, 245, 255), Enum.Material.Neon)
			local spot = Instance.new("SpotLight")
			spot.Face = Enum.NormalId.Front
			spot.Range = 60
			spot.Angle = 50
			spot.Brightness = 3
			spot.Shadows = false
			spot.Parent = head
		elseif k == M.Cars then
			add(list, Vector3.new(3.4, 0.6, 0.3), CFrame.new(0, 3.6, L / 2 + 0.2), Color3.fromRGB(255, 20, 20), Enum.Material.Neon)
		end
		table.insert(cars, { parts = list, back = (k - 1) * (L + 1.2) })
	end
	return cars
end

---------------------------------------------------------------------
-- Start
---------------------------------------------------------------------
-- Shadows only from things whose shadow you'd see (owner, 2026-10-24: "optimize the game to not
-- make it lag but still have the beautiful quality"). The shadow pass drew more than the scene
-- itself (~2,100 draw calls): flat pieces (roads, sidewalks, markings, slabs: their shadow is a thin
-- line under them), tiny decoration and the far skyline stop casting; walls, buildings, poles,
-- trees and cars keep theirs. Done here on this screen only, spread over frames.
local function trimShadows()
	local city = workspace:FindFirstChild("City")
	if not city then
		return
	end
	local far = { Skyline = true, DistantSkyline = true }
	local n = 0
	for _, top in city:GetChildren() do
		local farAway = far[top.Name] == true
		for _, d in top:GetDescendants() do
			if d:IsA("BasePart") and d.CastShadow then
				local cf, h = d.CFrame, d.Size / 2
				-- its height in the world, whatever way it's turned
				local ey = math.abs(cf.RightVector.Y) * h.X + math.abs(cf.UpVector.Y) * h.Y + math.abs(cf.LookVector.Y) * h.Z
				local big = math.max(d.Size.X, d.Size.Y, d.Size.Z)
				if farAway or ey < 0.35 or big < 1.2 then
					d.CastShadow = false
				end
				n += 1
				if n % 4000 == 0 then
					task.wait()
				end
			end
		end
	end
end

function WorldFx.start()
	-- the Riviera's far stand-in lives in ReplicatedStorage (always on every client, never in the way
	-- in Studio's editor); here it moves into this player's world
	if workspace:FindFirstChild("Riviera") then
		task.spawn(function()
			-- (the loading screen may have moved it in already)
			local far = workspace:FindFirstChild("RivieraFar") or ReplicatedStorage:WaitForChild("RivieraFar", 60)
			if far then
				far.Parent = workspace
			end
		end)
	end
	-- the far city's night billboards (tag FarLight): on at night, past 450 studs, and only up on the
	-- hills (camera above 110), so phones on low graphics (which stop drawing parts far away) still
	-- see the city lights from the hills. They cost ~2.5 ms a frame, so not on high graphics (the
	-- real far city shows there) and not down in the streets (where buildings hide them anyway).
	local highGraphics = false
	pcall(function()
		local level = UserSettings():GetService("UserGameSettings").SavedQualityLevel
		highGraphics = level ~= Enum.SavedQualitySetting.Automatic and (tonumber(string.match(level.Name, "%d+")) or 0) >= 8
	end)
	task.spawn(function()
		local camera = workspace.CurrentCamera
		while true do
			task.wait(0.5)
			local camPos = camera.CFrame.Position
			local look = camera.CFrame.LookVector
			local cosHalf = math.cos(math.rad(math.min(89, camera.FieldOfView * 0.5 * camera.ViewportSize.X / math.max(1, camera.ViewportSize.Y) + 8)))
			-- (Studio preview: workspace attribute PreviewFarLights acts like a phone on low graphics)
			local up = camPos.Y > 110 and (not highGraphics or (RunService:IsStudio() and workspace:GetAttribute("PreviewFarLights") == true))
			for i, bb in CollectionService:GetTagged("FarLight") do
				local a = bb.Parent
				if bb:IsA("BillboardGui") and a and a:IsA("BasePart") and a:IsDescendantOf(workspace) then
					local rel = a.Position - camPos
					local dist = rel.Magnitude
					-- (only the ones in front of the camera: each costs a little every frame)
					local on = up and lampsLit and dist > 450 and rel:Dot(look) > dist * cosHalf
					if bb.Enabled ~= on then
						bb.Enabled = on
					end
				end
				if i % 400 == 0 then
					task.wait()
				end
			end
		end
	end)
	local lampCache: { [Instance]: boolean } = {}
	-- (28 Dec) a lamp's place in the plan never changes: read once, not five times a second
	local lampFacts: { [Instance]: { any } } = setmetatable({}, { __mode = "k" }) :: any
	task.spawn(trimShadows)
	-- (24 Dec) a low-end phone loads the map with the Low look already (no shadows, glow or rays), not from when its
	-- save arrives
	if LowEnd.on then
		WorldFx.setQuality("Low")
	end
	startLod(WorldFx.qualityScale())

	-- lamps + beacons (5 Hz is plenty)
	task.spawn(function()
		local blinkOn = true
		local blinkTimer = 0
		while true do
			local now = workspace:GetServerTimeNow()
			for _, lamp in CollectionService:GetTagged("TrafficLamp") do
				if lamp:IsA("BasePart") then
					local f = lampFacts[lamp]
					if not f then
						f = { lamp:GetAttribute("I"), lamp:GetAttribute("J"), lamp:GetAttribute("Axis"), lamp:GetAttribute("State") }
						if f[1] and f[2] and f[3] and f[4] then
							lampFacts[lamp] = f
						end
					end
					local mine = f[4] :: string
					local on = CityLayout.lightState(f[1], f[2], f[3], now) == mine
					if lampCache[lamp] ~= on then
						lampCache[lamp] = on
						lamp.Color = if on then LAMP_ON[mine] else LAMP_OFF[mine] or LAMP_OFF.R
						lamp.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
					end
				end
			end
			-- each signal head's glow takes the colour of its lit lens
			for _, glow in CollectionService:GetTagged("SignalGlow") do
				if glow:IsA("PointLight") then
					local st = CityLayout.lightState(glow:GetAttribute("I") :: number, glow:GetAttribute("J") :: number, glow:GetAttribute("Axis") :: string, now)
					local c = LAMP_ON[st]
					if glow.Color ~= c then
						glow.Color = c
					end
				end
			end
			blinkTimer += 1
			if blinkTimer >= 4 then
				blinkTimer = 0
				blinkOn = not blinkOn
				for _, b in CollectionService:GetTagged("Blink") do
					if b:IsA("BasePart") then
						b.Transparency = if blinkOn then 0 else 0.9
					end
				end
			end
			-- random neon flicker
			for _, f in CollectionService:GetTagged("Flicker") do
				if f:IsA("BasePart") then
					f.Transparency = if math.random() < 0.18 then 0.85 else 0
				end
			end
			task.wait(0.2)
		end
	end)

	-- monorail
	local train: { TrainCar } = {}
	-- (2026-11-03, optimising) the monorail runs round the old city's skyline: not in Monaco only
	if Config.Graphics.Monorail and not Config.monacoOnly() then
		local folder = Instance.new("Folder")
		folder.Name = "MonorailTrain"
		folder.Parent = workspace
		train = buildTrain(folder)
	end
	local trainParts: { BasePart } = {}
	local trainCFrames: { CFrame } = {}
	local loopLen = CityLayout.monorailLength()

	local function tracked(tag: string): { Instance }
		local list = CollectionService:GetTagged(tag)
		CollectionService:GetInstanceAddedSignal(tag):Connect(function(inst)
			table.insert(list, inst)
		end)
		return list
	end
	local searchTargets = tracked("SearchTarget")
	local boards = tracked("AnimatedBoard")

	local boardTimer = 0
	RunService.Heartbeat:Connect(function(dt)
		local now = workspace:GetServerTimeNow()

		-- searchlights sweep in slow figure-eights
		for _, target in searchTargets do
			if target:IsA("BasePart") then
				local base = target:GetAttribute("Base") :: Vector3?
				local phase = (target:GetAttribute("Phase") :: number?) or 0
				if base then
					local t = now * 0.22 + phase
					local offset = Vector3.new(math.sin(t) * 520, 1050, math.cos(t * 0.73) * 520)
					target.CFrame = CFrame.new(base + offset)
				end
			end
		end

		-- billboards (10 Hz)
		boardTimer += dt
		if boardTimer > 0.1 then
			boardTimer = 0
			for _, g in boards do
				if g:IsA("UIGradient") then
					g.Rotation = (g.Rotation + 4) % 360
					g.Offset = Vector2.new(math.sin(now * 0.8 + g.Rotation * 0.01) * 0.25, 0)
				end
			end
		end

		-- monorail (synced to server time so every player sees it in the same place)
		if #train > 0 then
			table.clear(trainParts)
			table.clear(trainCFrames)
			local head = (now * Config.Monorail.Speed) % loopLen
			for _, car in train do
				local s = head - car.back
				local front = CityLayout.monorailSample(s + Config.Monorail.CarLength / 2)
				local rear = CityLayout.monorailSample(s - Config.Monorail.CarLength / 2)
				local center = (front + rear) / 2
				local cf = CFrame.lookAt(center, center + (front - rear))
				for _, tp in car.parts do
					table.insert(trainParts, tp.part)
					table.insert(trainCFrames, cf * tp.offset)
				end
			end
			workspace:BulkMoveTo(trainParts, trainCFrames, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

return WorldFx
