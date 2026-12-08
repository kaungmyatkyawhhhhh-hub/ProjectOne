-- North Star stand v7 install (Edit, worker north-star, 8 Dec 2026). Gym League LAYOUT match; table in v7/layout_v7.md.
-- Needs: the v7 kit (asset 96833043441668: TriGlass, TriNeon, StepBody, StepNeon, Post, PostNeon) inserted under
-- ServerStorage.NorthStarStandV7Kit, every piece centred on its own bounds. KITROT = the yaw that turns a kit piece's
-- Blender front (-Y) to Roblox -Z (measured once in Studio: see STEP 0 in the Decisions entry).
-- Run the STEPs in order (each is one execute_luau call); MapAudit({root = V6}) must be CLEAN after.
local KITROT = CFrame.Angles(0, math.pi, 0) -- set from STEP 0
local RED, WHITE, GOLD = Color3.fromHex("#FF1F35"), Color3.fromHex("#FFF1F1"), Color3.fromHex("#FFD36A")
local S = { x = 12.9, z = -8.9 }
local BASE_TOP, DECK_TOP = 0.43, 0.65
local gym = workspace.Gym
local V6 = gym.NorthStarStandV6
local st = gym.NorthStarStand
local kit = game.ServerStorage.NorthStarStandV7Kit
local Theme = require(game.ReplicatedStorage.Shared.UI.Theme)
local FH, FN = Theme.Fonts.Heading, Theme.Fonts.Number
local function new(cls, props, parent) local i = Instance.new(cls) for k, v in pairs(props or {}) do i[k] = v end i.Parent = parent return i end
local function centreOf(x) if x:IsA("Model") then local cf = x:GetBoundingBox() return cf.Position end return x.Position end
local function shift(x, d) if x:IsA("Model") then x:PivotTo(x:GetPivot() + d) else x.CFrame = x.CFrame + d end end
local function kitPiece(name, parent, cf, props)
	local p = kit:FindFirstChild(name, true):Clone()
	p.CFrame = cf * KITROT
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	for k, v in pairs(props or {}) do p[k] = v end
	p.Parent = parent
	return p
end
local glass = { Material = Enum.Material.SmoothPlastic, Color = Color3.fromHex("#0A0E17"), Reflectance = 0.1 }
local function neon(c, t) return { Material = Enum.Material.Neon, Color = c, Transparency = t or 0 } end

-- STEP 1: back up + remove what GL doesn't have (BackPanel, shards, the old SurfaceGui header)
local bk = game.ServerStorage:FindFirstChild("NS_v7_Removed") or new("Folder", { Name = "NS_v7_Removed" }, game.ServerStorage)
for _, n in ipairs({ "BackPanel", "Shard1", "Shard2", "Shard3", "Header" }) do
	local o = V6:FindFirstChild(n)
	if o then o.Parent = bk end
end

-- STEP 2: centre the body on the deck (GL: body centred), deck to the back, neon edges at full brightness
local plat = V6.Platform
local deck, deckNeon = plat.Deck, plat.DeckNeon
local dd = Vector3.new(S.x, deck.Position.Y, -7.2) - deck.Position
shift(deck, dd) shift(deckNeon, dd)
local FEET = Vector3.new(S.x, DECK_TOP, -7.4)
local man = st:FindFirstChild("Mannequin")
if man then
	local bcf, bsz = man:GetBoundingBox()
	man:PivotTo(man:GetPivot() + Vector3.new(FEET.X - bcf.Position.X, FEET.Y - (bcf.Position.Y - bsz.Y / 2), FEET.Z - bcf.Position.Z))
end
st.StandZone.Position = Vector3.new(FEET.X, st.StandZone.Position.Y, FEET.Z)
local ring = V6.FeetRing
shift(ring, Vector3.new(FEET.X, 0, FEET.Z) - Vector3.new(centreOf(ring).X, 0, centreOf(ring).Z))
for _, n in ipairs({ "BaseNeon", "BaseNeonLow", "DeckNeon" }) do
	local p = plat:FindFirstChild(n)
	if p then p.Color, p.Transparency = (n == "DeckNeon") and GOLD or RED, 0 p:SetAttribute("NeonOrig", "#FF1F35") end
