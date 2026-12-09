-- XmasPassClient (9 Dec 2026, payer-conversion; owner: "Yes, build it"): the CHRISTMAS PASS window (rules in
-- Config/XmasPass, server XmasPassService). Kit only (Kit.Modal, Kit.Card, Kit.Bar, Kit.RewardTile, Kit.Slab, Kit.Button,
-- the drawn glyphs and our real item pictures); its own layout, not a copy of any other screen:
--   * left column: the 4 rolling QUESTS (tier colour bar, what to do, progress, points) + SWAP, and the DAILY CHALLENGE;
--   * right: the LEVEL strip (level, points bar, ends-in) and a sideways TRACK of 40 levels, FREE tiles on top, PREMIUM
--     tiles below; a tile you can claim glows and claims on tap; CLAIM ALL; PREMIUM 399 and the +1 / +5 level skips.
-- Entry: the PASS tile on the top bar (TopBar.AddPill "XPass", a dot when something is ready). Never opens by itself.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local XmasPass = require(Shared.Config.XmasPass)
local Advent = require(Shared.Config.Advent)
local Boosts = require(Shared.Config.Boosts)
local Monetization = require(Shared.Config.Monetization)
local UIConfig = require(Shared.Config.UI)
local ClientData = require(Shared.ClientData)
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local Pieces = require(Shared.UI.Pieces)
local TopBar = require(Shared.UI.TopBar)
local Notify = require(Shared.UI.Notify)
local Audio = require(Shared.Audio)
local New, Colors = Theme.New, Theme.Colors
local okP, ShopPrices = pcall(require, Shared.ShopPrices)
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("XPass", 60)

local W, H = 780, 420
local BODY_H = H - 60 -- (the modal's height includes its header: the body is 60 less)
local LEFT_W = 250
local COL_W, TILE = 92, 84 -- (9 Dec, slot 14, Owner eye: bigger tiles, the two rows sit tight around the level spine)
local GOLD = Color3.fromHex("#F2B51F")
local XMAS_RED, XMAS_GREEN = Color3.fromHex("#D7263A"), Color3.fromHex("#1E9E4C")
local CANE_IMAGE = "rbxassetid://106741575929115"
-- (9 Dec) the lvl 40 capstones show the item itself, not a stat icon: Art/PassCapIcons
local GRIP_IMAGE, CROWN_IMAGE = "rbxassetid://124274620747384", "rbxassetid://85366464382450"
local ICON3D = UIConfig.Icon3D or {}

local function xp()
	local data = ClientData.Get()
	local x = data and data.xpass
	if type(x) ~= "table" or x.s ~= XmasPass.Season then return nil end
	return x
end
local function isPremium(x): boolean
	return (x and x.premium == true) or player:GetAttribute("Pass_" .. XmasPass.HolidayPass) == true
end
local function product(key)
	local p = Monetization.ProductByKey[XmasPass.Products[key]]
	if not (p and p.id) then return nil, nil end
	return p, (okP and ShopPrices.Get(p)) or p.price
end

-- a reward's picture (our real items) and its short words
local function rewardArt(r): (string, string)
	if not r then return "", "" end
	if r.cap then return (if r.cap == "premium" then CROWN_IMAGE else GRIP_IMAGE), (if r.cap == "premium" then "+20%" else "+10%") end -- (the tile is small: the full line is in the tip)
	if r.unlock then
		local item = Advent.ShopById[r.unlock]
		return item and item.image or "", item and item.name or r.unlock
	end
	if r.item then
		local item = Boosts.ById[r.item]
		return item and item.icon or "", "x" .. (r.n or 1)
	end
	if r.coins then
		local art = if r.coins >= 5000 then UIConfig.ShopIcons.product_coins_large elseif r.coins >= 2000 then UIConfig.ShopIcons.product_coins_medium
			else UIConfig.ShopIcons.product_coins_small
		return art or ICON3D.coin or "", Kit.Format(r.coins)
	end
	if r.canes then return UIConfig.ShopIcons.product_canes_150 or CANE_IMAGE, tostring(r.canes) end
	if r.dna then return UIConfig.ShopIcons.product_dna_token or "", "x" .. r.dna end
	return "", ""
end
local function rewardName(r): string
	if not r then return "" end
	if r.cap then return r.name .. ": " .. XmasPass.CapText[r.cap] end
	if r.unlock then local item = Advent.ShopById[r.unlock] return item and item.name or r.unlock end
	if r.item then local item = Boosts.ById[r.item] return (item and item.name or r.item) .. " x" .. (r.n or 1) end
	if r.coins then return Kit.Format(r.coins) .. " coins" end
	if r.canes then return r.canes .. " candy canes" end
	if r.dna then return r.dna .. " DNA Token" .. (if r.dna > 1 then "s" else "") end
	return ""
end

------------------------------------------------------------------------
-- The window
------------------------------------------------------------------------
local refresh
local modal = Kit.Modal({ name = "XmasPass", title = XmasPass.Name, icon = "star", width = W, height = H, displayOrder = 27,
	onOpen = function() if refresh then refresh() end end })
local body = modal.body
-- (phones: the window shrinks to the room under the top bar, like the Christmas window)
do
	local panel = modal.panel
	local fitScale = New("UIScale", { Name = "PhoneFit", Parent = panel })
	local root = panel.Parent and panel.Parent.Parent
	local function fit()
		if not root then return end
		local s = Kit.Scale()
		local screenH = if root.AbsoluteSize.Y > 0 then root.AbsoluteSize.Y / s else Kit.Base.Y
		local screenW = if root.AbsoluteSize.X > 0 then root.AbsoluteSize.X / s else Kit.Base.X
		local room = screenH - Kit.UnderTopbar(root) - 16
		local needH = (H + Kit.HeaderExtra) * Kit.PanelScale
		local needW = (W + 24) * Kit.PanelScale
		fitScale.Scale = math.clamp(math.min(room / needH, screenW / needW), 0.55, 1)
	end
	Kit.OnTopbar(fit)
	if root then root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit) end
	task.defer(fit)
