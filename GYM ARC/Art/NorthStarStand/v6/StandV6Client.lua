-- StandV6Client (StarterPlayerScripts, 7 Dec 2026, worker north-star): the North Star stand v6, client only.
-- Owner: "all of them should float the same not like individually and also slower pace like a chill pace",
-- "our one look old-roblox style and not modern" (Gym League: one neon colour on dark glass, soft wispy VFX).
-- Runtime animation of meshes placed in Edit (workspace.Gym.NorthStarStandV6, vault GYM ARC/Art/NorthStarStand/v6):
--   * ONE shared bob clock for every Float piece (boards, stats, header, shards): period 4.6 s, 0.3 studs, sine.
--     FaceCam pieces also turn to the camera by YAW only (smoothed, never tilting).
--   * Spin pieces (the two swirl portals) turn slowly on their facing axis; their particle discs + arm-tip trails ride along.
--   * Wispy lightning = Beams (bolt texture) from a swirl to the deck now and then (never with Reduced Motion).
--   * LOD: past 60 studs the swirl meshes, trails and emitters switch off (the stand stays); past 120 nothing runs.
--   * The BUY prompt = the Store's buy (PlayerAction LimitedBuy); the header shows the LIVE stock + the REAL end time.
--   * The shown body (YouMannequin from AuraStandClient, or the Mannequin) does a double-biceps flex every ~5 s with the
--     North Star lift kit (LiftFX.Preview quiet). Joints are AnimationConstraint on the avatar copy (Motor6D on R6 rigs).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- (founder: no "Infinite yield" warnings) wait with timeouts and exit quietly if the stand isn't in this place / stream
local gym = workspace:WaitForChild("Gym", 30)
local stand = gym and gym:WaitForChild("NorthStarStand", 30)
local V6 = gym and gym:WaitForChild("NorthStarStandV6", 30)
if not (stand and V6) then return end
-- (8 Dec v6d, founder: the Gauntlets + Pack ship in this publish) ONE switch, V6 attribute PackMode:
--   off = the single aura (LimitedKey, 799); on = NORTH STAR PACK (PackKey, 1,299): header "Pack" frame (2 tiles + "+"),
--   grouped STATS ("Pack" frame), the right board shows the gauntlets, the mannequin wears the gauntlets (Gear kinds
--   NSGauntletR/L, built only once they exist), and an owner of ONE item gets COMPLETE THE SET 799 for the other.
local SINGLE_KEY = V6:GetAttribute("LimitedKey") or "NorthStar"
local PACK_KEY = V6:GetAttribute("PackKey") or "NorthStarPack"
local PARTS = { "NorthStar", "NorthStarGauntlets" }
local LIFT_KEY = "NorthStar" -- the lift kit the shown body flexes with
local GEAR_KINDS = { "NSGauntletR", "NSGauntletL" } -- what the shown body wears in pack mode
local currentDrop = nil -- the per-drop row that owns the stand (see PER-DROP below)
local function packMode(): boolean return V6:GetAttribute("PackMode") == true end
local KEY = if packMode() then PACK_KEY else SINGLE_KEY
local NEAR, FAR = 60, 120
local BOB_PERIOD, BOB_AMP = 4.6, 0.3

local THEME, Limiteds = nil, nil
pcall(function() THEME = require(ReplicatedStorage.Shared.UI.Theme) end)
pcall(function() Limiteds = require(ReplicatedStorage.Shared.Config.Limiteds) end)
local function calm(): boolean
	if not THEME or not THEME.ReducedMotion then return false end
	local ok, v = pcall(THEME.ReducedMotion)
	return ok and v == true
end

-- movers: every Float / Spin model, its Edit-time pivot as the base
local movers = {}
for _, m in ipairs(V6:GetDescendants()) do
	if m:IsA("Model") and (m:GetAttribute("Float") or m:GetAttribute("Spin")) then
		local lv = m:GetPivot().LookVector
		table.insert(movers, { m = m, base = m:GetPivot(), yaw = math.atan2(-lv.X, -lv.Z), baseYaw = math.atan2(-lv.X, -lv.Z) })
	end
