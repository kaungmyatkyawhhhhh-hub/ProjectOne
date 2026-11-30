-- LiftRankClient (30 Nov 2026; Config/LiftRanks, Server/LiftRankService): what a lifter's RANK looks like on this screen.
--   * over every head: the "LiftRankTag" billboard, the rank's drawn emblem and its word in the rank's colour (the player
--     attributes LiftRank / LiftTotal, set only by the server). It sits in OverheadTitleClient's stack, right over the
--     name; my own is smaller and faded like my title.
--   * the RANKS window (the Ranks tile in the MENU drawer, the RANKS button on the TOP LIFTERS panel, UIBus.OpenRanks):
--     left, YOUR RANK: emblem, TOTAL, the three lifts, the buff that is on, the bar to the next rank; right, the ladder,
--     the highest rank on top, every rank with its emblem, the TOTAL it needs and its buff.
--   * RANK UP: the server's "LiftRankUp" { from, to, total, first }: the emblem slams in at the middle of the screen with
--     a glow in the rank's colour, the new buff under it, a sound; reps go on under it (it takes no taps). first = a
--     player from before the update seeing their rank for the first time. It waits for the menu, a cutscene, an open
--     window and the tutorial.
--   * someone else ranks up ("LiftRankShout"): one toast, "KAI IS NOW A JUGGERNAUT".
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiftRanks = require(Shared.Config.LiftRanks)
local Onboarding = require(Shared.Config.Onboarding)
local UIConfig = require(Shared.Config.UI)
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local Notify = require(Shared.UI.Notify)
local UIBus = require(Shared.UI.UIBus)
local UIFonts = require(Shared.UI.UIFonts)
local SideMenu = require(Shared.UI.SideMenu)
local ClientData = require(Shared.ClientData)
local Audio = require(Shared.Audio)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local INK = Color3.fromHex("#050608")
local WHITE = Color3.new(1, 1, 1)

local function new(class, props, children)
	local inst = Instance.new(class)
	for key, value in pairs(props) do if key ~= "Parent" then inst[key] = value end end
	for _, child in ipairs(children or {}) do child.Parent = inst end
	inst.Parent = props.Parent
	return inst
end
local function label(props)
	props.BackgroundTransparency = 1
	props.TextColor3 = props.TextColor3 or WHITE
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	local text = new("TextLabel", props)
	text:SetAttribute("KeepFont", true)
	return text
