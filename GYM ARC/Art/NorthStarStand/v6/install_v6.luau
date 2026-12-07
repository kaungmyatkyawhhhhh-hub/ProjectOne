-- North Star stand v6 install (Edit, worker north-star, 7 Dec 2026, saved v3074). Run in the Studio command bar / execute_luau.
-- Owner: modern Gym League look (one neon colour on dark glass, thin neon frames, full-bleed product art), shared slow bob,
-- high-detail VFX, no back sign, no plinth plaque. Client = StandV6Client.lua (StarterPlayerScripts).
-- Needs: ServerStorage.NorthStarStandV6Kit (asset 139475634703947, PackageLink removed). Every kit piece sits at the glb origin
-- with one shared rotation; FRAME (up = Base up, front = BoardBezel -> BoardNeon) maps each piece to "front = -Z (the hall)".
-- Layout table (studs, floor top y 0.15, stand faces -Z toward the hall; C = (10.9, 0.15, -8.9)):
--   Base 10.6 x 0.28 x 9.0 at C (z -13.4..-4.4, wall -4.0) | Deck 7.0 x 0.22 x 5.2 centre (C.x, 0.54, -8.0), top 0.65
--   Mannequin feet on the deck top at (10.9, 0.65, -8.0); Ring R 2.4 round them + 8 gold standing stars
--   BoardHero (product icon 137712089409151) at (C.x + 4.3, 5.1, C.z - 1) | BoardLift (lift art) at (C.x - 4.3, 5.1, C.z - 1), scale 0.9
--   Stats scale 0.72 at (C.x - 2.4, 2.3, C.z - 3.1) | BuyPad at (C.x + 2.0, 0.43, C.z - 3.4), screen on the measured slope
--   Swirls at (C.x -+ 1.75, 5.55, C.z + 2.6), yaw +-15 (MapAudit snap), Spin 0.5 | Shards x3 Float + Turn
--   Header 9 x 4.3 SurfaceGui at (C.x, 11.6, C.z + 0.2): icons, NORTH STAR, live stock, price, real ENDS IN
-- Floating pieces carry Floating = true (MapAudit clean).
local IMG = {
	hero = "rbxassetid://137712089409151", lift = "rbxassetid://135105275823320",
	swirl = "rbxassetid://106484033916915", bolt = "rbxassetid://97016302636731", spark = "rbxassetid://81650896887745",
}
local RED, WHITE, GOLD, GREEN = Color3.fromHex("#FF1F35"), Color3.fromHex("#FFF1F1"), Color3.fromHex("#FFD36A"), Color3.fromHex("#2BFF6A")
local GLASS = Color3.fromHex("#121826")
local Theme = require(game.ReplicatedStorage.Shared.UI.Theme)
local FH, FT = Theme.Fonts.Heading, Theme.Fonts.Chunky
local gym = workspace.Gym
local C = Vector3.new(10.9, 0.15, -8.9)
local kit = game.ServerStorage.NorthStarStandV6Kit
local K = {}
for _, p in ipairs(kit:GetDescendants()) do if p:IsA("MeshPart") then K[p.Name] = p end end
local base = K.Base
local up = base.CFrame.UpVector
local fwd = (K.BoardNeon.Position - K.BoardBezel.Position); fwd = (fwd - up * fwd:Dot(up)).Unit
local FRAME = CFrame.lookAt(base.Position, base.Position + fwd, up)
local REL = {}
for n, p in pairs(K) do REL[n] = FRAME:ToObjectSpace(p.CFrame) end
local function piece(name, parent, at, s, props)
	s = s or 1
	local p = K[name]:Clone()
	local r = REL[name]
	p.Size = p.Size * s
	p.CFrame = at * CFrame.new(r.Position * s) * r.Rotation
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	for k, v in pairs(props or {}) do p[k] = v end
	p.Parent = parent
	return p
