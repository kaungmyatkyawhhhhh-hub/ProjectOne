-- North Star stand v7 install (Edit, worker north-star, 8 Dec 2026): Gym League LAYOUT + PROPORTIONS at a NEW open spot.
-- Owner: "whys our one not same as gym league", "see how gym league pack area is wide and our one almost has no space".
-- Table: v7/layout_v7.md. Every piece is placed in the stand's LOCAL frame: origin = platform centre on the ground,
-- local -Z = the front (faces the players). Set O / YAW / GROUND for the chosen spot, run the STEPs in order (each one
-- execute_luau call), then MapAudit({root = V6}) until CLEAN.
-- Kit: ServerStorage.NorthStarStandV7Kit (asset 96833043441668: TriGlass, TriNeon, StepBody, StepNeon, Post, PostNeon),
-- each piece centred on its bounds; KITROT turns a piece's Blender front to local -Z (measured in STEP 0).
local O, YAW, GROUND = Vector3.new(-6, 0, -50), 195, 0.15 -- starter hall centre (layout_v7.md, spot A)
local KITROT = CFrame.new() -- measured STEP 0: the kit front is already Roblox -Z
local F = CFrame.new(O.X, GROUND, O.Z) * CFrame.Angles(0, math.rad(YAW), 0)
local function L(x, y, z) return F * CFrame.new(x, y, z) end
local PW, PD = 20, 16 -- platform (GL ~20 x 16)
local DW, DD, DZ = 12, 8, 2.5 -- upper tier, at the back
local BASE_T, DECK_T = 0.28, 0.22
local BASE_TOP, DECK_TOP = BASE_T, BASE_T + DECK_T -- local y
local RED, WHITE, GOLD = Color3.fromHex("#FF1F35"), Color3.fromHex("#FFF1F1"), Color3.fromHex("#FFD36A")
local gym = workspace.Gym
local V6 = gym.NorthStarStandV6
local st = gym.NorthStarStand
local kit = game.ServerStorage:FindFirstChild("NorthStarStandV7Kit")
local Theme = require(game.ReplicatedStorage.Shared.UI.Theme)
local FH, FN = Theme.Fonts.Heading, Theme.Fonts.Number
local glass = { Material = Enum.Material.SmoothPlastic, Color = Color3.fromHex("#0A0E17"), Reflectance = 0.1 }
local function new(cls, props, parent) local i = Instance.new(cls) for k, v in pairs(props or {}) do i[k] = v end i.Parent = parent return i end
local function neon(c, t) return { Material = Enum.Material.Neon, Color = c, Transparency = t or 0 } end
local function kitPiece(name, parent, cf, scale, props)
	local p = kit:FindFirstChild(name, true):Clone()
	p.Size = p.Size * (scale or Vector3.one)
	p.CFrame = cf * KITROT
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	for k, v in pairs(props or {}) do p[k] = v end
	p.Parent = parent
	return p