end
local function rankOf(other: Player): number
	return math.clamp(math.floor(tonumber(other:GetAttribute("LiftRank")) or 1), 1, #LiftRanks.Ranks)
end
local function totalOf(other: Player): number
	return tonumber(other:GetAttribute("LiftTotal")) or 0
end

-- the emblems load before anyone needs them (a first-opened window showed blank pictures otherwise)
task.spawn(function()
	local list = {}
	for _, rank in ipairs(LiftRanks.Ranks) do table.insert(list, rank.image) end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
end)

------------------------------------------------------------------------
-- over the head
------------------------------------------------------------------------
local TAG = { Height = 1.05, Letter = 0.5, Gap = 0.08, MaxDistance = 70, OwnScale = 0.75, OwnFade = 0.4 }

local function buildTag(other: Player)
	local character = other.Character
	local head = character and character:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then return end
	local rank = LiftRanks.Get(rankOf(other))
	local mine = other == player
	local scale = if mine then TAG.OwnScale else 1
	local tag = head:FindFirstChild("LiftRankTag")
	if not tag then
		local fade = if mine then TAG.OwnFade else 0
		tag = new("BillboardGui", { Name = "LiftRankTag", Size = UDim2.fromScale(4, TAG.Height * scale), StudsOffset = Vector3.new(0, 2.6, 0),
			MaxDistance = TAG.MaxDistance, LightInfluence = 0, Enabled = not (mine and UIBus.MenuOpen), Parent = head })
		new("ImageLabel", { Name = "Emblem", BackgroundTransparency = 1, Size = UDim2.fromScale(0.2, 1), ScaleType = Enum.ScaleType.Fit, ImageTransparency = fade, Parent = tag })
		local word = label({ Name = "Word", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromScale(0.8, 0.72), TextScaled = true,
			FontFace = UIFonts.Display, Text = "", TextTransparency = fade, Parent = tag })
		new("UIStroke", { Color = INK, Thickness = 2.5, Transparency = fade * 0.9, Parent = word })
	end
	-- widths in emblem heights: the emblem (1), a gap, the word (its letters)
	local wordWidth = #rank.name * TAG.Letter
	local width = 1 + TAG.Gap + wordWidth
	tag.Emblem.Size = UDim2.fromScale(1 / width, 1)
	tag.Emblem.Image = rank.image
	tag.Word.Size = UDim2.fromScale(wordWidth / width, 0.72)
	tag.Word.Text = rank.name
	tag.Word.TextColor3 = LiftRanks.Color(rank.index)
	tag.Size = UDim2.fromScale(width * TAG.Height * scale, TAG.Height * scale)
end

local function watch(other: Player)
	other:GetAttributeChangedSignal("LiftRank"):Connect(function() task.spawn(buildTag, other) end)
	local function onCharacter(character: Model)
		task.spawn(function()
			character:WaitForChild("Head", 10)
			buildTag(other)
		end)
		-- (the muscle body swaps the head part: the tag moves to the new one)
		character.ChildAdded:Connect(function(child)
			if child.Name == "Head" then task.defer(buildTag, other) end
		end)
	end
	other.CharacterAdded:Connect(onCharacter)
	if other.Character then onCharacter(other.Character) end
end
Players.PlayerAdded:Connect(watch)
for _, other in ipairs(Players:GetPlayers()) do watch(other) end

------------------------------------------------------------------------
-- the RANKS window
------------------------------------------------------------------------
local modal = Kit.Modal({ name = "Ranks", title = "Ranks", icon = "trophy", width = 720, height = 330, maxHeight = 400, displayOrder = 24 })
local LEFT = 232

local function glass(props, children)
	props.BackgroundColor3 = props.BackgroundColor3 or WHITE
	props.BackgroundTransparency = props.BackgroundTransparency or 0.92
	props.BorderSizePixel = 0
	local frame = new("Frame", props, children)
	new("UICorner", { CornerRadius = UDim.new(0, 10), Parent = frame })
	new("UIStroke", { Color = WHITE, Thickness = 1.2, Transparency = 0.84, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = frame })
	frame:SetAttribute("Glass", false) -- (GlassClient: already glass)
	return frame
end

-- the rule, once, in the window's header (beside the title)
label({ Name = "Rule", Position = UDim2.fromOffset(150, 8), Size = UDim2.new(1, -150 - 70, 0, Kit.TitleHeight - 14), ZIndex = 4, TextWrapped = true,
	Text = "Your TOTAL is your best squat + bench + deadlift. It never drops, and your rank's buff is always on.", FontFace = UIFonts.Text, TextSize = 13,
	TextColor3 = Color3.fromHex("#D0D5DF"), Parent = modal.panel })

-- left: YOUR RANK (fits the window's smallest height, 272)
local mine = glass({ Name = "Mine", Size = UDim2.new(0, LEFT, 1, 0), Parent = modal.body })
Theme.Overlay(mine, "glassWhite")
label({ Name = "Head", Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 16), Text = "YOUR RANK", FontFace = UIFonts.Label, TextSize = 13,
	TextColor3 = Color3.fromHex("#C9CFDB"), Parent = mine })
local mineGlow = new("ImageLabel", { Name = "Glow", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(52, 68),
	Size = UDim2.fromOffset(132, 132), Image = UIConfig.SoftGlow, ImageTransparency = 0.5, Parent = mine })
local mineEmblem = new("ImageLabel", { Name = "Emblem", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(52, 68),
	Size = UDim2.fromOffset(80, 80), ScaleType = Enum.ScaleType.Fit, ZIndex = 2, Parent = mine })
local mineName = label({ Name = "Rank", Position = UDim2.fromOffset(98, 40), Size = UDim2.new(1, -106, 0, 26), Text = "", FontFace = UIFonts.Display, TextScaled = true,
	ZIndex = 2, Parent = mine })
new("UITextSizeConstraint", { MaxTextSize = 22, MinTextSize = 13, Parent = mineName })
new("UIStroke", { Color = INK, Thickness = 2, Parent = mineName })
local mineTotal = label({ Name = "Total", Position = UDim2.fromOffset(98, 68), Size = UDim2.new(1, -106, 0, 20), Text = "", FontFace = UIFonts.Number, TextSize = 16,
	ZIndex = 2, Parent = mine })
label({ Name = "TotalWord", Position = UDim2.fromOffset(98, 87), Size = UDim2.new(1, -106, 0, 15), Text = "TOTAL", FontFace = UIFonts.Label, TextSize = 13,
	TextColor3 = Color3.fromHex("#C9CFDB"), ZIndex = 2, Parent = mine })
local mineBuff = label({ Name = "Buff", Position = UDim2.fromOffset(8, 112), Size = UDim2.new(1, -16, 0, 16), Text = "", FontFace = UIFonts.Label, TextSize = 13,
	TextColor3 = Color3.fromHex("#FFCA42"), TextXAlignment = Enum.TextXAlignment.Center, Parent = mine })
-- the three lifts
local liftRows = {}
for index, lift in ipairs(LiftRanks.Lifts) do
	local row = new("Frame", { Name = lift, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55, BorderSizePixel = 0,
		Position = UDim2.fromOffset(12, 134 + (index - 1) * 22), Size = UDim2.new(1, -24, 0, 20), Parent = mine }, { new("UICorner", { CornerRadius = UDim.new(0, 6) }) })
	row:SetAttribute("Glass", false)
	label({ Name = "Name", Position = UDim2.fromOffset(8, 0), Size = UDim2.new(0.5, 0, 1, 0), Text = LiftRanks.LiftNames[lift], FontFace = UIFonts.Label, TextSize = 13,
		TextColor3 = Color3.fromHex("#D0D5DF"), Parent = row })
	liftRows[lift] = label({ Name = "Value", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0), Size = UDim2.new(0.6, 0, 1, 0), Text = "", FontFace = UIFonts.Number,
		TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, Parent = row })