end
local function neon(c, t) return { Material = Enum.Material.Neon, Color = c, Transparency = t or 0 } end
-- dark "glass": SmoothPlastic (Roblox Glass reads light grey in the hall)
local glass = { Material = Enum.Material.SmoothPlastic, Color = Color3.fromHex("#0A0E17"), Reflectance = 0.1 }
local function at(pos, yaw) return CFrame.new(pos) * CFrame.Angles(0, math.rad(yaw or 0), 0) end
local function new(cls, props, parent) local i = Instance.new(cls) for k, v in pairs(props or {}) do i[k] = v end i.Parent = parent return i end
local function corner(g, r) new("UICorner", { CornerRadius = UDim.new(r or 0, r and 0 or 18) }, g) end

-- clean out: v5, the back sign and the whole plinth (plaque) go; AuraStandClient copes with no prompt
for _, n in ipairs({ "NorthStarStandV5", "NorthStarStandV6" }) do local o = gym:FindFirstChild(n) if o then o:Destroy() end end
local st = gym.NorthStarStand
for _, n in ipairs({ "NorthStarSign", "Plinth" }) do local o = st:FindFirstChild(n) if o then o:Destroy() end end
local sp = game.StarterPlayer.StarterPlayerScripts:FindFirstChild("StandV5Client") if sp then sp:Destroy() end
local ga = game.ReplicatedStorage:FindFirstChild("GymAssets")
local tpl = ga and ga:FindFirstChild("StandV5FX") if tpl then tpl:Destroy() end
st:SetAttribute("OnDaisV5", nil)
st:SetAttribute("OnDaisV6", true)

local FEET = Vector3.new(C.X, 0.65, -8.0)
local man = st.Mannequin
local bcf, bsz = man:GetBoundingBox()
man:PivotTo(man:GetPivot() + Vector3.new(FEET.X - man:GetPivot().X, FEET.Y - (bcf.Position.Y - bsz.Y / 2), FEET.Z - man:GetPivot().Z))
st.StandZone.Position = Vector3.new(C.X, 0.25, -8.0)

local V6 = new("Model", { Name = "NorthStarStandV6", ModelStreamingMode = Enum.ModelStreamingMode.Persistent })
V6:SetAttribute("LimitedKey", "NorthStar")
V6:SetAttribute("AuditNote", "Showpiece stand v6 (Gym League style). Boards, stats, header and shards are Floating on purpose (client bob), swirls spin (StandV6Client).")
V6.Parent = gym
local function group(name, pivot, attrs)
	local m = new("Model", { Name = name }, V6)
	for k, v in pairs(attrs or {}) do m:SetAttribute(k, v) end
	m.WorldPivot = pivot
	return m
end

-- platform
local plat = group("Platform", at(Vector3.new(C.X, 0.29, C.Z)))
local b = piece("Base", plat, at(Vector3.new(C.X, 0.29, C.Z)), 1, glass); b.CanCollide, b.CanQuery = true, true
piece("BaseNeon", plat, at(Vector3.new(C.X, 0.29, C.Z)), 1, neon(RED))
piece("BaseNeonLow", plat, at(Vector3.new(C.X, 0.29, C.Z)), 1, neon(RED, 0.25))
local deckAt = at(Vector3.new(C.X, 0.54, -8.0))
local deck = piece("Deck", plat, deckAt, 1, { Material = Enum.Material.SmoothPlastic, Color = Color3.fromHex("#121A2B"), Reflectance = 0.1 })
deck.CanCollide, deck.CanQuery = true, true
piece("DeckNeon", plat, deckAt, 1, neon(WHITE, 0.1))
new("ParticleEmitter", { Name = "Sparks", Texture = IMG.spark, Rate = 7, Lifetime = NumberRange.new(1.8, 3), Speed = NumberRange.new(1, 2.2),
	EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(8, 8), Shape = Enum.ParticleEmitterShape.Box,
	Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.28), NumberSequenceKeypoint.new(1, 0) }),
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) }),
	Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.5, RED), ColorSequenceKeypoint.new(1, GOLD) }),
	LightEmission = 1, Drag = 0.6, RotSpeed = NumberRange.new(-60, 60), Rotation = NumberRange.new(0, 360) }, deck)