end
st:SetAttribute("AuraScale", 1.4) -- AuraStandClient -> NorthStarFX.Build(opts.scale): GL-size aura on the stand only

-- STEP 3: A-frame behind the body
local tri = new("Model", { Name = "AFrame" }, V6)
tri:SetAttribute("AuditNote", "GL-style neon A-frame behind the body, stands on the deck")
local triY = DECK_TOP + kit:FindFirstChild("TriGlass", true).Size.Y / 2
local triCF = CFrame.new(S.x, triY, -5.3)
local g = kitPiece("TriGlass", tri, triCF, glass) g.Transparency = 0.2
kitPiece("TriNeon", tri, triCF * CFrame.new(0, 0, -0.08), neon(RED))
tri.WorldPivot = CFrame.new(S.x, DECK_TOP, -5.3)

-- STEP 4: swirls either side of the head, bigger
for _, n in ipairs({ "SwirlL", "SwirlR" }) do
	local m = V6[n]
	local sx = (n == "SwirlL") and 1 or -1 -- SwirlL sits at +X (screen left from the hall)
	m:ScaleTo(1.35)
	m:PivotTo(CFrame.new(S.x + 3.0 * sx, 6.6, -6.4) * CFrame.Angles(0, math.rad(15 * sx), 0))
end

-- STEP 5: boards on posts, angled at the approach point (BoardPlacer)
local BoardPlacer = require(game.ServerStorage.Tools.BoardPlacer)
local P = Vector3.new(S.x, 0.15, -18)
for _, spec in ipairs({ { "BoardHero", 18.2 }, { "BoardLift", 7.6 } }) do
	local m = V6[spec[1]]
	m:SetAttribute("Float", nil) m:SetAttribute("FaceCam", nil) -- GL boards stand still on posts
	m:ScaleTo(1.1)
	local foot = Vector3.new(spec[2], BASE_TOP, -11.0)
	-- the post + its neon strip: new pieces inside the board model, under the board
	local postH = kit:FindFirstChild("Post", true).Size.Y
	local cf, sz = m:GetBoundingBox()
	local boardBottom = postH -- the board sits on top of the post
	-- rebuild the pivot: bottom-centre of the post, facing -Z
	m:PivotTo(CFrame.new(foot + Vector3.new(0, boardBottom + sz.Y / 2, 0)))
	m.WorldPivot = CFrame.new(foot)
	kitPiece("Post", m, CFrame.new(foot + Vector3.new(0, postH / 2, 0.05)), glass)
	kitPiece("PostNeon", m, CFrame.new(foot + Vector3.new(0, postH / 2, -0.14)), neon(RED))
	-- island = a temporary part centred on the approach point, radius = distance to the foot (margin 0)
	local d = (Vector3.new(foot.X, 0, foot.Z) - Vector3.new(P.X, 0, P.Z)).Magnitude
	local isl = new("Part", { Name = "ApproachTarget", Size = Vector3.new(2 * d, 0.2, 2 * d), CFrame = CFrame.new(P), Anchored = true, Transparency = 1 }, workspace)
	local ang = math.deg(math.atan2(foot.Z - P.Z, foot.X - P.X))
	BoardPlacer.place(m, isl, ang, { margin = 0, tiltBack = 0, groundY = BASE_TOP })
	isl:Destroy()
	m:SetAttribute("Island", nil)
end

-- STEP 6: the front step = the new BUY pad (BUY screen on the slope, pack name on the front face, E prompt)
local buy = V6.BuyPad
for _, n in ipairs({ "BuyBody", "BuyNeon", "BuyNeonBase" }) do local o = buy:FindFirstChild(n) if o then o.Parent = bk end end
local SW, SD, HF, HB = 4.8, 2.4, 0.95, 1.35
local stepCF = CFrame.new(S.x, BASE_TOP + kit:FindFirstChild("StepBody", true).Size.Y / 2, -12.0)
local body = kitPiece("StepBody", buy, stepCF, glass) body.CanCollide = true
kitPiece("StepNeon", buy, stepCF, neon(RED))
local ang = math.atan2(HB - HF, SD)
local scr = buy.BuyScreen
scr.Size = Vector3.new(2.1, 0.02, 4.3)
scr.CFrame = CFrame.new(S.x, BASE_TOP + (HF + HB) / 2 + 0.03, -12.0) * CFrame.Angles(-ang, 0, 0) * CFrame.Angles(0, math.rad(90), 0)
local nameScr = new("Part", { Name = "NameScreen", Size = Vector3.new(4.4, 0.62, 0.02), CFrame = CFrame.new(S.x, BASE_TOP + HF * 0.46, -12.0 - SD / 2 - 0.02),
	Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Transparency = 1 }, buy)