end

-- LEFT: quests
local questCol = New("Frame", { Name = "Quests", BackgroundTransparency = 1, Size = UDim2.new(0, LEFT_W, 1, 0), Parent = body })
Kit.Text({ Name = "Head", Text = "QUESTS", Font = "Title", TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, -110, 0, 24), Parent = questCol })
local swapLine = Kit.Text({ Name = "SwapLine", Text = "", Font = "Strong", TextSize = 12, TextColor3 = Colors.Muted,
	TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 4), Size = UDim2.fromOffset(120, 18), Parent = questCol })
swapLine:SetAttribute("AllowSmall", true)
local questCards = {}
local QH, QGAP = 56, 6
for i = 1, XmasPass.Slots do
	local card = Kit.Card({ Name = "Quest" .. i, Position = UDim2.fromOffset(0, 30 + (i - 1) * (QH + QGAP)), Size = UDim2.new(1, 0, 0, QH), Parent = questCol })
	local tier = Kit.Text({ Name = "Tier", Text = "", Font = "Chunky", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(10, 5), Size = UDim2.fromOffset(80, 14), Parent = card })
	tier:SetAttribute("KeepColor", true)
	tier:SetAttribute("AllowSmall", true)
	local what = Kit.Text({ Name = "What", Text = "", Font = "Strong", TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(10, 19), Size = UDim2.new(1, -86, 0, 18), Parent = card })
	Kit.Fit(what, 14, 10)
	local _, setBar = Kit.Bar(Colors.Gold, { Name = "Bar", Position = UDim2.fromOffset(10, 40), Size = UDim2.new(1, -86, 0, 9), Parent = card }, { outline = 1.5 })
	local pts = Kit.Text({ Name = "Points", Text = "", Font = "Number", TextSize = 16, TextColor3 = GOLD, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 6), Size = UDim2.fromOffset(60, 20), TextXAlignment = Enum.TextXAlignment.Right, Parent = card })
	pts:SetAttribute("KeepColor", true)
	local swapBtn = Kit.Button("Quiet", "Swap", { Name = "Swap", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -6), Parent = card },
		{ width = 62, height = 24, textSize = 11 })
	swapBtn.Activated:Connect(function()
		if remote then Audio.PlayUI("Click") remote:FireServer("Swap", i) end
	end)
	questCards[i] = { card = card, tier = tier, what = what, setBar = setBar, pts = pts, swap = swapBtn }