end
-- next rank
local nextHead = label({ Name = "NextHead", Position = UDim2.fromOffset(14, 204), Size = UDim2.new(1, -28, 0, 16), Text = "", FontFace = UIFonts.Label, TextSize = 13, Parent = mine })
local nextBar, setNext = Kit.Bar(Color3.fromHex("#36C875"), { Name = "NextBar", Position = UDim2.fromOffset(14, 223), Size = UDim2.new(1, -28, 0, 14), Parent = mine })
local nextGo = label({ Name = "ToGo", Position = UDim2.fromOffset(14, 241), Size = UDim2.new(1, -28, 0, 16), Text = "", FontFace = UIFonts.Number, TextSize = 13,
	TextColor3 = Color3.fromHex("#D0D5DF"), Parent = mine })

-- right: the ladder, the highest rank on top
local ladder = new("ScrollingFrame", { Name = "Ladder", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(LEFT + 10, 0),
	Size = UDim2.new(1, -(LEFT + 10), 1, 0), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4,
	ScrollBarImageTransparency = 0.4, Parent = modal.body }, {
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }),
	new("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 1), PaddingBottom = UDim.new(0, 2) }),
})
local ROW_H = 62
local rows = {}
for index, rank in ipairs(LiftRanks.Ranks) do
	local color = LiftRanks.Color(index)
	local row = glass({ Name = rank.id, LayoutOrder = #LiftRanks.Ranks - index, Size = UDim2.new(1, 0, 0, ROW_H), Parent = ladder })
	local tint = new("UIGradient", { Color = ColorSequence.new(color, WHITE), Transparency = NumberSequence.new(0, 0.2), Parent = row })
	local bar = new("Frame", { Name = "Edge", BackgroundColor3 = color, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 8), Size = UDim2.new(0, 4, 1, -16), Parent = row },
		{ new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	bar:SetAttribute("Glass", false)
	local emblem = new("ImageLabel", { Name = "Emblem", BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 5), Size = UDim2.fromOffset(ROW_H - 10, ROW_H - 10),
		ScaleType = Enum.ScaleType.Fit, Image = rank.image, Parent = row })
	local name = label({ Name = "Name", Position = UDim2.fromOffset(76, 8), Size = UDim2.new(0.5, -76, 0, 24), Text = rank.name, FontFace = UIFonts.Display, TextSize = 21,
		TextColor3 = color, Parent = row })
	new("UIStroke", { Color = INK, Thickness = 1.8, Parent = name })
	local need = label({ Name = "Need", Position = UDim2.fromOffset(76, 34), Size = UDim2.new(0.5, -76, 0, 18), Text = "", FontFace = UIFonts.Number, TextSize = 13,
		TextColor3 = Color3.fromHex("#D0D5DF"), Parent = row })
	local buff = label({ Name = "Buff", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8), Size = UDim2.new(0.5, -12, 0, 22), Text = LiftRanks.BuffText(rank),
		FontFace = UIFonts.Label, TextSize = 14, TextColor3 = Color3.fromHex("#FFCA42"), TextXAlignment = Enum.TextXAlignment.Right, Parent = row })
	local state = label({ Name = "State", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 33), Size = UDim2.new(0.5, -12, 0, 18), Text = "", FontFace = UIFonts.Label,
		TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, Parent = row })
	rows[index] = { frame = row, tint = tint, emblem = emblem, need = need, state = state, buff = buff, stroke = row:FindFirstChildOfClass("UIStroke") }