local ringM = group("FeetRing", at(Vector3.new(C.X, 0.75, -8.0)))
piece("Ring", ringM, at(Vector3.new(C.X, 0.75, -8.0)), 1, neon(RED, 0.05))
for i = 0, 7 do
	local a = i * math.pi / 4
	local pos = Vector3.new(C.X + math.sin(a) * 2.4, 0.85 + 0.31, -8.0 + math.cos(a) * 2.4)
	piece("RingStar", ringM, CFrame.lookAt(pos, Vector3.new(C.X, pos.Y, -8.0)) * CFrame.Angles(0, math.pi, 0), 1, { Material = Enum.Material.Neon, Color = GOLD })
end

local function board(name, pos, img, tag)
	local m = group(name, at(pos), { Float = true, FaceCam = true, Floating = true })
	piece("BoardBezel", m, at(pos), 0.9, glass)
	piece("BoardNeon", m, at(pos), 0.9, neon(RED))
	local scr = new("Part", { Name = "Screen", Size = Vector3.new(3.45, 3.45, 0.02), CFrame = at(pos) * CFrame.new(0, 0, -0.11), Anchored = true,
		CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Color = GLASS, Material = Enum.Material.SmoothPlastic }, m)
	local g = new("SurfaceGui", { Name = "ArtGui", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(512, 512),
		LightInfluence = 0, Brightness = 1.15, MaxDistance = 140, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, scr)
	local im = new("ImageLabel", { Name = "Art", Size = UDim2.fromScale(1, 1), BackgroundColor3 = GLASS, Image = img, ScaleType = Enum.ScaleType.Crop }, g)
	im:SetAttribute("HasOwnFrame", true)
	corner(im, 0.035)
	local edge = new("Frame", { Name = "RainbowEdge", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3 }, g)
	corner(edge, 0.035)
	local s = new("UIStroke", { Thickness = 7, Transparency = 0.35, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, edge)
	new("UIGradient", { Rotation = 45, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromHex("#FF5A7A")), ColorSequenceKeypoint.new(0.25, Color3.fromHex("#FFD36A")),
		ColorSequenceKeypoint.new(0.5, Color3.fromHex("#7CFFB2")), ColorSequenceKeypoint.new(0.75, Color3.fromHex("#7AB8FF")), ColorSequenceKeypoint.new(1, Color3.fromHex("#D58BFF")) }) }, s)
	local band = new("Frame", { Name = "Band", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.new(0, 0, 0, 52),
		AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromHex("#0B0F18"), BackgroundTransparency = 0.2, ZIndex = 4 }, g)
	corner(band, 0.5)
	new("UIStroke", { Thickness = 2, Color = RED, Transparency = 0.1 }, band)
	new("UIPadding", { PaddingLeft = UDim.new(0, 22), PaddingRight = UDim.new(0, 22) }, band)
	new("TextLabel", { Name = "Tag", Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = tag, FontFace = FH,
		TextSize = 34, TextColor3 = WHITE, ZIndex = 5 }, band)
	return m
end
board("BoardHero", Vector3.new(C.X + 4.3, 5.1, C.Z - 1.0), IMG.hero, "AURA")
board("BoardLift", Vector3.new(C.X - 4.3, 5.1, C.Z - 1.0), IMG.lift, "LIFT VFX")