end
-- resize a part by WORLD-axis factors (sx along the old stand's X, sz along Z; the old stand had yaw 0)
local function stretch(p, sx, sz)
	local cf, s = p.CFrame, p.Size
	local function f(dir) return math.abs(dir.X) * sx + math.abs(dir.Y) + math.abs(dir.Z) * sz end
	p.Size = Vector3.new(s.X * f(cf.RightVector), s.Y * f(cf.UpVector), s.Z * f(cf.LookVector))
end

-- STEP 1: back up + remove what GL doesn't have (BackPanel, shards, the old SurfaceGui header)
local bk = game.ServerStorage:FindFirstChild("NS_v7_Removed") or new("Folder", { Name = "NS_v7_Removed" }, game.ServerStorage)
for _, n in ipairs({ "BackPanel", "Shard1", "Shard2", "Shard3", "Header" }) do
	local o = V6:FindFirstChild(n)
	if o then o.Parent = bk end
end

-- STEP 2: platform: lower tier 20 x 16, upper tier 12 x 8 at the back, neon edges at full brightness
local plat = V6.Platform
local base, deck = plat.Base, plat.Deck
local oc = base.Position
local bsx, bsz = PW / base.Size.X, PD / base.Size.Z -- (Base is axis-aligned: check STEP 0)
local dsx, dsz = DW / deck.Size.X, DD / deck.Size.Z
local doc = deck.Position
local YR = F - F.Position
for _, n in ipairs({ "Base", "BaseNeon", "BaseNeonLow" }) do
	local p = plat:FindFirstChild(n)
	if p then
		stretch(p, bsx, bsz) -- (before the turn: stretch() reads the old, yaw-0 axes)
		local off, rot = p.Position - oc, p.CFrame - p.Position
		p.CFrame = L(off.X * bsx, (oc.Y - GROUND) + off.Y, off.Z * bsz) * rot
	end
end
for _, n in ipairs({ "Deck", "DeckNeon" }) do
	local p = plat:FindFirstChild(n)
	if p then
		stretch(p, dsx, dsz)
		local off, rot = p.Position - doc, p.CFrame - p.Position
		p.CFrame = L(off.X * dsx, BASE_TOP + DECK_T / 2 + off.Y, DZ + off.Z * dsz) * rot
	end
end
for _, n in ipairs({ "BaseNeon", "BaseNeonLow", "DeckNeon" }) do
	local p = plat:FindFirstChild(n)
	if p then p.Color, p.Transparency = (n == "DeckNeon") and GOLD or RED, 0 p:SetAttribute("NeonOrig", "#FF1F35") end
end
plat.WorldPivot = L(0, 0, 0)

-- STEP 3: the body, its zone and ring on the upper tier; the aura at Gym League size (stand only)
local FEET = L(0, DECK_TOP, 2.0)
local man = st:FindFirstChild("Mannequin")
if man then
	local bcf, bsz = man:GetBoundingBox()
	local up = man:GetPivot().Y - (bcf.Position.Y - bsz.Y / 2) -- pivot height above the feet
	man:PivotTo(FEET * CFrame.new(0, up, 0)) -- facing local -Z (the old stand faced world -Z with yaw 0)
end
st.StandZone.CFrame = FEET * CFrame.new(0, st.StandZone.Size.Y / 2 - 0.05, 0)
local ring = V6.FeetRing
ring:ScaleTo(1.3)
ring:PivotTo(FEET * CFrame.new(0, 0.1, 0))
st:SetAttribute("AuraScale", 1.4)

-- STEP 4: the A-frame behind the body
local tri = V6:FindFirstChild("AFrame") or new("Model", { Name = "AFrame" }, V6)
tri:ClearAllChildren()
local TS = Vector3.new(1.35, 1.35, 1)
local triH = kit:FindFirstChild("TriGlass", true).Size.Y * 1.35 -- (Y = up after KITROT: check STEP 0)
local triCF = L(0, DECK_TOP + triH / 2, DZ + DD / 2 - 1.6)
local g = kitPiece("TriGlass", tri, triCF, TS, glass) g.Transparency = 0.2
kitPiece("TriNeon", tri, triCF * CFrame.new(0, 0, -0.1), TS, neon(RED))
tri.WorldPivot = L(0, DECK_TOP, DZ + DD / 2 - 1.6)

-- STEP 5: the two big swirls either side of the head
for _, n in ipairs({ "SwirlL", "SwirlR" }) do
	local m = V6[n]
	local sx = (n == "SwirlL") and 1 or -1
	local s = m:GetScale()
	m:ScaleTo(1.6)
	m:PivotTo(L(4.2 * sx, 7.6, 3.0) * CFrame.Angles(0, math.rad(15 * sx), 0))
end

-- STEP 6: the boards on posts at the front corners, angled at the approach point (BoardPlacer)
local BoardPlacer = require(game.ServerStorage.Tools.BoardPlacer)
local P = L(0, 0, -16).Position
local POST_H = 3.2
for _, spec in ipairs({ { "BoardHero", 7.2 }, { "BoardLift", -7.2 } }) do
	local m = V6[spec[1]]
	for _, c in ipairs(m:GetChildren()) do if c.Name == "Post" or c.Name == "PostNeon" then c:Destroy() end end
	m:SetAttribute("Float", nil) m:SetAttribute("FaceCam", nil)
	m:ScaleTo(1.4)
	local foot = L(spec[2], BASE_TOP, -4.0)
	local _, sz = m:GetBoundingBox()
	m:PivotTo(foot * CFrame.new(0, POST_H + sz.Y / 2, 0))
	m.WorldPivot = foot
	local post = kit:FindFirstChild("Post", true)
	local k = POST_H / post.Size.Y -- (Y = up after KITROT)
	kitPiece("Post", m, foot * CFrame.new(0, POST_H / 2, 0.08), Vector3.new(1.2, k, 1.2), glass)
	kitPiece("PostNeon", m, foot * CFrame.new(0, POST_H / 2, -0.15), Vector3.new(1, k, 1), neon(RED))
	local d = (Vector3.new(foot.X, 0, foot.Z) - Vector3.new(P.X, 0, P.Z)).Magnitude
	local isl = new("Part", { Name = "ApproachTarget", Size = Vector3.new(2 * d, 0.2, 2 * d), CFrame = CFrame.new(P), Anchored = true, Transparency = 1 }, workspace)
	local ang = math.deg(math.atan2(foot.Z - P.Z, foot.X - P.X))
	BoardPlacer.place(m, isl, ang, { margin = 0, tiltBack = 0, groundY = foot.Y })
	isl:Destroy()
	m:SetAttribute("Island", nil)
end

-- STEP 7: the front step = the BUY pad (BUY screen on the slope, the pack name on its front face, E prompt)
local buy = V6.BuyPad
for _, n in ipairs({ "BuyBody", "BuyNeon", "BuyNeonBase", "StepBody", "StepNeon", "NameScreen" }) do local o = buy:FindFirstChild(n) if o then o.Parent = (n:sub(1, 3) == "Buy") and bk or nil end end
local SS = 1.25
local SW, SD, HF, HB = 4.8 * SS, 2.4 * SS, 0.95 * SS, 1.35 * SS
local SZ = -5.6
local stepCF = L(0, BASE_TOP + HB / 2, SZ) -- the piece is centred on its bounds (height = HB)
local body = kitPiece("StepBody", buy, stepCF, Vector3.one * SS, glass) body.CanCollide = true
kitPiece("StepNeon", buy, stepCF, Vector3.one * SS, neon(RED))
local ang = math.atan2(HB - HF, SD)
local scr = buy.BuyScreen
scr.Size = Vector3.new(SD - 0.35, 0.02, SW - 0.45)
scr.CFrame = L(0, BASE_TOP + (HF + HB) / 2 + 0.03, SZ) * CFrame.Angles(-ang, 0, 0) * CFrame.Angles(0, math.rad(90), 0)
local nameScr = new("Part", { Name = "NameScreen", Size = Vector3.new(SW - 0.4, HF * 0.62, 0.02), CFrame = L(0, BASE_TOP + HF * 0.46, SZ - SD / 2 - 0.03),
	Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Transparency = 1 }, buy)
local ng = new("SurfaceGui", { Name = "NameGui", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(880, 124),
	LightInfluence = 0, Brightness = 1.3, MaxDistance = 90 }, nameScr)
local nl = new("TextLabel", { Name = "PackName", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "NORTH STAR PACK", FontFace = FH, TextSize = 84,
	TextColor3 = WHITE }, ng)
nl:SetAttribute("NoFancy", true)
new("UIStroke", { Thickness = 4, Color = Color3.fromHex("#3A0710") }, nl)
buy.WorldPivot = L(0, BASE_TOP, SZ)

-- STEP 8: stats front-right of the step (screen right = local -X), angled a little toward the centre
local stats = V6.Stats
stats:SetAttribute("Float", nil) stats:SetAttribute("FaceCam", nil)
stats:ScaleTo(stats:GetScale() * 1.2)
local _, ssz = stats:GetBoundingBox()
stats:PivotTo(L(-4.8, BASE_TOP + 0.3 + ssz.Y / 2, -6.0) * CFrame.Angles(0, math.rad(-18), 0))

-- STEP 9: the header = one floating BillboardGui stack (GL), same label names (StandV6Client paints them)
local old = V6:FindFirstChild("Header") if old then old.Parent = bk end
local hm = new("Model", { Name = "Header" }, V6)
hm:SetAttribute("Floating", true) hm:SetAttribute("AuditNote", "GL-style floating header stack (BillboardGui) over the stand")
local anchor = new("Part", { Name = "HeaderAnchor", Size = Vector3.new(0.2, 0.2, 0.2), CFrame = L(0, 11.8, 2.0), Anchored = true, Transparency = 1,
	CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }, hm)
local bb = new("BillboardGui", { Name = "HeaderGui", Size = UDim2.fromScale(13, 5.2), LightInfluence = 0, Brightness = 1.2, MaxDistance = 180,
	AlwaysOnTop = false, ResetOnSpawn = false, Adornee = anchor }, anchor)
local function stack(name, tiles)
	local f = new("Frame", { Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = (name == "Pack") }, bb)
	local row = new("Frame", { Name = "Tiles", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.36, 0.36), BackgroundTransparency = 1 }, f)
	local n = #tiles
	for i, t in ipairs(tiles) do
		local x = if n == 1 then 0.5 else (i == 1 and 0.22 or 0.78)
		local im = new("ImageLabel", { Name = "Tile" .. i, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(x, 0), Size = UDim2.fromScale(0.4, 0.78),
			Image = t[1], ScaleType = Enum.ScaleType.Crop, BackgroundColor3 = Color3.fromHex("#121826") }, row)
		new("UIAspectRatioConstraint", { AspectRatio = 1 }, im)
		new("UICorner", { CornerRadius = UDim.new(0.12, 0) }, im)
		new("UIStroke", { Thickness = 2, Color = RED }, im)
		local cap = new("TextLabel", { Name = "ItemName", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1.02), Size = UDim2.fromScale(1.6, 0.24),
			BackgroundTransparency = 1, Text = t[2], TextScaled = true, FontFace = FH, TextColor3 = WHITE, ZIndex = 2 }, im)
		new("UIStroke", { Thickness = 1.5, Color = Color3.new(0, 0, 0) }, cap)
	end
	if n == 2 then
		local plus = new("TextLabel", { Name = "Plus", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromScale(0.18, 0.55),
			BackgroundTransparency = 1, Text = "+", TextScaled = true, FontFace = FH, TextColor3 = RED }, row)
		new("UIStroke", { Thickness = 2, Color = Color3.fromHex("#14060A") }, plus)
	end
	local title = new("TextLabel", { Name = "Title", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.37), Size = UDim2.fromScale(1, 0.25),
		BackgroundTransparency = 1, Text = (name == "Pack") and "NORTH STAR PACK" or "NORTH STAR", TextScaled = true, FontFace = FH, TextColor3 = WHITE }, f)
	new("UIStroke", { Thickness = 3, Color = Color3.fromHex("#3A0710") }, title)
	local count = new("TextLabel", { Name = "Count", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.63), Size = UDim2.fromScale(0.5, 0.14),
		BackgroundTransparency = 1, Text = "", TextScaled = true, FontFace = FN, TextColor3 = WHITE }, f)
	new("UIStroke", { Thickness = 2, Color = Color3.new(0, 0, 0) }, count)
	local price = new("TextLabel", { Name = "Price", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.78), Size = UDim2.fromScale(0.5, 0.19),
		BackgroundTransparency = 1, Text = (name == "Pack") and "1,299 \u{E002}" or "799 \u{E002}", TextScaled = true, FontFace = FN, TextColor3 = GOLD }, f)
	new("UIStroke", { Thickness = 2, Color = Color3.new(0, 0, 0) }, price)
	new("TextLabel", { Name = "Save", Visible = false, BackgroundTransparency = 1, Text = "" }, f) -- GL has no save / end lines; kept hidden for the client
	new("TextLabel", { Name = "Ends", Visible = false, BackgroundTransparency = 1, Text = "" }, f)
end
stack("Single", { { "rbxassetid://137712089409151", "North Star" } })
stack("Pack", { { V6.BoardLift:GetAttribute("PackImage") or "rbxassetid://137712089409151", "North Star Gauntlets" }, { "rbxassetid://137712089409151", "North Star" } })
return "ok"