end

local function refresh()
	local index, total = rankOf(player), totalOf(player)
	local rank = LiftRanks.Get(index)
	local color = LiftRanks.Color(index)
	mineEmblem.Image = rank.image
	mineGlow.ImageColor3 = color
	mineName.Text, mineName.TextColor3 = rank.name, color
	mineTotal.Text = LiftRanks.Commas(total) .. " LB"
	mineBuff.Text = LiftRanks.BuffText(rank)
	for _, lift in ipairs(LiftRanks.Lifts) do
		local weight = tonumber(player:GetAttribute("Lift" .. lift)) or 0
		liftRows[lift].Text = if weight > 0 then LiftRanks.Commas(weight) .. " LB" else "NOT LIFTED YET"
		liftRows[lift].TextColor3 = if weight > 0 then WHITE else Color3.fromHex("#FF8A8A")
	end
	local nextRank = LiftRanks.Ranks[index + 1]
	if nextRank then
		nextHead.Text = "NEXT: " .. nextRank.name
		nextHead.TextColor3 = LiftRanks.Color(index + 1)
		setNext((total - rank.total) / (nextRank.total - rank.total))
		nextGo.Text = LiftRanks.Commas(nextRank.total - total) .. " LB TO GO"
	else
		nextHead.Text, nextHead.TextColor3 = "TOP RANK", color
		setNext(1)
		nextGo.Text = "Nobody is above you."
	end
	for i, row in ipairs(rows) do
		local r = LiftRanks.Ranks[i]
		local reached, current = i <= index, i == index
		row.need.Text = "TOTAL " .. LiftRanks.Commas(r.total) .. " LB"
		row.state.Text = if current then "YOUR RANK" elseif reached then "REACHED" else LiftRanks.Commas(r.total - total) .. " LB TO GO"
		row.state.TextColor3 = if current then WHITE elseif reached then Color3.fromHex("#36C875") else Color3.fromHex("#C9CFDB")
		row.frame.BackgroundTransparency = if current then 0.78 elseif reached then 0.88 else 0.94
		row.stroke.Color = if current then LiftRanks.Color(i) else WHITE
		row.stroke.Thickness = if current then 2.5 else 1.2
		row.stroke.Transparency = if current then 0 else 0.84
		row.emblem.ImageTransparency = 0
		row.buff.TextTransparency = if reached then 0 else 0.25
	end
	return index