do -- stats screen (built at 0.8, then ScaleTo 0.9 => 0.72)
	local pos = Vector3.new(C.X - 2.4, 2.3, C.Z - 3.1)
	local m = group("Stats", at(pos), { Float = true, FaceCam = true, Floating = true })
	piece("StatsBezel", m, at(pos), 0.8, glass)
	piece("StatsNeon", m, at(pos), 0.8, neon(RED))
	local scr = new("Part", { Name = "Screen", Size = Vector3.new(1.98, 2.9, 0.02), CFrame = at(pos) * CFrame.new(0, 0, -0.09), Anchored = true,
		CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Color = GLASS, Material = Enum.Material.SmoothPlastic }, m)
	local g = new("SurfaceGui", { Name = "StatsGui", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(300, 440),
		LightInfluence = 0, Brightness = 1.1, MaxDistance = 90 }, scr)
	local bg = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#0B0F18") }, g)
	corner(bg, 0.04)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#1B2440"), Color3.fromHex("#0A0D15")) }, bg)
	new("TextLabel", { Name = "Title", Position = UDim2.new(0, 0, 0, 26), Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, Text = "STATS", FontFace = FH,
		TextSize = 50, TextColor3 = WHITE }, bg)
	new("Frame", { Name = "Rule", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 90), Size = UDim2.new(0.7, 0, 0, 3), BackgroundColor3 = RED, BorderSizePixel = 0 }, bg)
	for i, l in ipairs({ { "+100%", "EXP", GOLD }, { "2X", "COINS", GOLD }, { "CUSTOM", "LIFT VFX", RED } }) do
		local y = 118 + (i - 1) * 100
		new("TextLabel", { Position = UDim2.new(0, 0, 0, y), Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Text = l[1], FontFace = Theme.Fonts.Number,
			TextSize = 42, TextColor3 = l[3] }, bg)
		new("TextLabel", { Position = UDim2.new(0, 0, 0, y + 44), Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Text = l[2], FontFace = FT,
			TextSize = 30, TextColor3 = WHITE }, bg)
	end
	m:ScaleTo(0.9)
	m:PivotTo(at(pos))
end

do -- BUY pad (BuyNeonBase dropped: it read as a second, offset frame)
	local pos = Vector3.new(C.X + 2.0, 0.43, C.Z - 3.4)
	local buyPad = group("BuyPad", at(pos))
	local body = piece("BuyBody", buyPad, at(pos), 1, glass); body.CanCollide = true
	piece("BuyNeon", buyPad, at(pos), 1, neon(GREEN))
	body.CanQuery = true -- measure the slope with two rays (front low ~1.07, back high ~1.39)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = { body }
	local yF = workspace:Raycast(pos + Vector3.new(0, 5, -0.55), Vector3.new(0, -10, 0), rp).Position.Y
	local yB = workspace:Raycast(pos + Vector3.new(0, 5, 0.55), Vector3.new(0, -10, 0), rp).Position.Y
	body.CanQuery = false
	local ang = math.atan2(yB - yF, 1.1)
	local mid = Vector3.new(pos.X, (yF + yB) / 2 + 0.015, pos.Z)
	-- the Top-face gui reads upright for the hall with the part turned +90 about its up
	local scr = new("Part", { Name = "BuyScreen", Size = Vector3.new(1.35, 0.02, 2.3), CFrame = CFrame.new(mid) * CFrame.Angles(-ang, 0, 0) * CFrame.Angles(0, math.rad(90), 0),
		Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Color = GLASS, Material = Enum.Material.SmoothPlastic }, buyPad)
	local g = new("SurfaceGui", { Name = "BuyGui", Face = Enum.NormalId.Top, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(460, 270),
		LightInfluence = 0, Brightness = 1.2, MaxDistance = 80 }, scr)
	local bg = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#08110C") }, g)
	corner(bg, 0.08)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#123321"), Color3.fromHex("#060A08")) }, bg)
	local big = new("TextLabel", { Name = "Big", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "BUY\n799 \u{E002}", FontFace = FH, TextSize = 92,
		LineHeight = 0.9, TextColor3 = WHITE }, bg)
	big:SetAttribute("OnText", "BUY\n799 \u{E002}")
	new("UIStroke", { Thickness = 3, Color = Color3.fromHex("#0B7A35") }, big)
	local a = new("Attachment", { Name = "PromptAt", Position = Vector3.new(0, 1.2, 0) }, scr)
	new("ProximityPrompt", { Name = "BuyPrompt", ActionText = "Buy", ObjectText = "North Star", KeyboardKeyCode = Enum.KeyCode.E, MaxActivationDistance = 9,
		HoldDuration = 0, RequiresLineOfSight = false }, a)