end
-- LOD set: swirl meshes, trails, emitters, beams
local lodParts, lodFx = {}, {}
for _, d in ipairs(V6:GetDescendants()) do
	if d:IsA("BasePart") and d:GetAttribute("Lod") then table.insert(lodParts, { p = d, t = d.Transparency }) end
	if d:IsA("ParticleEmitter") or d:IsA("Trail") then table.insert(lodFx, d) end
end
local near = true
local function setNear(on: boolean)
	if on == near then return end
	near = on
	for _, e in ipairs(lodParts) do e.p.Transparency = if on then e.t else 1 end
	for _, f in ipairs(lodFx) do f.Enabled = on end
end

-- bolts: Beams already placed (Edit) with Enabled = false; flash one now and then
local bolts = {}
for _, b in ipairs(V6:GetDescendants()) do if b:IsA("Beam") and b:GetAttribute("Bolt") then table.insert(bolts, b) end end
local function flashBolt()
	if #bolts == 0 or calm() or not near then return end
	local b = bolts[math.random(1, #bolts)]
	b.CurveSize0 = (math.random() - 0.5) * 3
	b.CurveSize1 = (math.random() - 0.5) * 3
	b.TextureSpeed = math.random() * 4 - 2
	b.Enabled = true
	task.delay(0.12, function() b.Enabled = false end)
	task.delay(0.2, function() if near then b.Enabled = true end end)
	task.delay(0.34, function() b.Enabled = false end)
end

-- header: live stock + real end time
local header = V6:FindFirstChild("HeaderGui", true)
local buyPad = V6:FindFirstChild("BuyPad")
local prompt = buyPad and buyPad:FindFirstChildWhichIsA("ProximityPrompt", true)
local buyGui = buyPad and buyPad:FindFirstChild("BuyGui", true)
local function endsText(): string
	local item = Limiteds and Limiteds.ByKey and Limiteds.ByKey[KEY]
	local t = item and item.endsAt
	if not t then return "" end
	local left = math.max(0, math.floor(t - workspace:GetServerTimeNow()))
	local d, h, m = left // 86400, (left % 86400) // 3600, (left % 3600) // 60
	if left <= 0 then return "ENDED" end
	if d > 0 then return string.format("ENDS IN %dd %dh", d, h) end
	if h > 0 then return string.format("ENDS IN %dh %dm", h, m) end
	return string.format("ENDS IN %dm", math.max(m, 1))
end
local player = game:GetService("Players").LocalPlayer
local GLOW_ON, GLOW_OFF = Color3.fromHex("#0F6A30"), Color3.fromHex("#5A5F69") -- (8 Dec, owner: "neon so bright") dark: Neon brightens it
local NorthStarTitle = nil
pcall(function() NorthStarTitle = require(ReplicatedStorage.Shared.UI.NorthStarTitle) end)
local statsGui = V6:FindFirstChild("StatsGui", true)
local liftBoard = V6:FindFirstChild("BoardLift")
-- what the BUY pad sells right now: the pack, or (owner of one item) the missing one; nil = owns everything
local function buyKey(): string?
	if not packMode() then return if player:GetAttribute("Limited_" .. SINGLE_KEY) then nil else SINGLE_KEY end
	local missing = {}
	for _, k in ipairs(PARTS) do if not player:GetAttribute("Limited_" .. k) then table.insert(missing, k) end end
	if #missing == 0 then return nil end
	if #missing == 1 then return missing[1] end
	return PACK_KEY
end
local function frameOf(gui: Instance?): Instance?
	if not gui then return nil end
	return gui:FindFirstChild(if packMode() then "Pack" else "Single") or gui
end
local applyDropRef = nil -- set by the PER-DROP block
local function applyMode()
	local pack = packMode()
	KEY = if pack then PACK_KEY else SINGLE_KEY
	for _, gui in ipairs({ header, statsGui }) do
		if gui then
			local s, p = gui:FindFirstChild("Single"), gui:FindFirstChild("Pack")
			if s then s.Visible = not pack and not (currentDrop and gui == statsGui) end
			if p then p.Visible = pack and not (currentDrop and gui == statsGui) end
		end
	end
	if pack and NorthStarTitle and header then
		local t = header:FindFirstChild("Pack") and header.Pack:FindFirstChild("Title")
		if t and not t:GetAttribute("Fancy") then t:SetAttribute("Fancy", true) pcall(NorthStarTitle.Apply, t, { glow = false }) end -- band count: automatic (store-design v12n, max 9)
	end
	if liftBoard then
		local art, tag = liftBoard:FindFirstChild("Art", true), liftBoard:FindFirstChild("Tag", true)
		if art then art.Image = liftBoard:GetAttribute(if pack then "PackImage" else "SingleImage") or art.Image end
		if tag then tag.Text = liftBoard:GetAttribute(if pack then "PackTag" else "SingleTag") or tag.Text end
	end
end
local function paint()
	local state = ReplicatedStorage:GetAttribute("Limited_" .. KEY .. "_State")
	local left = tonumber(ReplicatedStorage:GetAttribute("Limited_" .. KEY .. "_Left"))
	local stock = tonumber(ReplicatedStorage:GetAttribute("Limited_" .. KEY .. "_Stock"))
	if packMode() and not stock then -- the pack has no stock of its own: Left = the smaller of its items'
		local s1 = tonumber(ReplicatedStorage:GetAttribute("Limited_" .. PARTS[1] .. "_Stock"))
		local s2 = tonumber(ReplicatedStorage:GetAttribute("Limited_" .. PARTS[2] .. "_Stock"))
		stock = if s1 and s2 then math.min(s1, s2) else s1 or s2
	end
	local on = state == "on"
	local hf = frameOf(header)
	local count = hf and hf:FindFirstChild("Count", true)
	if count then
		count.Text = if on and left and stock then string.format("%d/%d", left, stock) elseif state == "soldout" then "SOLD OUT"
			elseif state == "ended" then "ENDED" else ""
	end
	local ends = hf and hf:FindFirstChild("Ends", true)
	if ends then ends.Text = if on then endsText() else "" end
	-- the BUY pad: owners never see the pack; owner of one item = COMPLETE THE SET for the other
	local bk = buyKey()
	local bState = bk and ReplicatedStorage:GetAttribute("Limited_" .. bk .. "_State")
	local bOn = bState == "on"
	if prompt then prompt.Enabled = bOn end
	if buyGui then
		local big = buyGui:FindFirstChild("Big", true)
		if big then
			big.Text = if not bk then "OWNED"
				elseif bOn and bk == PACK_KEY then (big:GetAttribute("OnTextPack") or "BUY\n1,299 \u{E002}")
				elseif bOn and packMode() then "COMPLETE\nSET 799 \u{E002}"
				elseif bOn then (big:GetAttribute("OnText") or "BUY 799")
				elseif bState == "ended" then "ENDED" else "SOLD OUT"
		end
	end
	local glow = buyPad and buyPad:FindFirstChild("BuyNeon", true)
	if glow then glow.Color = if bOn then GLOW_ON else GLOW_OFF end
end
applyMode()
paint()
local watched = {}
local function watch(k: string)
	if watched[k] then return end
	watched[k] = true
	for _, s in ipairs({ "_State", "_Left", "_Stock" }) do ReplicatedStorage:GetAttributeChangedSignal("Limited_" .. k .. s):Connect(paint) end
	player:GetAttributeChangedSignal("Limited_" .. k):Connect(paint)
end
for _, k in ipairs({ SINGLE_KEY, PACK_KEY, PARTS[1], PARTS[2] }) do watch(k) end
V6:GetAttributeChangedSignal("PackMode"):Connect(function()
	if currentDrop and applyDropRef then pcall(applyDropRef, currentDrop) end
	applyMode() paint()
end)

-- PER-DROP stand (8 Dec, promised to ABSOLUTE ZERO): a Config/Limiteds row with
--   stand = { hero = imageId, lift = imageId?, neon = "#hex", stats = auraPerksKey, pack = packKey?, aura = presetId }
-- whose window (startsAt..endsAt) is open takes the stand over: keys, boards, header tiles/title/price, STATS rows (from
-- Config/Auras.Perks[stats].lines + the pack's gear Limiteds.Perks lines), red neon -> the drop's neon (dark, like v6d), the
-- mannequin's aura (EquippedAura on the AuraStand model, local) and lift kit. No open row = the North Star as built.
-- Test: V6 attribute DropTest = "<key>" forces that row (client-side preview; clear it after).
local AurasCfg = nil
pcall(function() AurasCfg = require(ReplicatedStorage.Shared.Config.Auras) end)
local Theme2 = THEME
local function img(v) return if type(v) == "number" then "rbxassetid://" .. v else v end
local function commas(n: number): string
	local s = tostring(math.floor(n))
	return (s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end
local function openDrop()
	if not (Limiteds and Limiteds.List) then return nil end
	local force = V6:GetAttribute("DropTest")
	local now = workspace:GetServerTimeNow()
	for _, e in ipairs(Limiteds.List) do
		if type(e.stand) == "table" and (e.key == force or (not force and e.startsAt and e.endsAt and now >= e.startsAt and now < e.endsAt)) then
			return e
		end
	end
	return nil
end
local function linesOf(key: string?): { any }
	if not key then return {} end
	local a = AurasCfg and AurasCfg.Perks and AurasCfg.Perks[key]
	local g = Limiteds and Limiteds.Perks and Limiteds.Perks[key]
	return (a and a.lines) or (g and g.lines) or {}
end
local function plainTitle(t: TextLabel?, text: string, neon: Color3)
	if not t then return end
	t:SetAttribute("NoFancy", true)
	t:SetAttribute("Fancy", true) -- applyMode must not peppermint it
	for _, c in ipairs(t:GetChildren()) do if c:IsA("UIGradient") or string.sub(c.Name, 1, 7) == "Stripes" then c:Destroy() end end
	t.Text, t.TextColor3, t.TextTransparency = text, Color3.new(1, 1, 1), 0
	local s = t:FindFirstChildOfClass("UIStroke")
	if s then s.Color = neon end
end
local function statsFrame(groups: { any }, neon: Color3)
	if not statsGui then return end
	local old = statsGui:FindFirstChild("Drop")
	if old then old:Destroy() end
	local f = Instance.new("Frame")
	f.Name, f.Size, f.BackgroundTransparency = "Drop", UDim2.fromScale(1, 1), 1
	local bg = Instance.new("Frame")
	bg.Size, bg.BackgroundColor3 = UDim2.fromScale(1, 1), Color3.fromHex("#0B0F18")
	bg.Parent = f
	Instance.new("UICorner", bg).CornerRadius = UDim.new(0.03, 0)
	local gr = Instance.new("UIGradient")
	gr.Rotation, gr.Color = 90, ColorSequence.new(Color3.fromHex("#1B2440"), Color3.fromHex("#0A0D15"))
	gr.Parent = bg
	local FH = Theme2 and Theme2.Fonts and Theme2.Fonts.Heading or Font.fromEnum(Enum.Font.GothamBlack)
	local FN = Theme2 and Theme2.Fonts and Theme2.Fonts.Number or FH
	local FT = Theme2 and Theme2.Fonts and Theme2.Fonts.Chunky or FH
	local function label(parent, props)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		for k2, v in pairs(props) do l[k2] = v end
		l.Parent = parent
		return l
	end
	label(bg, { Position = UDim2.new(0, 0, 0, 8), Size = UDim2.new(1, 0, 0, 40), Text = "STATS", FontFace = FH, TextSize = 38, TextColor3 = Color3.new(1, 1, 1) })
	local rule = Instance.new("Frame")
	rule.AnchorPoint, rule.Position, rule.Size, rule.BackgroundColor3, rule.BorderSizePixel = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 50), UDim2.new(0.82, 0, 0, 3), neon, 0
	rule.Parent = bg
	local total = 0
	for _, gp in ipairs(groups) do total += #gp.lines end
	local rowH = math.clamp(math.floor((524 - 64 - #groups * 38) / math.max(total, 1)) - 2, 28, 52)
	local y = 60
	for _, gp in ipairs(groups) do
		if #groups > 1 then
			label(bg, { Position = UDim2.new(0, 18, 0, y), Size = UDim2.new(1, -36, 0, 30), Text = gp.name, TextXAlignment = Enum.TextXAlignment.Left,
				FontFace = FH, TextSize = 26, TextColor3 = neon:Lerp(Color3.new(1, 1, 1), 0.35) })
			y += 32
		end
		for i, l in ipairs(gp.lines) do
			local head = gp.head and i <= 2
			local row = Instance.new("Frame")
			row.Position, row.Size = UDim2.new(0, 14, 0, y), UDim2.new(1, -28, 0, rowH)
			row.BackgroundTransparency, row.BackgroundColor3 = if head then 0.55 else 1, neon:Lerp(Color3.new(0, 0, 0), 0.75)
			row.Parent = bg
			Instance.new("UICorner", row).CornerRadius = UDim.new(0.3, 0)
			local ts = math.min(30, rowH - 8)
			label(row, { Position = UDim2.new(0, 8, 0, 0), Size = UDim2.new(0.62, 0, 1, 0), Text = l[1], TextXAlignment = Enum.TextXAlignment.Left,
				FontFace = FT, TextSize = ts, TextColor3 = Color3.new(1, 1, 1), TextTruncate = Enum.TextTruncate.AtEnd })
			label(row, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0), Size = UDim2.new(0.4, 0, 1, 0), Text = l[2],
				TextXAlignment = Enum.TextXAlignment.Right, FontFace = FN, TextSize = ts + (if head then 3 else 0),
				TextColor3 = if head then Color3.fromHex("#FFD36A") else Color3.new(1, 1, 1) })
			y += rowH + 2
		end
		y += 6
	end
	f.Parent = statsGui
end
local function applyDrop(e)
	local st = e.stand
	local neon = Color3.fromHex(st.neon or "#FF1F35")
	local hN, sN, vN = neon:ToHSV()
	local neonDark = Color3.fromHSV(hN, math.min(1, sN * 1.05), vN * 0.26) -- v6d: dark, Neon brightens it
	SINGLE_KEY, PACK_KEY = e.key, st.pack or e.key
	local packRow = Limiteds.ByKey and Limiteds.ByKey[st.pack or ""]
	local parts = packRow and (packRow.pack or packRow.includes) or { e.key }
	PARTS = { parts[1] or e.key, parts[2] or parts[1] or e.key }
	local second = Limiteds.ByKey and Limiteds.ByKey[PARTS[2]]
	LIFT_KEY = st.aura or e.key
	if AurasCfg and AurasCfg.List then
		for _, a in ipairs(AurasCfg.List) do if a.id == st.aura and a.liftfx then LIFT_KEY = a.liftfx end end
	end
	GEAR_KINDS = (second and second.gear) or {}
	for _, k in ipairs({ SINGLE_KEY, PACK_KEY, PARTS[1], PARTS[2] }) do watch(k) end
	-- boards
	local hero = V6:FindFirstChild("BoardHero")
	local hArt = hero and hero:FindFirstChild("Art", true)
	if hArt then hArt.Image = img(st.hero) end
	-- (8 Dec, owner: no pill) the item's NAME written on the art, big outlined white text (Gym League style)
	local hTag = hero and hero:FindFirstChild("Tag", true)
	if hTag then hTag.Text = string.upper(e.name or "") end
	if liftBoard then
		liftBoard:SetAttribute("SingleImage", img(st.lift or st.hero))
		liftBoard:SetAttribute("PackImage", (second and second.art) or img(st.hero))
		liftBoard:SetAttribute("PackTag", string.upper((second and (second.name or second.kind)) or "PACK"))
	end
	-- header
	if header then
		local s, p = header:FindFirstChild("Single"), header:FindFirstChild("Pack")
		if s then
			local t1 = s:FindFirstChild("Tile1", true)
			if t1 then t1.Image = img(st.hero); local n = t1:FindFirstChild("ItemName"); if n then n.Text = e.name end end
			plainTitle(s:FindFirstChild("Title"), string.upper(e.name), neon)
			local pr = s:FindFirstChild("Price")
			if pr then pr.Text = commas(e.price or 799) .. " \u{E002}" end
		end
		if p and packRow then
			local a1, a2 = Limiteds.ByKey[PARTS[2]], Limiteds.ByKey[PARTS[1]] -- the extra item left, the aura right (as North Star)
			for i, row in ipairs({ a1, a2 }) do
				local t = p:FindFirstChild("Tile" .. i, true)
				if t and row then t.Image = row.art or t.Image; local n = t:FindFirstChild("ItemName"); if n then n.Text = row.name end end
			end
			plainTitle(p:FindFirstChild("Title"), string.upper(packRow.name), neon)
			local pr = p:FindFirstChild("Price")
			if pr then pr.Text = commas(packRow.price or 1299) .. " \u{E002}" end
			local sv = p:FindFirstChild("Save")
			if sv and a1 and a2 then sv.Text = commas((a1.price or 0) + (a2.price or 0)) .. " apart \u{00B7} SAVE " .. commas(packRow.save or 0) end
		end
		for _, d in ipairs(header:GetDescendants()) do
			if d:IsA("UIStroke") and d.Parent and d.Parent:IsA("ImageLabel") then d.Color = neon end
			if d:IsA("TextLabel") and d.Name == "Plus" then d.TextColor3 = neon end
		end
	end
	-- stats
	local auraLines = linesOf(st.stats or st.aura)
	local groups = { { name = string.upper(e.name), lines = auraLines, head = true } }
	if packMode() and second then table.insert(groups, { name = string.upper(second.kind or second.name), lines = linesOf(second.key) }) end
	statsFrame(groups, neon)
	-- neon: the red frame pieces (NeonOrig red) take the drop colour
	for _, d in ipairs(V6:GetDescendants()) do
		local o = d:IsA("BasePart") and d:GetAttribute("NeonOrig")
		if o then
			local c = Color3.fromHex(o)
			if c.R > 0.75 and c.G < 0.35 and c.B < 0.4 then d.Color = neonDark end
		end
	end
	-- the shown body's aura (AuraStandClient rebuilds on the change)
	stand:SetAttribute("EquippedAura", st.aura)
end
applyDropRef = applyDrop
local function syncDrop()
	local e = openDrop()
	if e == currentDrop then return end
	currentDrop = e
	if e then pcall(applyDrop, e) end
	local d = statsGui and statsGui:FindFirstChild("Drop")
	if d then d.Visible = e ~= nil end
	applyMode()
	paint()
end
syncDrop()
V6:GetAttributeChangedSignal("DropTest"):Connect(syncDrop)
task.spawn(function() while true do task.wait(30) syncDrop() paint() end end) -- countdown minutes + drop windows
local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
if prompt then
	prompt.Triggered:Connect(function()
		local bk = buyKey()
		if not bk or ReplicatedStorage:GetAttribute("Limited_" .. bk .. "_State") ~= "on" or not Remotes then return end
		-- (8 Dec, store-design) the LIMITED window (buy, gift, stats, live preview) when it exists; raw LimitedBuy otherwise
		local pa = Remotes:FindFirstChild("PlayerAction")
		if pa then pa:FireServer("ShopEvent", { event = "StandPrompt" }) end
		local ui = ReplicatedStorage:FindFirstChild("Shared") and ReplicatedStorage.Shared:FindFirstChild("UI")
		local mod = ui and ui:FindFirstChild("LimitedShop")
		if mod then
			local ok, LS = pcall(require, mod)
			if ok and LS and LS.Open and LS.Open(bk) then return end
		end
		if pa then pa:FireServer("LimitedBuy", bk) end
	end)
end

-- lift: double-biceps flex + the North Star lift kit
local LiftFX = nil
pcall(function() LiftFX = require(ReplicatedStorage.Shared.VFX.LiftFX) end)
local rig, joints = nil, nil
local function body(): Model?
	return stand:FindFirstChild("YouMannequin") or stand:FindFirstChild("Mannequin")
end
local function jointsOf(b: Model)
	if rig == b and joints then return joints end
	rig, joints = b, {}
	for _, p in ipairs(b:GetDescendants()) do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.Anchored, p.CanCollide, p.Massless = false, false, true end
	end
	local hum = b:FindFirstChildOfClass("Humanoid")
	local an = hum and hum:FindFirstChildOfClass("Animator")
	if an then an:Destroy() end
	for _, m in ipairs(b:GetDescendants()) do
		if m:IsA("Motor6D") or m:IsA("AnimationConstraint") then
			if m:IsA("AnimationConstraint") then m.IsKinematic = true end -- rigid: no sag once the limbs are unanchored
			-- (8 Dec) the copy keeps the animation frame the avatar was in when cloned (join pose: bent over 28-44 deg); rest it
			m.Transform = CFrame.new()
			local n = m.Name
			if n == "RightShoulder" or n == "Right Shoulder" then joints.rs = m
			elseif n == "LeftShoulder" or n == "Left Shoulder" then joints.ls = m
			elseif n == "RightElbow" then joints.re = m
			elseif n == "LeftElbow" then joints.le = m end
		end
	end
	joints.r15 = joints.re ~= nil
	return joints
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
local liftT, nextLift = -1, os.clock() + 2

-- pack mode: the shown body wears the North Star Gauntlets (Gear kinds NSGauntletR / NSGauntletL from north-star-pack's
-- import; Gear.Build returns nothing while they don't exist yet, so this is safe before the meshes land)
local Gear = nil
pcall(function() Gear = require(ReplicatedStorage.Shared.Gear) end)
local gearOn, gearBody = false, nil
local function syncGear()
	local b = body()
	local want = packMode() and b ~= nil and Gear ~= nil and #GEAR_KINDS > 0
	if want and gearOn and gearBody == b and b:FindFirstChild("NSGauntlets") then return end
	if gearBody and gearBody.Parent then
		local old = gearBody:FindFirstChild("NSGauntlets")
		if old then old:Destroy() end
	end
	gearOn, gearBody = false, nil
	if not want then return end
	local folder = Instance.new("Folder")
	folder.Name = "NSGauntlets"
	folder.Parent = b
	local n = 0
	for _, kind in ipairs(GEAR_KINDS) do
		local ok, built = pcall(Gear.Build, b, kind, nil, folder)
		if ok and built then n += #built end
	end
	if n == 0 then folder:Destroy() return end -- meshes not in the place yet: try again later
	pcall(Gear.Fit, b)
	gearOn, gearBody = true, b
end
local nextGear = 0

local clock, nextBolt = 0, os.clock() + 3
RunService.RenderStepped:Connect(function(dt)
	local cam = workspace.CurrentCamera
	if not cam then return end
	local eye = cam.CFrame.Position
	local dist = (stand:GetPivot().Position - eye).Magnitude
	if dist > FAR then setNear(false) return end
	setNear(dist <= NEAR)
	local slow = calm()
	local k = if slow then 0.5 else 1
	clock += dt * k
	local bob = math.sin(clock * 2 * math.pi / BOB_PERIOD) * BOB_AMP -- ONE shared phase for every Float piece
	for _, mv in ipairs(movers) do
		local m, base = mv.m, mv.base
		if m:GetAttribute("Float") then
			local pos = base.Position + Vector3.new(0, bob, 0)
			if m:GetAttribute("FaceCam") then
				local d = Vector3.new(eye.X - pos.X, 0, eye.Z - pos.Z)
				if d.Magnitude > 0.5 then
					local want = math.atan2(-d.X, -d.Z)
					local diff = (want - mv.yaw + math.pi) % (2 * math.pi) - math.pi
					mv.yaw += diff * math.min(1, dt * 3)
				end
				m:PivotTo(CFrame.new(pos) * CFrame.Angles(0, mv.yaw, 0))
			elseif m:GetAttribute("Turn") then -- shards: slow turn about up
				m:PivotTo(CFrame.new(pos) * CFrame.Angles(0, clock * 0.35, 0) * base.Rotation)
			else
				m:PivotTo(base + Vector3.new(0, bob, 0))
			end
		elseif m:GetAttribute("Spin") and near then
			m:PivotTo(base * CFrame.Angles(0, 0, clock * m:GetAttribute("Spin")))
		end
	end
	local now = os.clock()
	if now >= nextGear then
		nextGear = now + 2
		local b = body()
		if packMode() ~= gearOn or (gearOn and gearBody ~= b) or (packMode() and not gearOn) then syncGear() end
	end
	if now >= nextBolt then
		nextBolt = now + 2.8 + math.random() * 3.5
		flashBolt()
	end
	if now >= nextLift then
		nextLift = now + (if slow then 7 else 5)
		local b = body()
		if b and b.Parent then
			liftT = 0
			if LiftFX and LiftFX.Preview and not slow and near then pcall(LiftFX.Preview, b, LIFT_KEY, true) end
		end
	end
	if liftT >= 0 then
		local b = body()
		local j = b and jointsOf(b)
		liftT += dt * k
		local kk, shake = envelope(liftT)
		pose(j, kk, if slow then 0 else shake)
		if liftT > 2.8 then liftT = -1 pose(j, 0, 0) end
	end
end)