local ng = new("SurfaceGui", { Name = "NameGui", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(880, 124),
	LightInfluence = 0, Brightness = 1.3, MaxDistance = 90 }, nameScr)
local nl = new("TextLabel", { Name = "PackName", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "NORTH STAR PACK", FontFace = FH, TextSize = 84,
	TextColor3 = WHITE }, ng)
new("UIStroke", { Thickness = 4, Color = Color3.fromHex("#3A0710") }, nl)

-- STEP 7: stats to the front-right of the step
local stats = V6.Stats
stats:SetAttribute("Float", nil) stats:SetAttribute("FaceCam", nil)
local scf, ssz = stats:GetBoundingBox()
stats:PivotTo(CFrame.new(9.0, BASE_TOP + 0.25 + ssz.Y / 2, -12.3) * CFrame.Angles(0, math.rad(-20), 0))

-- STEP 8: the header = one floating BillboardGui stack (GL), same label names as before (StandV6Client paints them)
local anchor = new("Part", { Name = "HeaderAnchor", Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(S.x, 9.25, -7.4), Anchored = true, Transparency = 1,
	CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false })
local hm = new("Model", { Name = "Header" }, V6)
anchor.Parent = hm
hm:SetAttribute("Floating", true) hm:SetAttribute("AuditNote", "GL-style floating header stack (BillboardGui) over the stand")
local bb = new("BillboardGui", { Name = "HeaderGui", Size = UDim2.fromScale(9.6, 4.0), LightInfluence = 0, Brightness = 1.2, MaxDistance = 160,
	AlwaysOnTop = false, ResetOnSpawn = false, Adornee = anchor }, anchor)
local function stack(name, tiles)
	local f = new("Frame", { Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = (name == "Pack") }, bb)
	local row = new("Frame", { Name = "Tiles", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.42, 0.36), BackgroundTransparency = 1 }, f)
	local n = #tiles
	for i, t in ipairs(tiles) do
		local x = if n == 1 then 0.5 else (i == 1 and 0.2 or 0.8)
		local im = new("ImageLabel", { Name = "Tile" .. i, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(x, 0), Size = UDim2.fromScale(0.36, 0.8),
			Image = t[1], ScaleType = Enum.ScaleType.Crop, BackgroundColor3 = Color3.fromHex("#121826") }, row)
		new("UIAspectRatioConstraint", { AspectRatio = 1 }, im)
		new("UICorner", { CornerRadius = UDim.new(0.12, 0) }, im)
		new("UIStroke", { Thickness = 2, Color = RED }, im)
		local cap = new("TextLabel", { Name = "ItemName", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1.02), Size = UDim2.fromScale(1.5, 0.22),
			BackgroundTransparency = 1, Text = t[2], TextScaled = true, FontFace = FH, TextColor3 = WHITE, ZIndex = 2 }, im)
		new("UIStroke", { Thickness = 1.5, Color = Color3.new(0, 0, 0) }, cap)
	end
	if n == 2 then
		local plus = new("TextLabel", { Name = "Plus", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromScale(0.16, 0.5),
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
	-- GL's stack has no save / end lines: kept (hidden) so StandV6Client still finds them
	new("TextLabel", { Name = "Save", Visible = false, BackgroundTransparency = 1, Text = "" }, f)
	new("TextLabel", { Name = "Ends", Visible = false, BackgroundTransparency = 1, Text = "" }, f)
end
stack("Single", { { "rbxassetid://137712089409151", "North Star" } })
stack("Pack", { { V6.BoardLift:GetAttribute("PackImage") or "rbxassetid://137712089409151", "North Star Gauntlets" }, { "rbxassetid://137712089409151", "North Star" } })
return "ok"