end

local swirlAt = {}
for i, sx in ipairs({ -1, 1 }) do
	local pos = Vector3.new(C.X + 1.75 * sx, 5.55, C.Z + 2.6)
	local cf = at(pos, 15 * sx)
	local m = group(sx < 0 and "SwirlR" or "SwirlL", cf, { Spin = 0.5 * -sx, Floating = true })
	piece("SwirlMid", m, cf, 1, neon(RED, 0.6)):SetAttribute("Lod", true)
	piece("SwirlCore", m, cf, 1, neon(WHITE, 0.35)):SetAttribute("Lod", true)
	local star = piece("SwirlStar", m, cf, 1, { Material = Enum.Material.Neon, Color = GOLD })
	local c0 = new("Attachment", { Name = "Centre", Position = star.CFrame:PointToObjectSpace(pos) }, star)
	swirlAt[i] = c0
	new("ParticleEmitter", { Name = "Disc", Texture = IMG.swirl, Rate = 2.5, Lifetime = NumberRange.new(2.4, 3), Speed = NumberRange.new(0), LockedToPart = true,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 4.6), NumberSequenceKeypoint.new(1, 5.6) }), RotSpeed = NumberRange.new(-35, -20),
		Rotation = NumberRange.new(0, 360), LightEmission = 1, LightInfluence = 0, ZOffset = -0.5,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.55), NumberSequenceKeypoint.new(1, 1) }),
		Color = ColorSequence.new(RED, WHITE) }, c0)
	new("ParticleEmitter", { Name = "Core", Texture = IMG.spark, Rate = 5, Lifetime = NumberRange.new(0.8, 1.2), Speed = NumberRange.new(0), LockedToPart = true,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 2.2) }), LightEmission = 1, LightInfluence = 0,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }), Color = ColorSequence.new(WHITE) }, c0)
	for k = 0, 3 do
		local a = k * math.pi / 2 + 0.4
		local off = Vector3.new(math.cos(a), math.sin(a), 0)
		local a0 = new("Attachment", { Name = "Tip" .. k .. "A", Position = star.CFrame:PointToObjectSpace(cf * (off * 2.25)) }, star)
		local a1 = new("Attachment", { Name = "Tip" .. k .. "B", Position = star.CFrame:PointToObjectSpace(cf * (off * 2.5)) }, star)
		new("Trail", { Attachment0 = a0, Attachment1 = a1, Lifetime = 1.1, LightEmission = 1, FaceCamera = true, MinLength = 0.05,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }),
			Color = ColorSequence.new(WHITE, RED), WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }) }, star)
	end
end
for i, c0 in ipairs(swirlAt) do -- bolts: swirl centre -> deck, flashed by the client (Beam has no TextureOffset: use TextureSpeed)
	local d = new("Attachment", { Name = "BoltDeck" .. i, WorldPosition = Vector3.new(C.X + (i == 1 and -0.9 or 0.9), 0.66, -7.2) }, deck)
	local bm = new("Beam", { Name = "Bolt" .. i, Attachment0 = c0, Attachment1 = d, Texture = IMG.bolt, TextureMode = Enum.TextureMode.Stretch,
		Width0 = 0.6, Width1 = 0.35, Segments = 24, LightEmission = 1, LightInfluence = 0, FaceCamera = true, Enabled = false,
		Color = ColorSequence.new(WHITE, RED), Transparency = NumberSequence.new(0.05) }, deck)
	bm:SetAttribute("Bolt", true)
end

