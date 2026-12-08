-- LimitedShop (ModuleScript, ReplicatedStorage.Shared.UI.LimitedShop). CLIENT ONLY. 8 Dec 2026, worker store-design.
-- Owner, 8 Dec: "do it like blade ball, u see in the video they sell pack and when u press e, GUI pop up and it says pack
-- for some price and u can buy individual too" (vault GYM ARC/Research/bladeball_limited_2026-12-07/owner_clip_18-17).
-- ONE screen for a limited DROP (every Config/Limiteds item with the same `drop`, or its own key), in our kit:
--   * the header bar: the drop's title (peppermint conveyor), GONE IN + the live countdown, the red X
--   * the bottom row: a big art tile per item (art, name, its own timer, its REAL stock "84/100"; SOLD OUT / OWNED);
--     a Pack (kind "Pack", includes = {keys}) is the gold tile with "SAVE <sum - price>"; when you own part of it, it
--     turns into "COMPLETE THE SET": the missing item at its own price
--   * top-left for the picked tile: the Buy slab (ChatGPT buy art + the moving rainbow edge, the item pictures inside) and
--     the kit Gift tile (GiftPicker.OpenItem); no TRY (owner removed it)
--   * under it: every real stat line of the picked item (a pack: grouped per item)
--   * on the right: a LIVE preview, never a ViewportFrame (owner: laggy, bad light): a hidden booth far off the map, the
--     camera cuts to it while the screen is open and a copy of YOUR avatar does the real lift with the item's real FX.
--     Reduced Motion: a still pose.
-- API:  LimitedShop.Open(dropOrItemKey?, pickKey?)   (default: the first drop on sale)
--       LimitedShop.Close()   LimitedShop.IsOpen()
--       LimitedShop.RegisterPreview(kind, fn(body: Model, item) -> cleanup?)   e.g. "Gauntlets" (ns-gauntlets)
-- Buying = the same server path as the Store (PlayerAction "LimitedBuy", key: the server reserves one real unit).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local Pieces = require(Shared.UI.Pieces)
local Limiteds = require(Shared.Config.Limiteds)
local Auras = require(Shared.Config.Auras)
local New = Theme.New
local player = Players.LocalPlayer

local LimitedShop = {}

local GOLD, WHITE, INK = Color3.fromHex("#FFCA42"), Color3.new(1, 1, 1), Color3.fromHex("#101019")
local GREEN, RED = Color3.fromHex("#5BE35B"), Color3.fromHex("#FF4A5E")
-- the drop's picture per item when its config has no `art` (the North Star product icon, the same art as the stand + card)
local ART = { NorthStar = "rbxassetid://137712089409151" }
-- (8 Dec, owner: the tile art was blurry) a 1024 x 452 crop at the tile's own ratio, from the full-size 1254 source
-- (Art/LimitedShop/tile/ns_tile_1024.png), so the tile never upscales
local TILE_ART = { NorthStar = "rbxassetid://96794504188180" }
-- (founder + owner 8 Dec) the North Star's real perks, until Config/Auras.Perks.NorthStar.lines is there
local FALLBACK_LINES = {
	NorthStar = {
		{ "Muscle EXP", "+100%" }, { "Coins", "x2.00" }, { "Offline Coins", "+100%" }, { "Show Prizes", "+50%" },
		{ "Spurt Progress", "+15%" }, { "Starlight (30 studs)", "+10% EXP" }, { "Lift VFX", "Custom" },
	},
}
local KIND_WORD = { Aura = "AURA", Gauntlets = "GAUNTLETS", Pack = "PACK" }

---------------------------------------------------------------------------------------------------------------- data
local function itemsOf(drop: string): { any }
	local out = {}
	for _, it in ipairs(Limiteds.List) do
		if (it.drop or it.key) == drop and it.id and it.id ~= 0 then table.insert(out, it) end
	end
	return out
end
local function dropOf(key: string?): string?
	if key then
		local it = Limiteds.ByKey[key]
		if it then return it.drop or it.key end
		for _, x in ipairs(Limiteds.List) do if x.drop == key then return key end end
	end
	local now = Workspace:GetServerTimeNow()
	for _, it in ipairs(Limiteds.List) do
		if Limiteds.InWindow(it, now) then return it.drop or it.key end
	end
	return nil
end
local function attr(key, field) return ReplicatedStorage:GetAttribute(Limiteds.Attr(key, field)) end
local function stateOf(it): (string, number?, number?)
	local st = attr(it.key, "State") or "off"
	return st, tonumber(attr(it.key, "Left")), tonumber(attr(it.key, "Stock")) or it.stock
end
local function owns(key: string): boolean
	return player:GetAttribute("Limited_" .. key) ~= nil
end
local function artOf(it): string
	if it.art then return it.art end
	if ART[it.key] then return ART[it.key] end
	local a = it.aura and Auras.ById and Auras.ById[it.aura]
	return (a and a.Icon) or ""
end
local function linesOf(it): { any }
	if type(it.lines) == "table" then return it.lines end
	local p = it.aura and rawget(Auras, "Perks") and Auras.Perks[it.aura]
	if type(p) == "table" and type(p.lines) == "table" and #p.lines > 0 then return p.lines end
	return FALLBACK_LINES[it.key] or FALLBACK_LINES[it.aura or ""] or {}
end
local function includesOf(it): { any }
	local out = {}
	for _, k in ipairs(it.includes or {}) do
		local x = Limiteds.ByKey[k]
		if x then table.insert(out, x) end
	end
	return out
end
-- what the tile sells right now: the item itself, or (a pack you own part of) the one missing piece
local function offerOf(it): (any?, string)
	if owns(it.key) then return nil, "owned" end
	if it.kind == "Pack" then
		local missing = {}
		for _, x in ipairs(includesOf(it)) do if not owns(x.key) then table.insert(missing, x) end end
		if #missing == 0 then return nil, "owned" end
		if #missing < #(it.includes or {}) then
			if #missing == 1 then return missing[1], "complete" end
		end
	end
	return it, "normal"
end
local function clock(sec: number): string
	sec = math.max(0, math.floor(sec))
	local d, h, m, s = sec // 86400, (sec % 86400) // 3600, (sec % 3600) // 60, sec % 60
	if d > 0 then return string.format("%dd %02dh", d, h) end
	if h > 0 then return string.format("%dh %02dm", h, m) end
	return string.format("%dm %02ds", m, s)
end
local function left(it): number
	return (it.endsAt or math.huge) - Workspace:GetServerTimeNow()
end

---------------------------------------------------------------------------------------------------------------- booth
-- the hidden preview room, far off the map, built on this client only the first time the screen opens
local BOOTH_AT = Vector3.new(2600, 420, 2600)
local booth, podiumTop = nil, nil
local function part(props)
	props.Anchored, props.CanCollide, props.CanQuery, props.CanTouch, props.CastShadow = true, false, false, false, props.CastShadow == true
	props.TopSurface, props.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	return New("Part", props)