end
-- the daily challenge: a gold card under the quests
local daily = Kit.Card({ Name = "Daily", Position = UDim2.fromOffset(0, 30 + XmasPass.Slots * (QH + QGAP)), Size = UDim2.new(1, 0, 0, 52), Parent = questCol })
Theme.SetGlow(daily, GOLD, 0.6, 8)
Pieces.Icon("gift", nil, { Name = "Gift", Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(36, 36), Parent = daily })
local dailyHead = Kit.Text({ Name = "Head", Text = "DAILY CHALLENGE x2", Font = "Chunky", TextSize = 12, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(52, 5), Size = UDim2.new(1, -112, 0, 15), Parent = daily })
dailyHead:SetAttribute("KeepColor", true)
local dailyText = Kit.Text({ Name = "What", Text = XmasPass.Daily.text, Font = "Strong", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(52, 20), Size = UDim2.new(1, -112, 0, 15), Parent = daily })
Kit.Fit(dailyText, 12, 9)
local _, setDailyBar = Kit.Bar(GOLD, { Name = "Bar", Position = UDim2.fromOffset(52, 38), Size = UDim2.new(1, -112, 0, 8), Parent = daily }, { outline = 1.5 })
local dailyPts = Kit.Text({ Name = "Points", Text = "+" .. XmasPass.Daily.points, Font = "Number", TextSize = 18, TextColor3 = GOLD, AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(52, 24), TextXAlignment = Enum.TextXAlignment.Right, Parent = daily })
dailyPts:SetAttribute("KeepColor", true)

-- RIGHT: level strip + track
local right = New("Frame", { Name = "Right", BackgroundTransparency = 1, Position = UDim2.fromOffset(LEFT_W + 14, 0), Size = UDim2.new(1, -(LEFT_W + 14), 1, 0), Parent = body })
local levelBadge = Kit.IconTile("star", GOLD, 46, { Name = "LevelBadge", Parent = right })
local levelNum = Kit.Text({ Name = "Level", Text = "1", Font = "Number", TextSize = 20, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.56), Size = UDim2.fromScale(1, 0.6), ZIndex = levelBadge.ZIndex + 3, Parent = levelBadge })
local levelWord = Kit.Text({ Name = "LevelWord", Text = "LEVEL 1", Font = "Title", TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(56, 0), Size = UDim2.fromOffset(150, 22), Parent = right })
local _, setLevelBar = Kit.Bar(XMAS_GREEN, { Name = "LevelBar", Position = UDim2.fromOffset(56, 26), Size = UDim2.new(1, -260, 0, 16), Parent = right }, { text = true })
local pointsText = Kit.Text({ Name = "PointsText", Text = "", Font = "Number", TextSize = 12, TextColor3 = Colors.Muted, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(212, 2), Size = UDim2.fromOffset(120, 18), Parent = right })
pointsText:SetAttribute("AllowSmall", true)
local endsText = Kit.Text({ Name = "Ends", Text = "", Font = "Strong", TextSize = 12, TextColor3 = Colors.Muted, AnchorPoint = Vector2.new(1, 0),
	TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(190, 16), Parent = right })
endsText:SetAttribute("AllowSmall", true)
-- buy row: PREMIUM (gold slab) and the skips (green slabs); hidden while a product has no id
local premiumSlab, setPremium = Kit.Slab("Gold", { Name = "Premium", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 18), Size = UDim2.fromOffset(190, 30), Parent = right },
	{ text = "PREMIUM", robux = 399 })
local skipRow = New("Frame", { Name = "Skips", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, 0), Size = UDim2.fromOffset(250, 30), Parent = right })
local skip1, setSkip1 = Kit.Slab("Green", { Name = "Skip1", Size = UDim2.fromOffset(120, 30), Parent = skipRow }, { text = "+1 LVL", robux = 49 })
local skip5, setSkip5 = Kit.Slab("Green", { Name = "Skip5", Position = UDim2.fromOffset(130, 0), Size = UDim2.fromOffset(120, 30), Parent = skipRow }, { text = "+5 LVL", robux = 199 })
local claimAll = Kit.Button("Green", "Claim all", { Name = "ClaimAll", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Parent = right },
	{ width = 130, height = 30, textSize = 14, icon = "check" })
claimAll.Activated:Connect(function() if remote then Audio.PlayUI("Click") remote:FireServer("ClaimAll") end end)