end
modal.prewarm = refresh

local function openRanks()
	if modal.isOpen() then return end
	local index = refresh()
	UIBus.PanelOpened("Ranks")
	modal.open()
	Audio.PlayUI("Whoosh")
	-- my own rank in view (the ladder is highest first)
	task.defer(function()
		local row = rows[index].frame
		ladder.CanvasPosition = Vector2.new(0, math.max(0, row.AbsolutePosition.Y - ladder.AbsolutePosition.Y + ladder.CanvasPosition.Y - ladder.AbsoluteSize.Y / 2 + row.AbsoluteSize.Y / 2))
	end)
end
UIBus.RegisterPanel("Ranks", function() if modal.isOpen() then modal.close() end end)
UIBus.OpenRanks.Event:Connect(openRanks)
for _, name in ipairs({ "LiftRank", "LiftTotal", "LiftSquat", "LiftBench", "LiftDeadlift" }) do
	player:GetAttributeChangedSignal(name):Connect(function() if modal.isOpen() then refresh() end end)
end
local tile = SideMenu.Add("Ranks", "Ranks")
tile.Activated:Connect(function() if modal.isOpen() then modal.close() else openRanks() end end)

------------------------------------------------------------------------
-- RANK UP
------------------------------------------------------------------------
local upGui = new("ScreenGui", { Name = "LiftRankUp", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 45, Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = playerGui })
local upRoot = Kit.Root(upGui)
local card = new("Frame", { Name = "Card", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromOffset(420, 250),
	Parent = upRoot })
local upGlow = new("ImageLabel", { Name = "Glow", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 100), Size = UDim2.fromOffset(360, 360),
	Image = UIConfig.SoftGlow, Parent = card })
local upHead = label({ Name = "Head", Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 30), Text = "RANK UP", FontFace = UIFonts.Display, TextSize = 28,
	TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3, Parent = card })
new("UIStroke", { Color = INK, Thickness = 3, Parent = upHead })
local upEmblem = new("ImageLabel", { Name = "Emblem", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 104), Size = UDim2.fromOffset(140, 140),
	ScaleType = Enum.ScaleType.Fit, ZIndex = 2, Parent = card })
local upScale = new("UIScale", { Parent = upEmblem })
local upName = label({ Name = "Rank", Position = UDim2.fromOffset(0, 178), Size = UDim2.new(1, 0, 0, 40), Text = "", FontFace = UIFonts.Display, TextSize = 38,
	TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3, Parent = card })
new("UIStroke", { Color = INK, Thickness = 3.5, Parent = upName })
local upBuff = label({ Name = "Buff", Position = UDim2.fromOffset(0, 220), Size = UDim2.new(1, 0, 0, 22), Text = "", FontFace = UIFonts.Label, TextSize = 17,
	TextColor3 = Color3.fromHex("#FFCA42"), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3, Parent = card })
new("UIStroke", { Color = INK, Thickness = 2.2, Parent = upBuff })

local function busy(): boolean
	local data = ClientData.Get()
	local step = type(data) == "table" and type(data.onboarding) == "table" and tonumber(data.onboarding.tutorialStep) or Onboarding.Done
	return UIBus.MenuOpen or UIBus.MomentOn() or Kit.ModalOpen() or step < Onboarding.Done
end