for i, p in ipairs({ Vector3.new(C.X + 3.6, 8.15, C.Z + 1.6), Vector3.new(C.X - 3.8, 8.45, C.Z + 1.4), Vector3.new(C.X - 5.4, 6.95, C.Z) }) do
	local cf = at(p, ({ 30, 45, 75 })[i]) * CFrame.Angles(0, 0, math.rad(i == 2 and -12 or 12))
	local m = group("Shard" .. i, cf, { Float = true, Turn = true, AllowTilt = true, Floating = true })
	piece("Shard", m, cf, 1, neon(RED, 0.15))
end

do -- header
	local pos = Vector3.new(C.X, 11.6, C.Z + 0.2)
	local m = group("Header", at(pos), { Float = true, FaceCam = true, Floating = true })
	local hp = new("Part", { Name = "HeaderPanel", Size = Vector3.new(9, 4.3, 0.05), CFrame = at(pos), Anchored = true, Transparency = 1,
		CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }, m)
	local g = new("SurfaceGui", { Name = "HeaderGui", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(900, 430),
		LightInfluence = 0, Brightness = 1.2, MaxDistance = 160 }, hp)
	local bg = new("Frame", { Name = "Glass", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 70), Size = UDim2.new(0, 760, 0, 350),
		BackgroundColor3 = Color3.fromHex("#0B0F18"), BackgroundTransparency = 0.25 }, g)
	corner(bg, 0.12)
	new("UIStroke", { Thickness = 3, Color = RED, Transparency = 0.1 }, bg)
	local icons = new("Frame", { Name = "Icons", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0, 330, 0, 140), BackgroundTransparency = 1 }, g)
	for j, img in ipairs({ IMG.hero, IMG.lift }) do
		local f = new("ImageLabel", { Position = UDim2.new(0, (j - 1) * 190, 0, 0), Size = UDim2.new(0, 140, 0, 140), Image = img, ScaleType = Enum.ScaleType.Crop,
			BackgroundColor3 = GLASS }, icons)
		corner(f, 0.18)
		new("UIStroke", { Thickness = 4, Color = RED }, f)
	end
	new("TextLabel", { Name = "Plus", Position = UDim2.new(0, 140, 0, 0), Size = UDim2.new(0, 50, 1, 0), BackgroundTransparency = 1, Text = "+", FontFace = FH,
		TextSize = 60, TextColor3 = WHITE }, icons)
	local title = new("TextLabel", { Name = "Title", Position = UDim2.new(0, 0, 0, 82), Size = UDim2.new(1, 0, 0, 110), BackgroundTransparency = 1, Text = "NORTH STAR",
		FontFace = FH, TextSize = 104, TextColor3 = WHITE }, bg)
	new("UIStroke", { Thickness = 4, Color = RED }, title)
	local row = new("Frame", { Name = "Row", Position = UDim2.new(0, 0, 0, 200), Size = UDim2.new(1, 0, 0, 70), BackgroundTransparency = 1 }, bg)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 26) }, row)
	local function pill(name, txt, col)
		local p = new("Frame", { Name = name .. "Pill", Size = UDim2.new(0, 0, 0, 62), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromHex("#151C2C") }, row)
		corner(p, 0.5)
		new("UIStroke", { Thickness = 2, Color = col, Transparency = 0.2 }, p)
		new("UIPadding", { PaddingLeft = UDim.new(0, 24), PaddingRight = UDim.new(0, 24) }, p)
		return new("TextLabel", { Name = name, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = txt,
			FontFace = Theme.Fonts.Number, TextSize = 46, TextColor3 = col }, p)
	end
	pill("Count", "", WHITE) -- live stock, painted by the client from Limited_NorthStar_Left/_Stock
	pill("Price", "799 \u{E002}", GOLD)
	new("TextLabel", { Name = "Ends", Position = UDim2.new(0, 0, 0, 282), Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, Text = "", FontFace = FT,
		TextSize = 40, TextColor3 = Color3.fromHex("#FF6A78") }, bg)
end
-- then: StarterPlayerScripts.StandV6Client = StandV6Client.lua; MapAudit({root = V6}) must be CLEAN
return "ok"