end
local function buildBooth()
	if booth and booth.Parent then return end
	booth = New("Model", { Name = "LimitedPreviewBooth" })
	local o = BOOTH_AT
	local dark, wall = Color3.fromHex("#0B0C12"), Color3.fromHex("#06070B")
	-- the room (inside faces only matter): floor, ceiling, four walls
	part({ Name = "Floor", Size = Vector3.new(90, 1, 90), CFrame = CFrame.new(o + Vector3.new(0, -0.5, 0)), Color = dark,
		Material = Enum.Material.SmoothPlastic, Reflectance = 0.08, Parent = booth })
	-- (v12n: the room casts shadows, so the daytime sun can't flood the booth through its ceiling and walls)
	part({ Name = "Ceiling", Size = Vector3.new(90, 1, 90), CFrame = CFrame.new(o + Vector3.new(0, 40.5, 0)), Color = wall, CastShadow = true, Parent = booth })
	for i, d in ipairs({ Vector3.new(0, 0, -45.5), Vector3.new(0, 0, 45.5), Vector3.new(-45.5, 0, 0), Vector3.new(45.5, 0, 0) }) do
		local size = if i <= 2 then Vector3.new(92, 42, 1) else Vector3.new(1, 42, 92)
		part({ Name = "Wall" .. i, Size = size, CFrame = CFrame.new(o + d + Vector3.new(0, 20, 0)), Color = wall, CastShadow = true, Parent = booth })
	end
	-- (8 Dec, owner: "the lighting at the north star preview is awful") a product-shot studio, like an item preview in Blade
	-- Ball / Gym League: a well-lit hero on a dark, rich background. No neon (owner: too bright).
	-- the podium: a dark glossy disc, a soft warm glow under the feet (a light, not a neon plate)
	local cyl = CFrame.Angles(0, 0, math.rad(90))
	part({ Name = "Podium", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.2, 10, 10), CFrame = CFrame.new(o + Vector3.new(0, 0.6, 0)) * cyl,
		Color = Color3.fromHex("#121319"), Material = Enum.Material.SmoothPlastic, Reflectance = 0.06, Parent = booth }) -- (v12n: 0.22 mirrored the bright sky)
	part({ Name = "Lip", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.14, 10.3, 10.3), CFrame = CFrame.new(o + Vector3.new(0, 1.1, 0)) * cyl,
		Color = Color3.fromHex("#3A2026"), Material = Enum.Material.SmoothPlastic, Reflectance = 0.1, Parent = booth })
	podiumTop = o + Vector3.new(0, 1.3, 0)
	local under = part({ Name = "FeetGlow", Size = Vector3.new(1, 1, 1), Transparency = 1, CFrame = CFrame.new(o + Vector3.new(0, 1.9, 0.6)), Parent = booth })
	New("PointLight", { Brightness = 1.4, Range = 6, Color = Color3.fromHex("#FFC9A8"), Shadows = false, Parent = under })
	-- the backdrop: a dark sweep with a soft radial glow (lighter behind the body, dark at the edges), not lit by the lights
	local back = part({ Name = "Backdrop", Size = Vector3.new(84, 40, 1), CFrame = CFrame.new(o + Vector3.new(-4, 12, -16)), Color = Color3.new(0, 0, 0),
		Material = Enum.Material.SmoothPlastic, Parent = booth })
	local sg = New("SurfaceGui", { Name = "Radial", Face = Enum.NormalId.Front, LightInfluence = 0, Brightness = 1.25, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		PixelsPerStud = 12, Parent = back })
	New("ImageLabel", { Name = "Glow", BackgroundTransparency = 1, Image = "rbxassetid://99159043012082", Size = UDim2.fromScale(1, 1), Parent = sg })
	-- three lights: a warm KEY from the upper left-front (~45 deg) with shadows, a cool RIM from behind and above (plus a
	-- faint red one), a soft low FILL from the right so no shadow goes black
	local function spot(name, at, look, props)
		local p = part({ Name = name, Size = Vector3.new(1, 1, 1), Transparency = 1, CFrame = CFrame.lookAt(o + at, o + look), Parent = booth })
		props.Face, props.Parent = Enum.NormalId.Front, p
		return New("SpotLight", props)
	end
	-- (v12p, founder: "skin and gauntlets read almost white") key 9 -> 3, rim 10 -> 4, red 4 -> 2.5, fill 0.9 -> 0.5: the skin reads
	-- tan like in the world; the studio look (dark ambient, exposure) is held every frame in frameCamera's render step
	spot("Key", Vector3.new(-9, 12, 10), Vector3.new(0, 3.5, 0), { Brightness = 3, Range = 32, Angle = 42, Color = Color3.fromHex("#FFF0DC"), Shadows = true })
	spot("Rim", Vector3.new(3, 12, -9), Vector3.new(0, 4.5, 0), { Brightness = 4, Range = 26, Angle = 55, Color = Color3.fromHex("#D6E6FF"), Shadows = false })
	spot("RimRed", Vector3.new(-6, 7, -8), Vector3.new(0, 3.5, 0), { Brightness = 2.5, Range = 20, Angle = 50, Color = Color3.fromHex("#FF5B70"), Shadows = false })
	local fill = part({ Name = "Fill", Size = Vector3.new(1, 1, 1), Transparency = 1, CFrame = CFrame.new(o + Vector3.new(8, 2.5, 6)), Parent = booth })
	New("PointLight", { Brightness = 0.5, Range = 18, Color = Color3.fromHex("#DCE5FF"), Shadows = false, Parent = fill })
	-- a slow drift of tiny sparkles in the air (off with Reduced Motion)
	local air = part({ Name = "Air", Size = Vector3.new(30, 1, 20), Transparency = 1, CFrame = CFrame.new(o + Vector3.new(0, 14, -4)), Parent = booth })
	New("ParticleEmitter", { Name = "Sparkle", Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 6, Lifetime = NumberRange.new(4, 7),
		Speed = NumberRange.new(0.4, 1.2), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -0.3, 0),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.18), NumberSequenceKeypoint.new(1, 0) }),
		Transparency = NumberSequence.new(0.25), LightEmission = 1, Color = ColorSequence.new(Color3.fromHex("#FFE9C2")), Parent = air })
	booth.Parent = Workspace
end

-- your avatar, copied for the booth (stripped of scripts, sounds, name tags and anything you wear as an effect)
local STRIP = { "Script", "LocalScript", "ModuleScript", "Sound", "ParticleEmitter", "Beam", "Trail", "Light", "BillboardGui", "SurfaceGui",
	"Highlight", "Fire", "Smoke", "Sparkles", "Tool", "ForceField", "Animator", "ProximityPrompt" }
