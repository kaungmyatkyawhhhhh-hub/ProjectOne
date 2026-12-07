-- North Star stand v5 install (Edit, 7 Dec 2026, worker north-star). Owner bar = Gym League's limited stand (set 2).
-- Needs ServerStorage.NorthStarStandV5 (asset 137196785060819, v5/build_v5.py) and ServerStorage.NorthStarVFXV5
-- (asset 107665055915912, v5/build_vfx.py), PackageLinks removed. Imported pieces face local -Z (front) and share one
-- import origin per model; every piece is placed as Pivot * (origin -> part), Pivot.LookVector = the piece's front.
-- Builds workspace.Gym.NorthStarStandV5 (a sibling of the stand: its BUY prompt must not be the first prompt
-- AuraStandClient finds in the stand). Idempotent: run again after a fix.
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local st = workspace.Gym.NorthStarStand
local SRC, VFX = SS.NorthStarStandV5, SS.NorthStarVFXV5
local Kit = require(RS.Shared.UI.Kit)
local out = {}
local HEX = { navy = "#14203A", gold = "#FFC83D", red = "#C8102E", neonred = "#FF3B3B", neon = "#FFD86A", green = "#39FF6A",
	ever = "#2BD45A", white = "#FFF6DC", snow = "#F4FBFF" }
local function col(h) return Color3.fromHex(HEX[h] or h) end

-- layout table v5 (README): dais centre, stand lift, pieces
local FLOOR = 0.15
local LIFT = 0.42 -- dais top above the floor
local DAIS = Vector3.new(10.9, FLOOR, -8.2)
local C = Vector3.new(10.6, 0, -7.2) -- plinth / mannequin axis
local FRONT = Vector3.new(0, 0, -1) -- into the hall

local old = workspace.Gym:FindFirstChild("NorthStarStandV5")
if old then old:Destroy() end
local root = Instance.new("Model")
root.Name = "NorthStarStandV5"
root:SetAttribute("LimitedKey", "NorthStar")
root:SetAttribute("AuditNote", "7 Dec v5: boards, swirls, shards and the ring are client-animated (StandV5Client): the boards turn by yaw to the camera and bob, swirls spin, shards bob. Placed upright here; Floating on purpose.")

local function originOf(model: Model, refName: string, refLocal: Vector3): CFrame
	local ref = model:FindFirstChild(refName, true)
	return ref.CFrame * CFrame.new(-refLocal)
end
local O_STAND = originOf(SRC, "DaisBody", Vector3.new(0, 0.15, 0))
local O_VFX = originOf(VFX, "SwirlCore", Vector3.zero)

-- clone pieces of `src` (names) into a new Model at `pivot` (LookVector = front), scaled by `s`
local function place(src: Model, origin: CFrame, names, pivot: CFrame, s: number, name: string, paint)
	local m = Instance.new("Model")
	m.Name = name
	for _, n in ipairs(names) do
		local p = src:FindFirstChild(n, true)
		assert(p, "missing " .. n)
		local c = p:Clone()
		local rel = origin:ToObjectSpace(p.CFrame)
		c.Size = p.Size * s
		c.CFrame = pivot * CFrame.new(rel.Position * s) * rel.Rotation
		c.Anchored, c.CanCollide, c.CanTouch, c.CastShadow = true, false, false, false
		c.CanQuery = false
		c.Material = Enum.Material.SmoothPlastic
		local pt = paint[n]
		if pt then
			c.Color = col(pt[1])
			if pt[2] then c.Material = Enum.Material.Neon end
			if pt[3] then c.Transparency = pt[3] end
		end
		c.Parent = m
	end
	m.WorldPivot = pivot
	m.Parent = root
	return m
end
local function face(pos: Vector3, dir: Vector3) return CFrame.lookAt(pos, pos + dir) end

-- 1. lift the stand onto the dais (plinth, sign, mannequin), once
if not st:GetAttribute("OnDaisV5") then
	for _, n in ipairs({ "Plinth", "NorthStarSign", "Mannequin" }) do
		local m = st:FindFirstChild(n)
		if m then m:PivotTo(m:GetPivot() + Vector3.new(0, LIFT, 0)) end
	end
	st:SetAttribute("OnDaisV5", true)