local showing = false
local waitingUp = nil -- the newest rank-up still to show (several in a row show once, the highest)
local function showRankUp()
	if showing then return end
	showing = true
	while waitingUp do
		local started = os.clock()
		while busy() and os.clock() - started < 120 do task.wait(0.3) end
		local info = waitingUp
		waitingUp = nil
		local rank = LiftRanks.Get(info.to)
		local color = LiftRanks.Color(rank.index)
		local calm = Theme.ReducedMotion()
		UIBus.TopClaim("LiftRankUp", 3, true)
		upHead.Text = if info.first then "YOUR RANK" else "RANK UP"
		upEmblem.Image = rank.image
		upName.Text, upName.TextColor3 = rank.name, color
		upBuff.Text = LiftRanks.BuffText(rank) .. (if rank.gains > 0 then "   ALWAYS ON" else "")
		upGlow.ImageColor3 = color
		for _, text in ipairs({ upHead, upName, upBuff }) do
			text.TextTransparency = 1
			text:FindFirstChildOfClass("UIStroke").Transparency = 1
		end
		upEmblem.ImageTransparency, upGlow.ImageTransparency = 1, 1
		upScale.Scale = if calm then 1 else 2.6
		upEmblem.Rotation = if calm then 0 else -14
		upGui.Enabled = true
		-- the emblem slams in, the glow blooms behind it, then the words
		TweenService:Create(upEmblem, TweenInfo.new(0.12), { ImageTransparency = 0 }):Play()
		TweenService:Create(upScale, TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		TweenService:Create(upEmblem, TweenInfo.new(0.34, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = 0 }):Play()
		Audio.Play2D(if rank.index >= 8 then "HofFanfare" else "TitleUnlocked")
		task.wait(0.22)
		Audio.Play2D("HofBoom")
		upGlow.Size = UDim2.fromOffset(180, 180)
		TweenService:Create(upGlow, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 0.25, Size = UDim2.fromOffset(380, 380) }):Play()
		for _, text in ipairs({ upHead, upName, upBuff }) do
			TweenService:Create(text, TweenInfo.new(0.25), { TextTransparency = 0 }):Play()
			TweenService:Create(text:FindFirstChildOfClass("UIStroke"), TweenInfo.new(0.25), { Transparency = 0 }):Play()
		end
		if not calm then
			upScale.Scale = 1
			task.delay(0.36, function()
				TweenService:Create(upScale, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 2, true), { Scale = 1.06 }):Play()
			end)
		end
		task.wait(if info.first then 3.6 else 3)
		for _, text in ipairs({ upHead, upName, upBuff }) do
			TweenService:Create(text, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
			TweenService:Create(text:FindFirstChildOfClass("UIStroke"), TweenInfo.new(0.3), { Transparency = 1 }):Play()
		end
		TweenService:Create(upEmblem, TweenInfo.new(0.3), { ImageTransparency = 1 }):Play()
		TweenService:Create(upGlow, TweenInfo.new(0.3), { ImageTransparency = 1 }):Play()
		task.wait(0.32)
		upGui.Enabled = false
		UIBus.TopRelease("LiftRankUp")
		Notify.Reward(rank.name, "Open RANKS to see what's next", "trophy", color, nil, "liftrank", function() UIBus.OpenRanks:Fire() end)
	end
	showing = false
end

Remotes.PlayerEvent.OnClientEvent:Connect(function(kind, info)
	if kind == "LiftRankUp" and type(info) == "table" then
		if not waitingUp or (tonumber(info.to) or 0) >= waitingUp.to then
			waitingUp = { to = tonumber(info.to) or 1, first = (waitingUp and waitingUp.first) or info.first == true }
		end
		task.spawn(showRankUp)
	elseif kind == "LiftRankShout" and type(info) == "table" then
		local rank = LiftRanks.Get(info.rank)
		Notify.Toast(string.upper(tostring(info.name)) .. " RANKED UP", rank.name, "trophy", LiftRanks.Color(rank.index), "liftrankshout")
	end
end)