local function avatarCopy(): Model?
	local char = player.Character
	if not (char and char:FindFirstChild("HumanoidRootPart")) then return nil end
	local was = char.Archivable
	char.Archivable = true
	local ok, copy = pcall(char.Clone, char)
	char.Archivable = was
	if not ok or not copy then return nil end
	-- (8 Dec, owner: "the shoulders are weird") keep the real MuscleRig sizes: a cloned Humanoid re-scales every body part to
	-- its scale values once parented, which shrank the torso and arms and left the delt meshes floating out wide
	local h0 = copy:FindFirstChildOfClass("Humanoid")
	if h0 then h0.AutomaticScalingEnabled = false end
	for _, p in ipairs(char:GetChildren()) do
		local q = p:IsA("BasePart") and copy:FindFirstChild(p.Name)
		if q and q:IsA("BasePart") then
			q.Size = p.Size
			for _, a in ipairs(p:GetChildren()) do
				local b = a:IsA("Attachment") and q:FindFirstChild(a.Name)
				if b and b:IsA("Attachment") then b.CFrame = a.CFrame end
			end
		end
	end
	for _, d in ipairs(copy:GetDescendants()) do
		local kill = false
		for _, class in ipairs(STRIP) do if d:IsA(class) then kill = true break end end
		if not kill and (string.find(d.Name, "Aura") or string.find(d.Name, "VFX")) and not d:IsA("BasePart") then kill = true end
		if kill then d:Destroy() end
	end
	for name in pairs(copy:GetAttributes()) do copy:SetAttribute(name, nil) end
	local hum = copy:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		hum.PlatformStand = true
	end
	for _, p in ipairs(copy:GetDescendants()) do
		if p:IsA("BasePart") then
			p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
			if p.Name == "HumanoidRootPart" then p.Anchored, p.Transparency = true, 1 else p.Anchored, p.Massless = false, true end
		end
	end
	copy.Name = "PreviewBody"
	return copy
end

-- the double-biceps flex (the stand's own pose) on Motor6D / AnimationConstraint joints
local function jointsOf(b: Model)
	local j = {}
	for _, m in ipairs(b:GetDescendants()) do
		if m:IsA("Motor6D") or m:IsA("AnimationConstraint") then
			if m:IsA("AnimationConstraint") then m.IsKinematic = true end
			local n = m.Name
			if n == "RightShoulder" or n == "Right Shoulder" then j.rs = m
			elseif n == "LeftShoulder" or n == "Left Shoulder" then j.ls = m
			elseif n == "RightElbow" then j.re = m
			elseif n == "LeftElbow" then j.le = m end
		end
	end
	j.r15 = j.re ~= nil
	return j
end
local SH_R, SH_L = CFrame.Angles(0, 0, math.rad(50)), CFrame.Angles(0, 0, math.rad(-50))
local function pose(j, k: number, shake: number)
	if not (j and j.rs and j.ls) then return end
	local wob = CFrame.Angles(0, 0, math.rad(math.sin(os.clock() * 30) * 1.5 * shake))
	if j.r15 then
		j.rs.Transform = CFrame.new():Lerp(SH_R, k) * wob
		j.ls.Transform = CFrame.new():Lerp(SH_L, k) * wob
		if j.re then j.re.Transform = CFrame.Angles(0, 0, math.rad(95) * k) end
		if j.le then j.le.Transform = CFrame.Angles(0, 0, math.rad(-95) * k) end
	else
		j.rs.Transform = CFrame.Angles(0, 0, math.rad(150) * k) * wob
		j.ls.Transform = CFrame.Angles(0, 0, math.rad(-150) * k) * wob
	end
end
local function envelope(t: number): (number, number)
	if t < 0.5 then local u = t / 0.5 return 1 - (1 - u) ^ 3, 0 end
	if t < 2.0 then return 1, math.clamp((t - 0.5) / 0.6, 0, 1) end
	if t < 2.7 then local u = (t - 2.0) / 0.7 return 1 - u * u * (3 - 2 * u), 0 end
	return 0, 0
end

-- what each kind shows on the body; other workers add theirs (LimitedShop.RegisterPreview)
local previews = {}
function LimitedShop.RegisterPreview(kind: string, fn)
	previews[kind] = fn
end
previews.Aura = function(body: Model, it)
	local aura = it.aura
	if not aura then return nil end
	local handle
	if string.find(string.lower(aura), "north") then
		local ok, NorthStarFX = pcall(require, Shared.VFX.NorthStarFX)
		if ok then
			local ok2, h = pcall(NorthStarFX.Build, body, { others = false }) -- (north-star, 8 Dec: the preview shows exactly what the owner gets)
			if ok2 and h then handle = h end
		end
	end
	if not handle then
		local ok, AuraVFX = pcall(require, Shared.VFX.AuraVFX)
		if ok and AuraVFX.Valid(aura) then
			local ok2, h = pcall(AuraVFX.Build, body, aura, { others = true })
			if ok2 and h then handle = h end
		end
	end
	if handle and handle.SetPower then pcall(handle.SetPower, handle, 1) end
	return function() if handle then pcall(handle.Destroy, handle) end end
end
previews.Pack = function(body: Model, it)
	local cleanups = {}
	for _, x in ipairs(includesOf(it)) do
		local fn = previews[x.kind]
		if fn then
			local ok, c = pcall(fn, body, x)
			if ok and c then table.insert(cleanups, c) end
		end
	end
	return function() for _, c in ipairs(cleanups) do pcall(c) end end
end
local function liftKeyOf(it): string?
	if it.liftfx then return it.liftfx end
	if it.kind == "Pack" then
		for _, x in ipairs(includesOf(it)) do local k = liftKeyOf(x) if k then return k end end
	end
	local a = it.aura and Auras.ById and Auras.ById[it.aura]
	return a and a.liftfx or nil
end

---------------------------------------------------------------------------------------------------------------- screen
local gui, root, ui = nil, nil, {}
local statsRoom, fitStats = 120, nil
local colW, sizeTiles = 340, nil -- (v12v) the left column's width; sizes the tile row (defined after tileFor) -- (v12n: the stat list's room and its fit, defined with the stat rows below)
local reframe = nil -- (v12o: re-aim the preview camera when the layout changes; defined with the stage below)
local open, dropKey, items, pickedKey = false, nil, {}, nil
local stage = { body = nil, joints = nil, cleanup = nil, liftT = -1, nextLift = 0, conn = nil, cam = nil, forKey = nil }
local modalHandle = {}

local function label(props)
	local t = Kit.Text(props)
	t:SetAttribute("KeepColor", true)
	t:SetAttribute("AllowSmall", true)
	return t
end
local function stroke(t, color, thick)
	local s = t:FindFirstChild("TextStroke") or New("UIStroke", { Name = "TextStroke", Parent = t })
	s.Color, s.Thickness, s.LineJoinMode = color or INK, thick or 2, Enum.LineJoinMode.Round
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	s.Transparency = 0
	return s