-- the track: row words on the left, 40 columns in a sideways scroll
local TRACK_TOP, TRACK_H = 58, BODY_H - 58 - 40
-- (9 Dec, slot 14: a big empty band sat between the FREE row and the spine) the rows fill the track's height: FREE at the
-- top, PREMIUM just above the scroll bar, the spine centred between them
local FREE_Y, PREM_Y = 8, TRACK_H - 14 - TILE
local rowWords = New("Frame", { Name = "RowWords", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, TRACK_TOP), Size = UDim2.fromOffset(64, TRACK_H), Parent = right })
local freeWord = Kit.Text({ Name = "Free", Text = "FREE", Font = "Chunky", TextSize = 13, TextColor3 = XMAS_GREEN, Position = UDim2.fromOffset(0, FREE_Y), Size = UDim2.fromOffset(60, TILE), Parent = rowWords })
freeWord:SetAttribute("KeepColor", true)
local premWord = Kit.Text({ Name = "Premium", Text = "PREMIUM", Font = "Chunky", TextSize = 13, TextColor3 = GOLD, Position = UDim2.fromOffset(0, PREM_Y), Size = UDim2.fromOffset(60, TILE), Parent = rowWords })
premWord:SetAttribute("KeepColor", true)
local track = New("ScrollingFrame", { Name = "Track", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(64, TRACK_TOP),
	Size = UDim2.new(1, -64, 0, TRACK_H), CanvasSize = UDim2.fromOffset(COL_W * XmasPass.MaxLevel + 8, 0), ScrollingDirection = Enum.ScrollingDirection.X,
	ScrollBarThickness = 6, ScrollBarImageColor3 = GOLD, ElasticBehavior = Enum.ElasticBehavior.Never, Parent = right })
-- the spine: a level bar through the middle of the track
local spineY = math.floor((FREE_Y + TILE + PREM_Y) / 2)
local _, setSpine = Kit.Bar(XMAS_GREEN, { Name = "Spine", Position = UDim2.fromOffset(COL_W / 2, spineY - 6), Size = UDim2.fromOffset(COL_W * (XmasPass.MaxLevel - 1), 12), Parent = track }, { outline = 1.5 })

local columns = {}
local nameTip = Kit.Text({ Name = "Tip", Text = "", Font = "Strong", TextSize = 13, TextColor3 = GOLD, AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -34), Size = UDim2.fromOffset(300, 18), Parent = right })
nameTip:SetAttribute("KeepColor", true)
local function tile(level: number, row: string, reward)
	local y = if row == "free" then FREE_Y else PREM_Y
	local color = if row == "free" then XMAS_GREEN else GOLD
	local t = Kit.RewardTile(color, { Name = row .. level, Position = UDim2.fromOffset((level - 1) * COL_W + (COL_W - TILE) / 2, y), Size = UDim2.fromOffset(TILE, TILE), Parent = track })
	-- (9 Dec, slot 14, owner rule: no code-drawn label plates) the tile's own white price plate is never used here
	local plate = t:FindFirstChild("Pill")
	if plate then plate:Destroy() end
	local art, words = rewardArt(reward)
	New("ImageLabel", { Name = "Art", BackgroundTransparency = 1, Image = art, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 5), Size = UDim2.new(1, -12, 1, -16), ZIndex = t.ZIndex + 3, Parent = t })
	-- plain outlined words over the bottom of the tile (like the kit's item counts); a name may take two lines
	local twoLines = reward ~= nil and reward.unlock ~= nil
	local label = Kit.Text({ Name = "Words", Text = words, Font = "Number", TextSize = 15, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3),
		Size = UDim2.new(1, -6, 0, if twoLines then 30 else 23), ZIndex = t.ZIndex + 4, Parent = t })
	label.TextColor3 = Color3.new(1, 1, 1)
	label:SetAttribute("KeepColor", true)
	label.TextWrapped = twoLines
	label.TextScaled = true
	New("UITextSizeConstraint", { MaxTextSize = if twoLines then 14 else 20, MinTextSize = 8, Parent = label })
	if not label:FindFirstChildOfClass("UIStroke") then
		New("UIStroke", { Color = Color3.fromHex("#080C14"), Thickness = 1.8, LineJoinMode = Enum.LineJoinMode.Round, Parent = label })
	end
	local check = Pieces.Icon("check", XMAS_GREEN, { Name = "Check", AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 2, 0, -4), Size = UDim2.fromOffset(22, 22), ZIndex = t.ZIndex + 6, Visible = false, Parent = t })
	check:SetAttribute("KeepColor", true)
	local lock = Pieces.Icon("lock", Color3.new(1, 1, 1), { Name = "Lock", AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 2, 0, -4), Size = UDim2.fromOffset(20, 20), ZIndex = t.ZIndex + 6, Visible = false, Parent = t })
	lock:SetAttribute("KeepColor", true)
	t.Activated:Connect(function()
		nameTip.Text = "LVL " .. level .. " " .. (if row == "free" then "FREE" else "PREMIUM") .. ": " .. rewardName(reward)
		if t:GetAttribute("Ready") and remote then
			Audio.PlayUI("Click")
			remote:FireServer("Claim", row, level)
		end
	end)
	return { tile = t, check = check, lock = lock }