end
local see = st:FindFirstChild("SeePrompt", true)
if see then see.Enabled = false end -- (the BUY pad's prompt replaces "See it": interactables 6+ studs apart)

-- 2. dais (collides: players walk on it)
local dais = place(SRC, O_STAND, { "DaisBody", "DaisRim", "DaisTop", "DaisNeon", "DaisCaps" }, face(DAIS, FRONT), 1, "Dais", {
	DaisBody = { "navy" }, DaisRim = { "gold" }, DaisTop = { "navy" }, DaisNeon = { "neon", true }, DaisCaps = { "red" } })
for _, p in ipairs(dais:GetChildren()) do if p.Name ~= "DaisNeon" then p.CanCollide, p.CanQuery = true, true end end

-- 3. BUY pad: tilted screen in a green glow frame, "BUY 799", NORTH STAR on its front, E "Buy"
local buyPos = Vector3.new(C.X, FLOOR + LIFT, -11.3)
local buy = place(SRC, O_STAND, { "BuyBody", "BuyGlow", "BuyScreen", "BuyStar" }, face(buyPos, FRONT), 1, "BuyPad", {
	BuyBody = { "navy" }, BuyGlow = { "green", true }, BuyScreen = { "#0E1626" }, BuyStar = { "gold" } })
for _, p in ipairs(buy:GetChildren()) do p.Name = "BuyPad_" .. p.Name end
buy.BuyPad_BuyBody.CanCollide, buy.BuyPad_BuyBody.CanQuery = true, true
do
	local scr = buy.BuyPad_BuyScreen
	-- the slanted screen's top face: its normal is the slope normal; a SurfaceGui on Top
	local g = Instance.new("SurfaceGui")
	g.Name, g.Face, g.PixelsPerStud, g.LightInfluence, g.Brightness = "BuyGui", Enum.NormalId.Top, 100, 0, 1.6
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.Parent = scr
	local big = Kit.Title({ Name = "Big", Text = "BUY 799 \u{E002}", TextSize = 64, TextColor3 = Color3.new(1, 1, 1),
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = g })
	big.Text = "BUY 799 \u{E002}"
	big:SetAttribute("OnText", "BUY 799 \u{E002}")
	big.TextScaled = true
	local pad = Instance.new("UIPadding") pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = UDim.new(0.08, 0), UDim.new(0.08, 0), UDim.new(0.14, 0), UDim.new(0.14, 0) pad.Parent = g
	local sk = Instance.new("UIStroke") sk.Thickness, sk.Color = 5, Color3.fromHex("#0B2A14") sk.Parent = big
	-- body front: NORTH STAR in white
	local body = buy.BuyPad_BuyBody
	local f = Instance.new("SurfaceGui")
	f.Name, f.Face, f.PixelsPerStud, f.LightInfluence, f.Brightness = "NameGui", Enum.NormalId.Front, 100, 0, 1.4
	f.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	f.Parent = body
	local nm = Kit.Title({ Name = "Name", Text = "NORTH STAR", TextSize = 40, TextColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1,
		Size = UDim2.new(0.8, 0, 0.32, 0), Position = UDim2.fromScale(0.5, 0.62), AnchorPoint = Vector2.new(0.5, 0.5), Parent = f })
	nm.TextScaled = true
	local sk2 = Instance.new("UIStroke") sk2.Thickness, sk2.Color = 4, Color3.fromHex("#0B1020") sk2.Parent = nm
	-- E prompt
	local a = Instance.new("Attachment") a.Name = "PromptAt" a.Position = Vector3.new(0, 0.9, 0) a.Parent = body
	local pr = Instance.new("ProximityPrompt")
	pr.Name, pr.ActionText, pr.ObjectText, pr.KeyboardKeyCode = "BuyPrompt", "Buy", "North Star", Enum.KeyCode.E
	pr.MaxActivationDistance, pr.HoldDuration, pr.RequiresLineOfSight = 9, 0, false
	pr.Parent = a
end

-- 4. three floating boards (client: yaw to camera + bob); one look: gold neon frame, red neon line, Christmas edge
local BOARD = { "FrameOuter", "FrameRed", "FrameRbRed", "FrameRbGold", "FrameRbGreen", "FrameRbWhite", "BoardScreen" }
local BPAINT = { FrameOuter = { "neon", true }, FrameRed = { "neonred", true }, FrameRbRed = { "neonred", true }, FrameRbGold = { "neon", true },
	FrameRbGreen = { "green", true }, FrameRbWhite = { "white", true }, BoardScreen = { "#0B1226" } }
local function board(name, pos, s, phase)
	local b = place(VFX, O_VFX, BOARD, face(pos, FRONT), s, name, BPAINT)
	b:SetAttribute("FaceCam", true)
	b:SetAttribute("BobAmp", 0.4)
	b:SetAttribute("BobPeriod", 3)
	b:SetAttribute("BobPhase", phase)
	b:SetAttribute("Floating", true)
	local g = Instance.new("SurfaceGui")
	g.Name, g.Face, g.LightInfluence, g.Brightness = "ArtGui", Enum.NormalId.Front, 0, 1.25
	g.SizingMode, g.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, 120
	g.Parent = b.BoardScreen
	return b, g
end
local bl, gl = board("BoardAura", Vector3.new(7.4, 6.6, -9.0), 1, 0)
local art = Instance.new("ImageLabel")
art.Name, art.Image, art.Size, art.BackgroundTransparency, art.ScaleType = "Art", "rbxassetid://85878618078587", UDim2.fromScale(1, 1), 1, Enum.ScaleType.Crop
art:SetAttribute("HasOwnFrame", true)
art.Parent = gl
local br, gr = board("BoardLiftFX", Vector3.new(14.2, 6.8, -8.8), 1, 2.1)
local art2 = art:Clone() art2.Name = "Art" art2.Image = "" art2.Parent = gr -- (the North Star lift-kit still: set after the Play capture)
local title = Kit.Title({ Name = "Caption", Text = "CUSTOM LIFT VFX", TextSize = 40, TextColor3 = Color3.fromHex("#FFD45A"), BackgroundTransparency = 1,
	Size = UDim2.new(0.92, 0, 0.16, 0), Position = UDim2.fromScale(0.5, 0.9), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3, Parent = gr })
title.TextScaled = true
local s3 = Instance.new("UIStroke") s3.Thickness, s3.Color = 5, Color3.fromHex("#0B1020") s3.Parent = title
local bb, gb = board("BoardBoost", Vector3.new(15.5, 2.75, -11.4), 0.78, 4.2)
do
	local lines = { { "NORTH STAR", "#FFD45A", 0.2, 0.22 }, { "CUSTOM LIFT VFX", "#FFFFFF", 0.43, 0.15 }, { "+100% EXP", "#7CFF8A", 0.62, 0.17 },
		{ "2X COINS", "#FFD45A", 0.82, 0.17 } }
	for i, l in ipairs(lines) do
		local t = Kit.Title({ Name = "Line" .. i, Text = l[1], TextSize = 40, TextColor3 = Color3.fromHex(l[2]), BackgroundTransparency = 1,
			Size = UDim2.new(0.9, 0, l[4], 0), Position = UDim2.fromScale(0.5, l[3]), AnchorPoint = Vector2.new(0.5, 0.5), Parent = gb })
		t.TextScaled = true
		local k = Instance.new("UIStroke") k.Thickness, k.Color = 5, Color3.fromHex("#0B1020") k.Parent = t
	end
end

-- 5. two star-portal swirls behind the mannequin (gold + red), spinning
local SW = { "SwirlArms", "SwirlCore" }
local swA = place(VFX, O_VFX, SW, face(Vector3.new(8.3, 5.6, -6.1), Vector3.new(0.34, 0, -1).Unit), 1, "SwirlGold",
	{ SwirlArms = { "neon", true, 0.15 }, SwirlCore = { "white", true } })
swA:SetAttribute("Spin", 1.6) swA:SetAttribute("Floating", true)
local swB = place(VFX, O_VFX, SW, face(Vector3.new(12.9, 5.6, -6.1), Vector3.new(-0.34, 0, -1).Unit), 1, "SwirlRed",
	{ SwirlArms = { "neonred", true, 0.15 }, SwirlCore = { "white", true } })
swB:SetAttribute("Spin", -1.6) swB:SetAttribute("Floating", true)

-- 6. glowing ring hovering over the plinth top, around the feet (pulses)
local top = st.Plinth.TopDisc
local ringY = top.Position.Y + top.Size.Y / 2 + 0.62
local ring = place(VFX, O_VFX, { "RingBand", "RingStars" }, face(Vector3.new(C.X, ringY, C.Z), FRONT), 0.85, "FeetRing",
	{ RingBand = { "neon", true, 0.1 }, RingStars = { "gold", true } })
ring:SetAttribute("Pulse", true) ring:SetAttribute("Floating", true)

-- 7. crystal shards floating above (bob + turn)
local SH = { "ShardGold", "ShardLight" }
for i, p in ipairs({ Vector3.new(7.9, 10.2, -8.0), Vector3.new(13.3, 10.6, -8.0), Vector3.new(10.6, 10.9, -9.4) }) do
	local sh = place(VFX, O_VFX, SH, face(p, FRONT), if i == 3 then 0.6 else 0.75, "Shard" .. i,
		{ ShardGold = { "neon", true }, ShardLight = { "white", true } })
	sh:SetAttribute("Bob", true) sh:SetAttribute("BobAmp", 0.3) sh:SetAttribute("BobPeriod", 2.6) sh:SetAttribute("BobPhase", i * 1.9)
	sh:SetAttribute("Floating", true)
end

-- 8. anchors: spark centre (feet), bolt base (dais top), header
local function anchor(name, pos)
	local a = Instance.new("Part")
	a.Name, a.Anchored, a.CanCollide, a.CanQuery, a.CanTouch, a.Transparency, a.Size = name, true, false, false, false, 1, Vector3.new(0.2, 0.2, 0.2)
	a.Position = pos
	a.Parent = root
	return a
end
anchor("Centre", Vector3.new(C.X, top.Position.Y + top.Size.Y / 2, C.Z))
anchor("BoltBase", Vector3.new(C.X, FLOOR + LIFT, C.Z))

-- 9. client templates (bolt, spark) in GymAssets
local ga = RS.GymAssets
local tf = ga:FindFirstChild("StandV5FX") or Instance.new("Folder")
tf.Name = "StandV5FX"
tf:ClearAllChildren()
tf.Parent = ga
local bolt = place(VFX, O_VFX, { "BoltEdge", "BoltCore" }, CFrame.new(), 1, "Bolt", { BoltEdge = { "neon", true }, BoltCore = { "white", true } })
bolt.Parent = tf
local spark = place(VFX, O_VFX, { "Spark" }, CFrame.new(), 1, "Spark", { Spark = { "white", true } })
spark.Parent = tf

root.Parent = workspace.Gym
local cf, sz = root:GetBoundingBox()
table.insert(out, string.format("v5 box (%.1f,%.1f,%.1f) size (%.1f,%.1f,%.1f)", cf.X, cf.Y, cf.Z, sz.X, sz.Y, sz.Z))
local n = 0 for _, d in ipairs(root:GetDescendants()) do if d:IsA("BasePart") then n += 1 end end
table.insert(out, "parts " .. n)
return table.concat(out, "\n")

-- ===== Live tweaks after the script (7 Dec 2026, Studio v3046), kept here as the record =====
-- Boards: BoardAura scale 0.85 at (6.8, 6.5, -10.6), Art = rbxassetid://117428601411252 (card art, not OrbIcon);
--   BoardLiftFX scale 0.85 at (14.4, 6.5, -10.6), Art = rbxassetid://106147577736282 (lift-kit still);
--   BoardBoost scale 0.78*0.9 at (15.0, 2.75, -11.8). All TextLabels TextScaled (Depth copies too).
-- Swirls x1.3: SwirlGold (8.1, 6.4, -5.7) dir (0.3,0,-1); SwirlRed (13.1, 6.4, -5.7) dir (-0.3,0,-1). Shards at
--   (7.6,10.6,-8.4), (13.6,10.9,-8.4), (16.2,9.4,-9.6).
-- BUY: BuyStar removed; BuyPad_BuyFace (1.86x0.98x0.02, invisible) on the slope, n=(0,1.4,-0.5).Unit, carries BuyGui
--   "BUY\n799 \u{E002}" (OnText). NameGui labels Position (0.5,0.69) Size (0.86,0.27).
-- Header: Model "Header" (FaceCam, BobAmp 0.1, BobPeriod 3.4) -> HeaderPanel 13x1.9x0.05 at (12.1, 14.85, -8.5)
--   (+1.5 X so the ceiling duct doesn't hide the price), SurfaceGui HeaderGui PPS 50: IconAura + "+" + IconKit
--   (106147577736282) + "NORTH STAR" + live Count + "799".
-- NorthStarSign scaled 0.85 (base kept at y 0.57, x/z kept: its pivot is far off at (29,_,-59), so re-centre after
--   ScaleTo) so its top (13.1) clears the wall garland (bottom 13.23). MapAudit then clean for the stand.
-- FeetRing AuditNote: hollow ring around the feet, bbox-only overlap with the legs.
-- NorthStarStand + NorthStarStandV5 ModelStreamingMode = Persistent (StandV5Client WaitForChild).