end
local function heavy(t)
	local f = t.FontFace
	t.FontFace = Font.new(f.Family, Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
end

local function build()
	if gui then return end
	gui = Theme.ScreenGui({ Name = "LimitedShop", Enabled = false, DisplayOrder = 32, Parent = player:WaitForChild("PlayerGui") })
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.IgnoreGuiInset = true
	-- the dark gradient over the left of the 3D scene (the words read on it), and a light one along the bottom
	New("Frame", { Name = "ShadeLeft", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.fromScale(0.62, 1), Parent = gui }, {
		New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.6, 0.5), NumberSequenceKeypoint.new(1, 1) }) }),
	})
	New("Frame", { Name = "ShadeBottom", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0.42), Parent = gui }, {
		New("UIGradient", { Rotation = -90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) }) }),
	})
	root = Kit.Root(gui)

	-- header bar: the kit's lit header plate, title left, GONE IN in the middle, the red X right
	local header = New("Frame", { Name = "Header", BackgroundColor3 = WHITE, BorderSizePixel = 0, Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -24, 0, 46), Parent = root }, {
		New("UICorner", { CornerRadius = UDim.new(0, 10) }),
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#3A3D47")), ColorSequenceKeypoint.new(0.12, Color3.fromHex("#26282F")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#15161A")) }) }),
		New("UIStroke", { Color = Color3.fromHex("#0A0A0C"), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	New("Frame", { Name = "Rim", BackgroundTransparency = 1, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4), Parent = header }, {
		New("UICorner", { CornerRadius = UDim.new(0, 8) }),
		New("UIStroke", { Color = WHITE, Transparency = 0.82, Thickness = 1 }),
	})
	ui.title = label({ Name = "Title", Text = "", Font = "Title", TextSize = 28, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(14, 4), Size = UDim2.new(0.38, 0, 1, -8), TextColor3 = WHITE, Parent = header })
	local gone = New("Frame", { Name = "GoneIn", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.56, 0.5),
		Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, Parent = header }, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local gw = label({ Name = "Word", Text = "GONE IN", Font = "Title", TextSize = 20, LayoutOrder = 1, AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 28), TextColor3 = WHITE, Parent = gone })
	stroke(gw, INK, 2)
	local ic = Pieces.Icon("timer", RED, { Name = "Clock", LayoutOrder = 2, Size = UDim2.fromOffset(22, 22), Parent = gone })
	ic:SetAttribute("KeepColor", true)
	ui.gone = label({ Name = "Time", Text = "", Font = "Number", TextSize = 22, LayoutOrder = 3, AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 28), TextColor3 = GOLD, Parent = gone })
	stroke(ui.gone, INK, 2)
	local close = Kit.CloseButton({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(38, 38), Parent = header })
	close.Activated:Connect(function() LimitedShop.Close() end)
	ui.header = header

	-- the buy row: Buy slab (+ item pictures inside) and the Gift tile
	local buyRow = New("Frame", { Name = "BuyRow", BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 64), Size = UDim2.fromOffset(360, 46), Parent = root })
	local slab, setSlab = Kit.Slab("Gold", { Name = "Buy", Size = UDim2.fromOffset(270, 46), ZIndex = 4, Parent = buyRow }, { text = "Buy", robux = 799 })
	ui.slab, ui.setSlab = slab, setSlab
	ui.pics = {}
	for i = 1, 3 do
		local holder = New("Frame", { Name = "Pic" .. i, BackgroundColor3 = Color3.fromHex("#1A1B22"), LayoutOrder = 10 + i, Size = UDim2.fromOffset(38, 38),
			ZIndex = 9, Visible = false, Parent = slab:WaitForChild("Content") }, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			New("UIStroke", { Color = INK, Thickness = 2 }),
		})
		local img = New("ImageLabel", { Name = "Art", BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, Size = UDim2.new(1, -4, 1, -4),
			Position = UDim2.fromOffset(2, 2), ZIndex = 10, Parent = holder }, { New("UICorner", { CornerRadius = UDim.new(0, 6) }) })
		ui.pics[i] = { holder = holder, img = img }
	end
	slab.Activated:Connect(function() LimitedShop._buy() end)
	ui.gift = Kit.GiftTile({ Name = "Gift", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 280, 0.5, 0), Size = UDim2.fromOffset(46, 46), ZIndex = 4, Parent = buyRow })
	ui.gift.Activated:Connect(function() LimitedShop._gift() end)
	ui.buyRow = buyRow

	-- the stat list under it (glass, one line per perk, the value in gold on the right)
	local stats = New("ScrollingFrame", { Name = "Stats", BackgroundColor3 = Color3.fromHex("#0C0D12"), BackgroundTransparency = 0.35, BorderSizePixel = 0,
		Position = UDim2.fromOffset(14, 134), Size = UDim2.fromOffset(338, 120), ScrollBarThickness = 3, ScrollBarImageColor3 = GOLD,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, Parent = root }, {
		New("UICorner", { CornerRadius = UDim.new(0, 10) }),
		New("UIStroke", { Color = Color3.fromHex("#0A0A0C"), Thickness = 2, Transparency = 0.2 }),
		New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }),
		New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	ui.stats = stats
	-- (v12n) the "there is more" fade along the list's cut edge
	ui.statsFade = New("Frame", { Name = "StatsMore", BackgroundColor3 = Color3.fromHex("#0C0D12"), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1),
		Size = UDim2.fromOffset(338, 22), ZIndex = 3, Visible = false }, {
		New("UICorner", { CornerRadius = UDim.new(0, 10) }),
		New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.15) }) }),
	})
	ui.statsFade:SetAttribute("Glass", false) -- (no auto glass rim on a fade; set before it is parented)
	ui.statsFade.Parent = root
	stats:WaitForChild("UIListLayout"):GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() task.defer(fitStats) end)
	stats:GetPropertyChangedSignal("CanvasPosition"):Connect(function() task.defer(fitStats) end)

	-- the tile row along the bottom
	ui.tiles = New("Frame", { Name = "Tiles", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -10),
		Size = UDim2.new(1, -24, 0, 116), Parent = root }, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom }),
	})
	ui.tileOf = {}

	-- keep the header under Roblox's top bar; the stat list fills the room down to the tiles
	Kit.OnTopbar(function()
		local top = math.max(8, Kit.UnderTopbar(root))
		header.Position = UDim2.fromOffset(12, top)
		local sc = Kit.Scale()
		local h = if root.AbsoluteSize.Y > 0 and sc > 0 then root.AbsoluteSize.Y / sc else 390
		local w = if root.AbsoluteSize.X > 0 and sc > 0 then root.AbsoluteSize.X / sc else 844
		-- (v12v, owner: "the preview is so small and the buttons are so big") the left column (~38%) holds the stats, the
		-- Buy/Gift row (the Store panel's 46 px) and the tile row; the body gets the whole right side, header to bottom
		colW = math.clamp(math.floor(w * 0.38), 250, 470)
		local tileH = math.clamp(math.floor(colW * 0.27), 74, 116)
		ui.tiles.Size = UDim2.fromOffset(colW, tileH)
		if sizeTiles then sizeTiles(tileH) end
		local buyY = h - 10 - tileH - 12 - 46
		buyRow.Position, buyRow.Size = UDim2.fromOffset(14, buyY), UDim2.fromOffset(colW - 2, 46)
		slab.Size = UDim2.fromOffset(colW - 2 - 46 - 8, 46)
		ui.gift.Position, ui.gift.Size = UDim2.new(0, colW - 2 - 46, 0.5, 0), UDim2.fromOffset(46, 46)
		stats.Position = UDim2.fromOffset(14, top + 56)
		statsRoom = math.max(60, buyY - 8 - (top + 56))
		stats.Size = UDim2.fromOffset(colW - 2, statsRoom)
		ui.statsFade.Size = UDim2.fromOffset(colW - 2, 22)
		task.defer(fitStats)
		if reframe then task.defer(reframe) end
	end)
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if reframe then task.defer(reframe) end end)
	-- B / Escape closes
	UserInputService.InputBegan:Connect(function(input, processed)
		if not open then return end
		if input.KeyCode == Enum.KeyCode.ButtonB or (input.KeyCode == Enum.KeyCode.Escape and not processed) then LimitedShop.Close() end
	end)