end
for level = 1, XmasPass.MaxLevel do
	local num = Kit.Text({ Name = "Num" .. level, Text = tostring(level), Font = "Number", TextSize = 14, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset((level - 1) * COL_W + COL_W / 2, spineY), Size = UDim2.fromOffset(30, 18), ZIndex = 6, Parent = track })
	columns[level] = { num = num, free = tile(level, "free", XmasPass.Free[level]), prem = tile(level, "prem", XmasPass.Premium[level]) }
end

------------------------------------------------------------------------
-- Painting
------------------------------------------------------------------------
local pill = TopBar.AddPill("XPass", "Pass")
pill.Activated:Connect(function()
	Audio.PlayUI("Click")
	modal.toggle()
end)

local function hm(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	local d = seconds // 86400
	if d > 0 then return string.format("%dd %dh", d, (seconds % 86400) // 3600) end
	return string.format("%dh %02dm", seconds // 3600, (seconds % 3600) // 60)
end

local scrolledOnce = false
function refresh()
	local x = xp()
	local live = XmasPass.Live()
	local pts = x and x.pts or 0
	local level = XmasPass.LevelOf(pts)
	local prem = isPremium(x)
	levelNum.Text = tostring(level)
	levelWord.Text = "LEVEL " .. level
	if level >= XmasPass.MaxLevel then
		setLevelBar(1, "MAX")
		pointsText.Text = ""
	else
		local from, to = XmasPass.Totals[level], XmasPass.Totals[level + 1]
		setLevelBar((pts - from) / math.max(to - from, 1), string.format("%d / %d", pts - from, to - from))
		pointsText.Text = ""
	end
	setSpine((level - 1) / (XmasPass.MaxLevel - 1))
	endsText.Text = if live then "ENDS IN " .. hm(XmasPass.EndsAt - os.time()) else "SEASON OVER: CLAIM YOUR LEVELS"
	-- buy row
	local pP, pPrice = product("premium")
	premiumSlab.Visible = (pP ~= nil and not prem and live) or prem
	if prem then setPremium("PREMIUM ON", nil) Kit.SetSlabStyle(premiumSlab, "Green") else setPremium("PREMIUM", pPrice) end
	local s1, s1Price = product("skip1")
	local s5, s5Price = product("skip5")
	skip1.Visible = s1 ~= nil and live and level < XmasPass.MaxLevel
	skip5.Visible = s5 ~= nil and live and level < XmasPass.MaxLevel
	if s1Price then setSkip1("+1 LVL", s1Price) end
	if s5Price then setSkip5("+5 LVL", s5Price) end
	-- quests
	for i, card in ipairs(questCards) do
		local entry = x and x.q and x.q[i]
		local q = entry and XmasPass.QuestById[entry.id]
		card.card.Visible = q ~= nil and live
		if q then
			local tier = XmasPass.Tiers[q.tier]
			card.tier.Text = string.upper(q.tier)
			card.tier.TextColor3 = Color3.fromHex(tier.color)
			card.what.Text = if q.kind == "groupReps" then string.format(q.text, string.upper(entry.group or "")) else q.text
			card.setBar(math.clamp((entry.have or 0) / q.n, 0, 1))
			card.pts.Text = "+" .. tier.points
		end
	end
	local swapLeft = (x and x.swapAt or 0) - os.time()
	for _, card in ipairs(questCards) do card.swap.Visible = live and swapLeft <= 0 end
	swapLine.Text = if not live then "" elseif swapLeft > 0 then "SWAP IN " .. string.format("%d:%02d", swapLeft // 60, swapLeft % 60) else "1 FREE SWAP"
	-- daily
	daily.Visible = live
	local dReps = x and x.dReps or 0
	if x and x.dDone then
		dailyText.Text = "Done for today: back tomorrow"
		setDailyBar(1)
	else
		local present = x and x.dPresent
		dailyText.Text = (if present then "Present done + " else "Present + ") .. math.min(dReps, XmasPass.Daily.reps) .. "/" .. XmasPass.Daily.reps .. " reps"
		setDailyBar((math.min(dReps, XmasPass.Daily.reps) / XmasPass.Daily.reps) * 0.8 + (if present then 0.2 else 0))
	end
	-- tiles
	local ready = 0
	for lvl, col in ipairs(columns) do
		local reached = lvl <= level
		col.num.TextColor3 = if reached then Colors.Text else Colors.Muted
		for _, row in ipairs({ "free", "prem" }) do
			local t = col[row]
			local claimed = x and (if row == "free" then x.free else x.prem)[tostring(lvl)] == true
			local canClaim = reached and not claimed and (row == "free" or prem)
			if canClaim then ready += 1 end
			t.tile:SetAttribute("Ready", canClaim)
			t.check.Visible = claimed == true
			t.lock.Visible = row == "prem" and not prem
			Theme.SetGlow(t.tile, if canClaim then (if row == "free" then XMAS_GREEN else GOLD) else nil, if canClaim then 0.35 else nil, 10)
			local art = t.tile:FindFirstChild("Art")
			if art then art.ImageTransparency = if claimed then 0.55 elseif reached or row == "prem" then 0 else 0.25 end
		end
	end
	claimAll.Visible = ready > 0
	pill:SetDot(ready > 0)
	if not scrolledOnce and modal.gui.Enabled then
		scrolledOnce = true
		task.delay((Kit.OpenTime or 0.25) + 0.1, function() -- (after the open tween: CanvasPosition is in screen pixels and the window is scaled)
			local colPx = track.AbsoluteCanvasSize.X / (COL_W * XmasPass.MaxLevel + 8) * COL_W
			track.CanvasPosition = Vector2.new(math.max(0, (level - 3) * colPx), 0)
		end)
	end
end

premiumSlab.Activated:Connect(function()
	local p = product("premium")
	if p and not isPremium(xp()) and XmasPass.Live() then Audio.PlayUI("Click") MarketplaceService:PromptProductPurchase(player, p.id) end
end)
skip1.Activated:Connect(function()
	local p = product("skip1")
	if p and XmasPass.Live() then Audio.PlayUI("Click") MarketplaceService:PromptProductPurchase(player, p.id) end
end)
skip5.Activated:Connect(function()
	local p = product("skip5")
	if p and XmasPass.Live() then Audio.PlayUI("Click") MarketplaceService:PromptProductPurchase(player, p.id) end
end)

if remote then
	remote.OnClientEvent:Connect(function(kind, info)
		if kind == "Quest" and info then
			local q = XmasPass.QuestById[info.id]
			pcall(Notify.Toast, "PASS +" .. tostring(info.points) .. ": " .. (q and q.text:gsub("%%s", "") or "quest done"))
		elseif kind == "Points" and info and info.up then
			pcall(Notify.Reward, "PASS LEVEL " .. tostring(info.level))
		elseif kind == "Premium" then
			pcall(Notify.Reward, "PREMIUM ON")
		end
		task.defer(refresh)
	end)
end
-- the event's own window: the tile shows only while the event runs or there are levels left to claim
task.spawn(function()
	while true do
		local x = xp()
		local live = XmasPass.Live()
		local show = live
		if not live and x then
			for l = 1, XmasPass.LevelOf(x.pts) do
				if not x.free[tostring(l)] or (isPremium(x) and not x.prem[tostring(l)]) then show = true break end
			end
		end
		-- (9 Dec, slot 14) a tile that stepped aside for the left pills (TopBar makeRoom; it is in MENU then) stays aside
		pill.button.Visible = show and pill.button:GetAttribute("SteppedAside") ~= true
		if modal.gui.Enabled or show then refresh() end
		task.wait(1)
	end
end)
ClientData.Changed:Connect(function(path) if type(path) == "table" and path[1] == "xpass" then task.defer(refresh) end end)
modal.prewarm = refresh