end

local function tileFor(it, order: number)
	local t = ui.tileOf[it.key]
	if t then t.button.LayoutOrder = order return t end
	local pack = it.kind == "Pack"
	local W, H = if pack then 252 else 236, 104
	local button = New("ImageButton", { Name = it.key, AutoButtonColor = false, BackgroundColor3 = Color3.fromHex("#14151C"), BorderSizePixel = 0,
		LayoutOrder = order, Size = UDim2.fromOffset(W, H), Image = "", Parent = ui.tiles }, {
		New("UICorner", { CornerRadius = UDim.new(0, 12) }),
	})
	local edge = New("UIStroke", { Name = "Edge", Color = if pack then GOLD else INK, Thickness = if pack then 2.5 else 2.5, Parent = button })
	-- (8 Dec: a plain clipping Frame, not a CanvasGroup: a CanvasGroup draws into a lower-res texture and blurred the art;
	-- the art and the fade carry their own rounded corners)
	local clipF = New("Frame", { Name = "Clip", BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.fromScale(1, 1), Parent = button })
	if pack then
		New("Frame", { Name = "GoldWash", BackgroundColor3 = GOLD, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = clipF }, {
			New("UICorner", { CornerRadius = UDim.new(0, 12) }),
			New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#FFE27A"), Color3.fromHex("#C98A12")) }),
		})
	end
	local art = New("ImageLabel", { Name = "Art", BackgroundTransparency = 1, Image = TILE_ART[it.key] or artOf(it), ScaleType = Enum.ScaleType.Crop,
		Size = UDim2.fromScale(1, 1), ImageTransparency = if pack then 0.08 else 0, Parent = clipF }, {
		New("UICorner", { CornerRadius = UDim.new(0, 12) }),
	})
	New("Frame", { Name = "Fade", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0.62), Parent = clipF }, {
		New("UICorner", { CornerRadius = UDim.new(0, 12) }),
		New("UIGradient", { Rotation = -90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) }) }),
	})
	local name = label({ Name = "Name", Text = string.upper(it.name or it.key), Font = "Title", TextSize = 21, TextXAlignment = Enum.TextXAlignment.Left,
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -6), Size = UDim2.new(1, -20, 0, 24), TextColor3 = if pack then GOLD else WHITE,
		ZIndex = 3, Parent = button })
	-- (v12o: a long name ("NORTH STAR GAUNTLETS") shrinks to fit its tile instead of running off it)
	local function fitName()
		local w, tb = name.AbsoluteSize.X, name.TextBounds.X
		if w <= 0 or tb <= 0 then return end
		local want = if name.TextSize < 21 and tb * 21 / name.TextSize <= w then 21 else name.TextSize
		if tb > w then want = math.max(11, math.floor(name.TextSize * w / tb)) end
		if want ~= name.TextSize then name.TextSize = want end
	end
	name:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitName)
	name:GetPropertyChangedSignal("TextBounds"):Connect(fitName)
	task.defer(fitName)
	heavy(name)
	stroke(name, INK, 2.2)
	local kind = label({ Name = "Kind", Text = KIND_WORD[it.kind or ""] or string.upper(it.kind or ""), Font = "Chunky", TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 11, 1, -30), Size = UDim2.new(1, -20, 0, 14),
		TextColor3 = Color3.fromHex("#C9CEDA"), ZIndex = 3, Parent = button })
	stroke(kind, INK, 1.6)
	-- its own timer (top right) and its real stock (top left)
	local timer = label({ Name = "Timer", Text = "", Font = "Number", TextSize = 15, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 6),
		Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromHex("#0D0E14"), BackgroundTransparency = 0.15,
		TextColor3 = WHITE, ZIndex = 3, Parent = button }, nil)
	New("UICorner", { CornerRadius = UDim.new(0, 7), Parent = timer })
	New("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7), Parent = timer })
	local stock = label({ Name = "Stock", Text = "", Font = "Number", TextSize = 15, Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromHex("#0D0E14"), BackgroundTransparency = 0.15, TextColor3 = GOLD, ZIndex = 3,
		Parent = button })
	New("UICorner", { CornerRadius = UDim.new(0, 7), Parent = stock })
	New("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7), Parent = stock })
	local save = nil
	if pack then
		local sum = 0
		for _, x in ipairs(includesOf(it)) do sum += x.price or 0 end
		if sum > (it.price or 0) then
			save = Kit.SlantTag("SAVE " .. Kit.Format(sum - it.price), "Red", { Name = "Save", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -6, 1, -31), -- (v12o: on the PACK line, off the name)
				Size = UDim2.fromOffset(92, 24), ZIndex = 4, Parent = button })
		end
	end
	-- the state over the art: SOLD OUT / ENDED / OWNED / COMPLETE THE SET
	local flag = label({ Name = "Flag", Text = "", Font = "Title", TextSize = 22, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.44),
		Size = UDim2.new(1, -10, 0, 26), TextColor3 = WHITE, ZIndex = 5, Visible = false, Parent = button })
	heavy(flag)
	stroke(flag, INK, 2.4)
	-- the pointer above the picked tile
	local pointer = New("Frame", { Name = "Pointer", BackgroundColor3 = GOLD, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, -6),
		Size = UDim2.fromOffset(13, 13), Rotation = 45, ZIndex = 0, Visible = false, Parent = button })
	t = { button = button, edge = edge, art = art, name = name, timer = timer, stock = stock, flag = flag, pointer = pointer, save = save, it = it, pack = pack,
		scale = New("UIScale", { Parent = button }) }
	button.Activated:Connect(function() LimitedShop._pick(it.key) end)
	ui.tileOf[it.key] = t
	task.defer(function() if sizeTiles then sizeTiles() end end)
	return t
end

-- (v12v) the tile row fits the left column; under 170 wide a tile is compact: its name is the kind word (the header
-- already says NORTH STAR), the per-tile timer hides (GONE IN is in the header), SAVE sits on the name row
sizeTiles = function(th)
	th = th or (ui.tiles and ui.tiles.Size.Y.Offset) or 104
	if not ui.tileOf then return end
	local n = 0
	for _, t in pairs(ui.tileOf) do if t.button.Visible then n += 1 end end
	n = math.max(n, 1)
	local tw = math.floor((colW - 8 * (n - 1)) / n)
	local compact = tw < 170
	for _, t in pairs(ui.tileOf) do
		t.button.Size = UDim2.fromOffset(tw, th)
		t.compact = compact
		local kindL = t.button:FindFirstChild("Kind")
		local short = KIND_WORD[t.it.kind or ""] or string.upper(t.it.kind or "")
		t.name.Text = if compact and short ~= "" then short else string.upper(t.it.name or t.it.key)
		if kindL then kindL.Visible = not compact end
		if compact then t.timer.Visible = false end
		if t.save then
			if compact then
				t.save.AnchorPoint, t.save.Position, t.save.Size = Vector2.new(1, 1), UDim2.new(1, -4, 1, -6), UDim2.fromOffset(66, 19)
			else
				t.save.AnchorPoint, t.save.Position, t.save.Size = Vector2.new(1, 1), UDim2.new(1, -6, 1, -31), UDim2.fromOffset(92, 24)
			end
		end
	end
end

-- a stat line: the perk on the left, its value in gold on the right
local function statRow(order: number, a: string, b: string)
	-- (v12n, owner: values clipped at some resolutions) both halves wrap and the row grows to fit (no fixed 20/36 px row,
	-- no overlap between the label and the value); the list then shows whole rows only (fitStats)
	local row = New("Frame", { Name = "Row" .. order, BackgroundTransparency = 1, LayoutOrder = order, Size = UDim2.new(1, 0, 0, 20),
		AutomaticSize = Enum.AutomaticSize.Y, Parent = ui.stats }, {
		New("UIPadding", { PaddingBottom = UDim.new(0, 3) }),
	})
	local l = label({ Name = "Label", Text = a, Font = "Chunky", TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(0.5, -4, 0, 18),
		AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = WHITE, Parent = row })
	stroke(l, INK, 1.6)
	local v = label({ Name = "Value", Text = b, Font = "Chunky", TextSize = 15, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.5, -4, 0, 18), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = GOLD, Parent = row })
	stroke(v, INK, 1.6)
	New("Frame", { Name = "Rule", BackgroundColor3 = WHITE, BackgroundTransparency = 0.9, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 3), Size = UDim2.new(1, 0, 0, 1), Parent = row })
end
-- (v12n) the stat list is as tall as the room allows, cut at a row edge (never half a row); a soft fade shows there is more
fitStats = function()
	local st = ui.stats
	if not (st and st.Parent) then return end
	local unit = if st.Size.Y.Offset > 0 then st.AbsoluteSize.Y / st.Size.Y.Offset else 1
	if unit <= 0 then return end
	local canvasY = st.CanvasPosition.Y
	local bottoms = {}
	for _, c in ipairs(st:GetChildren()) do
		if c:IsA("GuiObject") and c.Visible then
			table.insert(bottoms, (c.AbsolutePosition.Y + c.AbsoluteSize.Y - st.AbsolutePosition.Y) / unit + canvasY)
		end
	end
	table.sort(bottoms)
	-- (a cut list ends 1 px under a row; a list that fits keeps its bottom padding)
	local pad = 8
	local h = if #bottoms > 0 then bottoms[1] + 1 else statsRoom
	for i, b in ipairs(bottoms) do
		local want = if i == #bottoms then b + pad else b + 1
		if want <= statsRoom then h = want end
	end
	h = math.floor(math.min(h, math.max(statsRoom, (bottoms[1] or 0) + pad)) + 0.5)
	st.Size = UDim2.fromOffset(colW - 2, h)
	local more = #bottoms > 0 and bottoms[#bottoms] + pad > h + 1
	if ui.statsFade then
		ui.statsFade.Position = UDim2.fromOffset(st.Position.X.Offset, st.Position.Y.Offset + h)
		ui.statsFade.Visible = more and st.CanvasPosition.Y < (bottoms[#bottoms] + pad - h) - 2
	end
end
local function statHead(order: number, text: string)
	local h = label({ Name = "Head" .. order, Text = text, Font = "Title", TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 20), TextColor3 = GOLD, Parent = ui.stats })
	heavy(h)
	stroke(h, INK, 1.8)
end

---------------------------------------------------------------------------------------------------------------- stage
local function stopStage()
	stage.camCF = nil
	pcall(function() RunService:UnbindFromRenderStep("LimitedShopCam") end)
	if stage.conn then stage.conn:Disconnect() stage.conn = nil end
	if stage.cleanup then pcall(stage.cleanup) stage.cleanup = nil end
	if stage.body then stage.body:Destroy() stage.body = nil end
	stage.joints, stage.forKey = nil, nil
end
local Lighting = game:GetService("Lighting")
local STUDIO_AMB = Color3.fromHex("#2A2C36")
local function frameCamera(body: Model)
	local cam = Workspace.CurrentCamera
	local _, size = body:GetBoundingBox()
	local h = math.max(4, size.Y)
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 46
	-- (v12o) the body stands in the free part of the screen: right of the buy/stat column, under the header and above
	-- the tile row when the tiles reach under it (3 tiles on a phone), re-aimed on every resize (reframe)
	local vp = cam.ViewportSize
	local x0, y0, x1, y1 = vp.X * 0.42, 0, vp.X, vp.Y
	pcall(function()
		local function right(g) return g.AbsolutePosition.X + g.AbsoluteSize.X end
		x0 = math.max(right(ui.buyRow), right(ui.stats)) + 10
		y0 = ui.header.AbsolutePosition.Y + ui.header.AbsoluteSize.Y + 6
		local tileRight, tileTop = 0, vp.Y
		for _, t in pairs(ui.tileOf) do
			if t.button.Visible then
				tileRight = math.max(tileRight, right(t.button))
				tileTop = math.min(tileTop, t.button.AbsolutePosition.Y)
			end
		end
		-- (v12v) the window's own bottom/right (= the viewport on a device; the emulated phone area in a TestPhoneSize test)
		local rt = ui.header.Parent
		x1 = math.min(vp.X, rt.AbsolutePosition.X + rt.AbsoluteSize.X)
		local yb = math.min(vp.Y, rt.AbsolutePosition.Y + rt.AbsoluteSize.Y)
		if tileRight > x0 + (x1 - x0) * 0.2 then y1 = tileTop - 8 else y1 = yb - (yb - y0) * 0.01 end -- (room under the pedestal)
	end)
	if x1 - x0 < vp.X * 0.2 or y1 - y0 < vp.Y * 0.25 then x0, y0, x1, y1 = vp.X * 0.42, 0, vp.X, vp.Y end
	local tanH = math.tan(math.rad(cam.FieldOfView / 2))
	-- (v12p, founder: "no aura visible") frame the aura too: the North Star pair orbits round and above the head, so the shot
	-- runs from the podium to ~30% of a body above the head (was the body alone: the stars sat behind the header)
	local hh = h * 1.14 -- (v12v, owner: "the preview is so small": was 1.3 and 1.04, the stars still clear the head)
	local fitH = (hh * 1.0) / (2 * tanH * (y1 - y0) / vp.Y) -- distance where body + aura fill the free height
	local wide = math.max(size.X, size.Z) * 1.05
	local fitW = wide / (2 * tanH * (vp.X / vp.Y) * (x1 - x0) / vp.X) -- ...and its width
	local dist = math.max(fitH, fitW)
	local visH = 2 * dist * tanH
	local visW = visH * vp.X / vp.Y
	local nx = ((x0 + x1) / 2 - vp.X / 2) / vp.X
	local ny = ((y0 + y1) / 2 - vp.Y / 2) / vp.Y
	local center = Vector3.new(podiumTop.X, podiumTop.Y + hh * 0.5, podiumTop.Z)
	local eye = center + Vector3.new(-nx * visW, ny * visH, dist)
	cam.CFrame = CFrame.lookAt(eye, eye + Vector3.new(0, 0, -1))
	-- (the game's camera scripts put CameraType back to Custom: hold the shot every frame, after the camera step)
	stage.camCF = cam.CFrame
	pcall(function() RunService:UnbindFromRenderStep("LimitedShopCam") end)
	RunService:BindToRenderStep("LimitedShopCam", Enum.RenderPriority.Camera.Value + 2, function()
		local c = Workspace.CurrentCamera
		if not stage.camCF then return end
		if c.CameraType ~= Enum.CameraType.Scriptable then c.CameraType = Enum.CameraType.Scriptable end
		c.CFrame = stage.camCF
		c.FieldOfView = 46
		-- (v12p) hold the studio look: GymMoodClient tweens Ambient / exposure per zone and DayNightClient writes
		-- OutdoorAmbient, which washed the booth back to daylight a moment after it opened
		if stage.amb then
			local L = Lighting
			if L.Ambient ~= STUDIO_AMB then L.Ambient = STUDIO_AMB end
			if L.OutdoorAmbient ~= STUDIO_AMB then L.OutdoorAmbient = STUDIO_AMB end
			if L.ExposureCompensation ~= 0 then L.ExposureCompensation = 0 end
			if L.EnvironmentDiffuseScale ~= 0.2 then L.EnvironmentDiffuseScale = 0.2 end
		end
	end)
end
reframe = function()
	if stage.body and stage.body.Parent and stage.camCF then frameCamera(stage.body) end
end
local function showOnStage(it)
	if not it then return end
	if stage.forKey == it.key and stage.body and stage.body.Parent then return end
	stopStage()
	buildBooth()
	local body = avatarCopy()
	if not body then return end
	body.Parent = booth
	-- stand it on the podium facing the camera (+Z)
	local _, size = body:GetBoundingBox()
	body:PivotTo(CFrame.new(podiumTop + Vector3.new(0, size.Y / 2 + 0.05, 0)) * CFrame.Angles(0, math.pi + math.rad(-12), 0)) -- (faces the camera, a little turned)
	local cf2, size2 = body:GetBoundingBox()
	body:PivotTo(body:GetPivot() + Vector3.new(0, podiumTop.Y - (cf2.Position.Y - size2.Y / 2) + 0.02, 0))
	stage.body, stage.forKey = body, it.key
	stage.joints = jointsOf(body)
	local fn = previews[it.kind or ""] or previews.Aura
	local ok, c = pcall(fn, body, it)
	if ok then stage.cleanup = c else warn("[LimitedShop] preview: " .. tostring(c)) end
	frameCamera(body)
	local LiftFX = nil
	pcall(function() LiftFX = require(Shared.VFX.LiftFX) end)
	local liftKey = liftKeyOf(it)
	stage.liftT, stage.nextLift = -1, os.clock() + 0.6
	stage.conn = RunService.RenderStepped:Connect(function(dt)
		if not (stage.body and stage.body.Parent) then return end
		local calm = Theme.ReducedMotion()
		if calm then pose(stage.joints, 1, 0) return end -- (Reduced Motion: a still pose)
		local now = os.clock()
		if now >= stage.nextLift then
			stage.nextLift = now + 4.2
			stage.liftT = 0
			if LiftFX and LiftFX.Preview and liftKey then pcall(LiftFX.Preview, stage.body, liftKey, true) end
		end
		if stage.liftT >= 0 then
			stage.liftT += dt
			local k, shake = envelope(stage.liftT)
			pose(stage.joints, k, shake)
			if stage.liftT > 2.8 then stage.liftT = -1 pose(stage.joints, 0, 0) end
		end
	end)
end
local function saveCamera()
	local cam = Workspace.CurrentCamera
	stage.cam = { type = cam.CameraType, subject = cam.CameraSubject, cf = cam.CFrame, fov = cam.FieldOfView }
	-- (v12n, owner: "the lighting at the north star preview is awful") the world's bright daytime ambient washed the
	-- booth out (a black shirt read grey): a dark studio ambient while the screen is open, the world's back on close
	local L = Lighting
	stage.amb = { L.Ambient, L.OutdoorAmbient, L.ExposureCompensation, L.EnvironmentDiffuseScale }
	L.Ambient, L.OutdoorAmbient = STUDIO_AMB, STUDIO_AMB
	player:SetAttribute("HideWorldSnow", true) -- (v12q, founder: no snow drifting over the product shot; BlizzardClient reads it)
end
local function restoreCamera()
	local cam = Workspace.CurrentCamera
	player:SetAttribute("HideWorldSnow", nil)
	if stage.amb then
		local L = Lighting
		L.Ambient, L.OutdoorAmbient = stage.amb[1], stage.amb[2]
		L.ExposureCompensation, L.EnvironmentDiffuseScale = stage.amb[3], stage.amb[4]
		stage.amb = nil
	end
	local s = stage.cam
	if not s then return end
	cam.FieldOfView = s.fov
	cam.CameraType = if s.type == Enum.CameraType.Scriptable then Enum.CameraType.Custom else s.type
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	cam.CameraSubject = hum or s.subject
	stage.cam = nil
end

---------------------------------------------------------------------------------------------------------------- paint
local function picked()
	for _, it in ipairs(items) do if it.key == pickedKey then return it end end
	return items[1]
end
local function paintTiles()
	local now = Workspace:GetServerTimeNow()
	for _, it in ipairs(items) do
		local t = ui.tileOf[it.key]
		if t then
			local st, l, s = stateOf(it)
			local _, why = offerOf(it)
			t.timer.Text = clock(left(it))
			t.timer.Visible = st == "on" and why ~= "owned" and not t.compact
			t.stock.Text = if l and s then (Kit.Format(l) .. "/" .. Kit.Format(s)) else ""
			t.stock.Visible = st == "on" and l ~= nil
			local flag = if why == "owned" then "OWNED" elseif st == "soldout" then "SOLD OUT" elseif st == "ended" or now >= (it.endsAt or math.huge) then "ENDED"
				elseif why == "complete" then "COMPLETE THE SET" else nil
			t.flag.Visible = flag ~= nil
			t.flag.Text = flag or ""
			t.flag.TextColor3 = if why == "owned" then GREEN elseif why == "complete" then GOLD else WHITE
			t.art.ImageTransparency = if st == "soldout" or st == "ended" then 0.55 else (if t.pack then 0.08 else 0)
			if t.save then t.save.Visible = why == "normal" and st == "on" end
			local sel = it.key == (picked() and picked().key)
			t.pointer.Visible = sel
			t.edge.Color = if sel then GOLD else (if t.pack then Color3.fromHex("#C98A12") else INK)
			t.edge.Thickness = if sel then 3.5 else 2.5
			t.scale.Scale = if sel then 1.03 else 1
		end
	end
	-- GONE IN: the soonest end of what's on sale
	local soon = math.huge
	for _, it in ipairs(items) do soon = math.min(soon, it.endsAt or math.huge) end
	ui.gone.Text = if soon < math.huge then clock(soon - now) else ""
end
local function paintPicked()
	local it = picked()
	if not it then return end
	local st = stateOf(it)
	local offer, why = offerOf(it)
	-- the Buy slab
	local sellable = offer ~= nil and st == "on" and Workspace:GetServerTimeNow() < (it.endsAt or math.huge)
	if offer and why == "complete" then sellable = stateOf(offer) == "on" end
	if sellable then
		Kit.SetSlabStyle(ui.slab, "Gold")
		ui.setSlab("Buy", Kit.Format(offer.price or 0))
		Kit.RainbowEdge(ui.slab)
	else
		Kit.SetSlabStyle(ui.slab, if why == "owned" then "Green" else "Grey")
		ui.setSlab(if why == "owned" then "Owned" elseif st == "soldout" then "Sold out" else "Ended", nil)
		Kit.RainbowEdgeOff(ui.slab)
	end
	ui.slab:SetAttribute("BuyKey", if sellable and offer then offer.key else nil)
	-- the pictures inside the slab: the item, or every piece of a pack
	local pics = if it.kind == "Pack" then includesOf(it) else { it }
	if why == "complete" and offer then pics = { offer } end
	for i, p in ipairs(ui.pics) do
		local x = pics[i]
		p.holder.Visible = false -- (v12v, owner: the picture in the slab repeated the card)
		if x then p.img.Image = artOf(x) end
	end
	-- the Gift tile (only while the gift flow says this item can be gifted)
	local canGift = false
	local ok, GiftPicker = pcall(require, Shared.UI.GiftPicker)
	if ok and type(GiftPicker) == "table" and GiftPicker.CanItem then
		local ok2, yes = pcall(GiftPicker.CanItem, it.key)
		canGift = ok2 and yes == true and st == "on"
	end
	ui.gift.Visible = canGift
	-- the stat lines
	for _, c in ipairs(ui.stats:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
	local n = 0
	local function addLines(x)
		for _, ln in ipairs(linesOf(x)) do
			n += 1
			statRow(n, tostring(ln[1] or ln.label or ""), tostring(ln[2] or ln.value or ""))
		end
	end
	if it.kind == "Pack" then
		for _, x in ipairs(includesOf(it)) do
			n += 1
			statHead(n, string.upper((x.name or x.key) .. " · " .. (KIND_WORD[x.kind or ""] or "")))
			addLines(x)
		end
	else
		addLines(it)
	end
	ui.stats.CanvasPosition = Vector2.zero
	-- the title of the drop
	ui.title.Text = string.upper(items[1] and (items[1].dropName or items[1].name) or "")
	-- the preview
	showOnStage(it)
end
local function paintAll()
	if not open then return end
	paintTiles()
	paintPicked()
end

---------------------------------------------------------------------------------------------------------------- actions
function LimitedShop._pick(key: string)
	if pickedKey == key then return end
	pickedKey = key
	pcall(function() require(Shared.Audio).PlayUI("Click") end)
	paintAll()
end
function LimitedShop._buy()
	local key = ui.slab:GetAttribute("BuyKey")
	if not key then return end
	local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local pa = Remotes and Remotes:FindFirstChild("PlayerAction")
	if pa then
		pa:FireServer("ShopEvent", { event = "LimitedShopPrompt" })
		pa:FireServer("LimitedBuy", key)
	end
end
function LimitedShop._gift()
	local it = picked()
	if not it then return end
	local ok, GiftPicker = pcall(require, Shared.UI.GiftPicker)
	if not ok or type(GiftPicker.OpenItem) ~= "function" then return end
	local drop, key = dropKey, it.key
	LimitedShop.Close()
	GiftPicker.OpenItem(key, { back = function() LimitedShop.Open(drop, key) end })
end

function LimitedShop.IsOpen(): boolean return open end

function LimitedShop.Open(key: string?, pickKey: string?)
	local drop = dropOf(key)
	if not drop then return false end
	local list = itemsOf(drop)
	if #list == 0 then return false end
	build()
	dropKey, items = drop, list
	-- tiles: this drop's items in config order, the pack last; any other drop's tiles hidden
	for k, t in pairs(ui.tileOf) do t.button.Visible = false end
	table.sort(items, function(a, b)
		if (a.kind == "Pack") ~= (b.kind == "Pack") then return b.kind == "Pack" end
		return (table.find(Limiteds.List, a) or 0) < (table.find(Limiteds.List, b) or 0)
	end)
	for i, it in ipairs(items) do tileFor(it, i).button.Visible = true end
	pickedKey = pickKey or (key and Limiteds.ByKey[key] and key) or items[1].key
	if not open then
		open = true
		Kit.TakeScreen(modalHandle)
		saveCamera()
		gui.Enabled = true
		Theme.FadeWindow(root, true, 0.18, true)
	end
	stage.forKey = nil
	paintAll()
	pcall(function() Kit.FancyTitle(ui.title, { style = items[1].titleStyle or "peppermint", glow = false }) end)
	return true
end

function LimitedShop.Close()
	if not open then return end
	open = false
	Kit.FreeScreen(modalHandle)
	stopStage()
	restoreCamera()
	if gui then gui.Enabled = false end
end
modalHandle.close = LimitedShop.Close
modalHandle.isOpen = LimitedShop.IsOpen

-- live: stock, state and what you own; the timers every second
local function watch(name: string)
	if string.sub(name, 1, 8) == "Limited_" and open then paintAll() end
end
ReplicatedStorage.AttributeChanged:Connect(watch)
player.AttributeChanged:Connect(watch)
task.spawn(function()
	while true do
		task.wait(1)
		if open then paintTiles() end
	end
end)
player.CharacterAdded:Connect(function() if open then LimitedShop.Close() end end)

return LimitedShop
