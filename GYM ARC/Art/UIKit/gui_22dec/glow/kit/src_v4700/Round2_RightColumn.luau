-- The column on the right of the screen, just under Roblox's top bar (owner's UI v2, mockup 01_main_hud; owner's
-- declutter, 14 Oct). It shows ONE CARD at a time: of the cards that want to show, the one with the highest priority
-- (RightColumn.Priority: TAP TO GROW when ready, the posing competition, a coach quest ready to hand in, today's quest,
-- the legend challenge, the coach quest still going, the Growth Spurt progress). The rest wait; every quest is in the
-- Quests window. Small context buttons (Skate outdoors, Photo, Drink shake while you have one) stay above the card.
-- Built in mockup px inside a Kit.Root (it scales with the screen).
--   RightColumn.Add(frame, order, idleOnly, priority?)  idleOnly = true: idle items; "bottom": under them. With a
--                                            priority the frame is a CARD: its own Visible says it wants to show, the
--                                            column decides if it does; frame attribute CardPriority changes the priority
--   RightColumn.Tracker(props)               -> card api { frame, SetTitle, SetCount, SetText, SetProgress, SetFooter }
--                                            (props.priority: a card, default Priority.Daily)
--   RightColumn.Chip(icon, color, order)     -> a boost icon in the row above the stamina bar (HudBottom.Chip)
--   RightColumn.Width                        the column's width (mockup px)
-- Folding (owner, 15 Oct; the left menu's tab, mirrored): the cards sit in a drawer with a small graphite tab (gold
-- chevron) on its left edge, vertically centred on them. A tap slides the drawer right (X only, 0.25 s Quad Out) until
-- only the tab is left at the screen edge; the chevron points left while folded, right while open. Folded, a card that
-- becomes ready (a quest to hand in, TAP TO GROW, a posing round: priority >= Priority.CoachReady) shows a red dot on the
-- tab that pulses once. The choice is saved (settings.rightCollapsed). On a machine the drawer folds by itself (and its
-- tab hides when it would touch the weight panel); getting off brings the player's own choice back.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(script.Parent.Parent.Theme)
local Kit = require(script.Parent.Parent.Kit)
local UIBus = require(script.Parent.Parent.UIBus)
local Loadline = require(script.Parent.Parent.Loadline) -- (16 Dec GUI pass r4: the fold tab + pager on the HUD plate)
local Layout = require(script.Parent.Parent.Layout) -- (12 Nov: size reactions write in the one per-frame layout step)

local New, Colors = Theme.New, Theme.Colors

local RightColumn = {}

local WIDTH = 164  -- mockup px (compact cards; 28 Nov HUD-6: 176 -> 164)
local TOP = 8      -- (22 Dec, GUI redo round 2: the growth card is in the top-right corner, the event tile left of it)
local EDGE = 12
RightColumn.Width = WIDTH
RightColumn.Priority = { GrowReady = 100, Posing = 95, CoachReady = 80, Daily = 50, Legend = 40, Coach = 20, Grow = 10, GrowProgress = 89 }

local column, always, idle, bottom
local drawer, tab, tabIcon, tabDot
local TAB = Vector2.new(24, 29)  -- mockup px (the left menu's tab); its touch area is bigger (see below)
local TAB_GAP = 1 -- (28 Nov HUD-9: docked to the card, like the left grid's tab)
local collapsedChoice = false     -- what the player chose (saved)
local training = UIBus.Training
local pickCard
local nextCardButton
local eligibleCount = 0
local cardOverhang = 0
local cardHeight = 70 -- (17 Dec r4) the shown card's height: the pager glyph sits in its bottom-right corner
local boardOpen = false -- (3 Dec, owner: the TOP leaderboard opened over these cards) folded while it's open
local function isFolded(): boolean
	return boardOpen or collapsedChoice
end
local changed = Instance.new("BindableEvent")
RightColumn.Changed = changed.Event -- fires when the column's size changes (notifications follow it)

local function container(name, order, parent)
	return New("Frame", {
		Name = name,
		LayoutOrder = order,
		Size = UDim2.fromOffset(WIDTH, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = parent or column,
	}, { Theme.List(Enum.FillDirection.Vertical, "S", Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Top) })
end

local function ensure()
	if column then return column end
	local gui = Theme.ScreenGui({ Name = "RightColumn", DisplayOrder = 3, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	local root = Kit.Root(gui)
	-- the drawer: the cards and the tab on its left edge slide together
	drawer = New("Frame", {
		Name = "Drawer",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -EDGE, 0, TOP),
		Size = UDim2.fromOffset(WIDTH, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = root,
	})
	column = New("Frame", {
		Name = "Column",
		Size = UDim2.fromOffset(WIDTH, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = drawer,
	}, { Theme.List(Enum.FillDirection.Vertical, "S", Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Top) })
	-- the tab: graphite, a gold chevron; the button is 44 px wide for the thumb, the visible tab inside it is TAB
	tab = New("TextButton", { Name = "Tab", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(0, 11, 0, 0), Size = UDim2.fromOffset(40, 38), Visible = false, ZIndex = 12, Parent = drawer }) -- (17 Dec r3) docked on the card (the plate art sits ~6 px inside each frame)
	local face = New("Frame", { Name = "Face", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(TAB.X, TAB.Y),
		BackgroundTransparency = 1, ZIndex = 13, Parent = tab })
	require(script.Parent.Parent.GlowHud).Plate(face)
	Theme.BindPress(tab)
	tabIcon = New("TextLabel", { Name = "Arrow", Text = "›", Font = Enum.Font.ArialBold, TextSize = 24,
		TextColor3 = Colors.Text, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 15, Parent = face })
	tabIcon:SetAttribute("KeepFont", true)
	tabIcon:SetAttribute("KeepColor", true)
	tabDot = New("Frame", { Name = "Dot", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 2, 0, 2), Size = UDim2.fromOffset(10, 10),
		BackgroundColor3 = Colors.Red, Visible = false, ZIndex = 3, Parent = face }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIStroke", { Color = Colors.Text, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		New("UIScale", { Name = "Pulse" }),
	})
	tab.Activated:Connect(function()
		RightColumn.SetCollapsed(not collapsedChoice, true)
	end)
	-- (12 Nov) the column's size used to re-lay out the drawer (its PARENT: Size / AutomaticSize) inside the column's own
	-- AbsoluteSize event, which re-entered it. Now it only marks the layout dirty; it runs once in the next frame's step.
	local function relayout() RightColumn.Layout(false) end
	column:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Layout.Dirty(relayout) end)
	Kit.OnTopbar(function()
		RightColumn.Layout(false)
		changed:Fire()
	end)
	task.spawn(function()
		local ClientData = require(ReplicatedStorage.Shared.ClientData)
		local data = ClientData.Get()
		if data and data.settings and data.settings.rightCollapsed == true then
			collapsedChoice = true
			RightColumn.Layout(false)
		end
	end)
	always = container("Always", 1)
	local middle = New("Frame", { Name = "Middle", LayoutOrder = 3, Size = UDim2.fromOffset(WIDTH, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = column },
		{ Theme.List(Enum.FillDirection.Vertical, "S", Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Top) })
	idle = container("Idle", 1, middle)
	bottom = container("Bottom", 2, middle) -- always shown (the Growth Spurt card)

	-- big screens step aside: the genetics screen and the full-width screens (UIBus.CoverGuis)
	local playerGui = gui.Parent
	local geneticsUp = false
	-- (prompt 53) and while the tutorial runs (only the tutorial on screen); it fades back in when the tutorial ends
	local tutorialHid = false
	-- (owner, 26 Oct: "show the first rebirth goal early") during the tutorial the column shows only its bottom part (the
	-- GROWTH SPURT card); the idle cards (quest, daily, photo) fade in when it ends
	-- (14 Dec, owner: the Growth Spurt card was missing while nothing was open) a window's screen counts as covering only
	-- while that window is really open: a Kit window whose screen was left enabled after it closed no longer hides the column
	local function coverOpen(): boolean
		for _, name in ipairs(UIBus.CoverGuis) do
			local g = playerGui:FindFirstChild(name)
			if g and g:IsA("ScreenGui") and g.Enabled and g:GetAttribute("Prewarming") ~= true then
				local modal = nil
				for _, m in ipairs(Kit.Modals) do if m.gui == g then modal = m break end end
				if modal == nil or modal.isOpen() then return true end
			end
		end
		return false
	end
	-- (18 Dec, owner on a phone squat rack: "screen is so packed") while lifting the column steps aside: the lifter stays
	-- big with only the lift controls. It peeks for a moment when the player sits down and when the Growth Spurt card's
	-- words change (a muscle group fills: "LEGS FULL · TRAIN CHEST"), never for the % ticking up each rep. Not in the
	-- tutorial (its Goal step points at the card).
	local peekUntil = 0
	local wasLifting = false
	local function liftHidden(): boolean
		local lifting = Players.LocalPlayer:GetAttribute("OnMachine") == true
		if lifting and not wasLifting then peekUntil = os.clock() + 3 end
		wasLifting = lifting
		return lifting and os.clock() > peekUntil and not UIBus.InTutorial()
	end
	do
		local seen = {}
		local function watch(d: Instance)
			if d:IsA("TextLabel") and not seen[d] then
				seen[d] = true
				d:GetPropertyChangedSignal("Text"):Connect(function()
					local t = d.Text
					if t == "" or string.match(t, "^[%d%.%s%%]+$") then return end
					if Players.LocalPlayer:GetAttribute("OnMachine") == true then peekUntil = os.clock() + 3 end
				end)
			end
		end
		for _, d in ipairs(bottom:GetDescendants()) do watch(d) end
		bottom.DescendantAdded:Connect(watch)
	end
	local function refreshCovered()
		local tutorial = UIBus.InQuietStart() -- (29 Oct: the idle cards wait for the first Growth Spurt)
		gui.Enabled = not geneticsUp and not UIBus.MenuOpen and not coverOpen() and not liftHidden()
		if tutorial then
			tutorialHid = true
			idle.Visible = false
		elseif tutorialHid then
			tutorialHid = false
			idle.Visible = true
			Theme.Fade(idle, true, 0.4)
		end
	end
	-- (hidden behind the main menu: MenuClient raises UIBus.MenuOpen when it starts, which can be after this runs)
	UIBus.MenuClosed.Event:Connect(refreshCovered)
	task.spawn(function() while true do task.wait(2) refreshCovered() end end) -- (29 Oct: the quiet start ends with Spurt 1)
	task.spawn(function()
		while true do
			task.wait(0.4)
			refreshCovered()
		end
	end)
	UIBus.GeneticsVisible.Event:Connect(function(visible)
		geneticsUp = visible
		refreshCovered()
	end)
	local function watchCover(child)
		if child:IsA("ScreenGui") and table.find(UIBus.CoverGuis, child.Name) then
			child:GetPropertyChangedSignal("Enabled"):Connect(refreshCovered)
			refreshCovered()
		end
	end
	for _, child in ipairs(playerGui:GetChildren()) do watchCover(child) end
	playerGui.ChildAdded:Connect(watchCover)

	UIBus.TrainingChanged.Event:Connect(function(active)
		training = active
		pickCard()
	end)
	idle:GetPropertyChangedSignal("Visible"):Connect(function() pickCard() end)
	Players.LocalPlayer:GetAttributeChangedSignal("TopTilesExtraHeight"):Connect(function() RightColumn.Layout() end)
	return column
end

-- Places the drawer open or folded (and the tab and its dot). animate: slide (0.25 s Quad Out, X only).
local lastReady = false
local layoutToken = 0
function RightColumn.Layout(animate: boolean?)
	if not drawer then return end
	local folded = isFolded()
	-- folded: the cards go off the right edge; the tab's right side sits EDGE px from the edge
	local x = if folded then WIDTH + TAB_GAP - EDGE else -EDGE
	local extra = Players.LocalPlayer:GetAttribute("TopTilesExtraHeight") or 0
	local goal = UDim2.new(1, x, 0, TOP + math.ceil(extra / math.max(Kit.Scale(), 0.01)))
	-- (owner, 1 Nov: "when collapsed, u can still see some parts of the frame") the cards' edge, glow and anything past a
	-- phone's safe area stayed on screen: folded, the cards hide once the slide is done (the drawer keeps its height, so
	-- the tab stays where it is); opening shows them before it slides in
	layoutToken += 1
	local token = layoutToken
	if folded then
		if column.Visible then
			Layout.Set(drawer, "AutomaticSize", Enum.AutomaticSize.None)
			Layout.Set(drawer, "Size", UDim2.fromOffset(WIDTH, math.max(column.AbsoluteSize.Y / math.max(Kit.Scale(), 0.01), 48)))
		end
		task.delay(if animate then 0.26 else 0, function()
			if token == layoutToken then column.Visible = false end
		end)
	elseif not column.Visible then
		column.Visible = true
		drawer.AutomaticSize = Enum.AutomaticSize.Y
		drawer.Size = UDim2.fromOffset(WIDTH, 0)
	end
	if animate then
		Theme.Tween(drawer, { Position = goal }, 0.25, Enum.EasingStyle.Quad)
		else
		Layout.Set(drawer, "Position", goal)
		
	end
	Layout.Set(tab, "Visible", eligibleCount > 0 and not boardOpen and folded) -- (22 Dec: no "-" on the open card; a folded one still opens)
	-- (17 Dec GUI pass group 2 r4, both reviewers: "the > and - buttons read detached") open, the fold control is a glyph INSIDE
	-- the card's top-right corner (no plate of its own) and the pager a glyph in its bottom-right corner; folded, the tab keeps its plate
	-- (18 Dec growth card rebuild, ChatGPT target) open, the fold and next controls are small kit plates (24x24) inside the card's right edge, one over the other
	Layout.Set(tab, "Position", UDim2.fromOffset(if folded then 0 else WIDTH - 2, if folded then 0 else -1))
	tabIcon.Parent.Size = if folded then UDim2.fromOffset(TAB.X, TAB.Y) else UDim2.fromOffset(24, 24)
	tabIcon.Text = if folded then "‹" else "−"
	if nextCardButton then
		nextCardButton.Visible = not folded and eligibleCount > 1
		nextCardButton.AnchorPoint = Vector2.new(1, 1)
		nextCardButton.Position = UDim2.new(0, WIDTH - 2, 0, 68)
		local pf = nextCardButton:FindFirstChild("Face")
		if pf then
			pf.Size = UDim2.fromOffset(24, 24)
			-- (look E) on the growth card the arrow stands at the end of the bar, without a plate of its own
			local onStrip = false
			for _, card in ipairs(column:GetDescendants()) do
				if card:GetAttribute("GlowStrip") then
					local seen = true
					local up: Instance? = card
					while up and up ~= column do
						if up:IsA("GuiObject") and not up.Visible then seen = false end
						up = up.Parent
					end
					onStrip = onStrip or seen
				end
			end
			if onStrip then nextCardButton.Position = UDim2.new(0, WIDTH + 2, 0, if require(script.Parent.Parent.Glow).Screen().phone then 75 else 80) end
			for _, name in ipairs({ "panel", "ring" }) do
				local piece = pf:FindFirstChild(name, true)
				if piece then piece.Visible = not onStrip end
			end
		end
	end
	if not folded then tabDot.Visible = false end
	changed:Fire()
end

-- the player's choice (save = remember it: settings.rightCollapsed)
function RightColumn.SetCollapsed(value: boolean, save: boolean?)
	ensure()
	if collapsedChoice == value then return end
	collapsedChoice = value
	if save then
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		local action = remotes and remotes:FindFirstChild("PlayerAction")
		if action then action:FireServer("SetSettings", { rightCollapsed = value }) end
	end
	RightColumn.Layout(true)
end
function RightColumn.SetBoardOpen(on: boolean)
	ensure()
	if boardOpen == on then return end
	boardOpen = on
	RightColumn.Layout(true)
end
function RightColumn.IsCollapsed(): boolean
	return isFolded()
end

-- (22 Dec) screen px of the left edge of what shows here (the card, or the fold tab), nil when nothing does
function RightColumn.CardLeft(): number?
	if not column then return nil end
	local gui = column:FindFirstAncestorOfClass("ScreenGui")
	if not gui or not gui.Enabled or eligibleCount == 0 or boardOpen then return nil end
	if isFolded() then return tab.AbsolutePosition.X + tab.AbsoluteSize.X - TAB.X * Kit.Scale() - 4 end
	return column.AbsolutePosition.X - cardOverhang * Kit.Scale()
end

-- folded and a card became ready: the red dot, one pulse
local function noticeReady(ready: boolean)
	if ready and not lastReady and tabDot and isFolded() then
		tabDot.Visible = true
		local pulse = tabDot:FindFirstChild("Pulse")
		if pulse then
			pulse.Scale = 1
			Theme.Tween(pulse, { Scale = 1.6 }, 0.18)
			task.delay(0.18, function() Theme.Tween(pulse, { Scale = 1 }, 0.3, Theme.Motion.Bounce) end)
		end
	end
	lastReady = ready
end

-- Root-relative y (mockup px) of the column's bottom edge.
function RightColumn.Bottom()
	ensure()
	return TOP + column.AbsoluteSize.Y / Kit.Scale()
end

-- One card at a time: each card sits in its own slot; only the slot of the card that wants to show (its Visible) with
-- the highest CardPriority is shown.
local cards = {} -- card frame -> its slot
local idleCards = {}
local dailyTracker: GuiObject? = nil

function RightColumn.QuestCardHeight(): number
	local height = if dailyTracker then dailyTracker.AbsoluteSize.Y / Kit.Scale() else 0
	return if height > 1 then math.ceil(height) else 46
end
local function RightColumnRelayout() RightColumn.Layout(false) end
-- (owner, 26 Nov: "only the main one shows, players cannot see the other ones") when several cards want to show, a
-- small "< 1/3 >" pager under the card steps through them; a new top card brings the page back to it.
local chosen, lastTop
local function wanting()
	local list = {}
	for card in pairs(cards) do
		local available = (not training or card.Name == "Strip") and (not idleCards[card] or idle.Visible or card:GetAttribute("ShowDuringQuietStart") == true)
		if available and card.Visible then table.insert(list, card) end
	end
	table.sort(list, function(a, b)
		local pa, pb = a:GetAttribute("CardPriority") or 0, b:GetAttribute("CardPriority") or 0
		if pa ~= pb then return pa > pb end
		return a.Name < b.Name
	end)
	return list
end
local function step(dir: number)
	local list = wanting()
	if #list < 2 then return end
	local at = table.find(list, chosen) or 1
	chosen = list[(at - 1 + dir) % #list + 1]
	pickCard()
end
local function makePager()
	if nextCardButton or not drawer then return end
	local button = New("TextButton", {
		Name = "NextCard", Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(40, 44), ZIndex = 12,
		Visible = false, Parent = drawer,
	})
	local plate = New("Frame", { Name = "Face", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0),
		Size = UDim2.fromOffset(TAB.X, TAB.Y), ZIndex = 13, Parent = button })
	require(script.Parent.Parent.GlowHud).Plate(plate)
	local face = New("TextLabel", {
		Name = "Arrow", Text = "›", Font = Enum.Font.ArialBold, TextSize = 24, TextColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1), ZIndex = 15, Parent = plate,
	})
	face:SetAttribute("KeepFont", true)
	face:SetAttribute("KeepColor", true)
	button.Activated:Connect(function() step(1) end)
	nextCardButton = button
end
pickCard = function()
	local list = wanting()
	local top = list[1]
	if top ~= lastTop then chosen, lastTop = nil, top end
	local best = (chosen and table.find(list, chosen)) and chosen or top
	for card, slot in pairs(cards) do slot.Visible = card == best end
	if best then best:SetAttribute("Pager", #list > 1 or nil) end -- (the card keeps room for the ">" plate)
	local topPriority = top and (top:GetAttribute("CardPriority") or 0) or 0
	noticeReady(top ~= nil and topPriority >= RightColumn.Priority.CoachReady)
	makePager()
	eligibleCount = #list
	cardOverhang = if best then math.max(0, best.Size.X.Offset - WIDTH) else 0
	cardHeight = if best and best.Size.Y.Offset > 0 then best.Size.Y.Offset else 70
	if drawer then Layout.Dirty(RightColumnRelayout) end
end

-- Parent `frame` into the column; lower `order` sits higher. `idleOnly` = true: idle items; "bottom": the bottom ones.
-- With a `priority` it is a card (one card at a time, see above).
-- (prompt 46, owner 22 Oct: "only TODAY'S QUEST, then TAP TO GROW under it. Nothing else stacked there.") Anything else
-- asked for is kept out of the column (its script can still change it; it just never shows).
RightColumn.Allowed = { DailyTracker = true, Strip = true, LaunchTracker = true, LiftOffTracker = true, -- (3 Dec: the LIFT-OFF countdown, MaxOutClient)
	 -- (prompt 90: the launch countdown)
		PosingToast = true, -- (owner, 7 Nov: "<name> won the Local Show!" for 3 s, ShowResultCard.Toast; never in the middle)
	NextGoal = true, -- (10 Nov, fix prompt part 3: the NEXT GOAL chip with GO TO, NextGoalClient)
	XmasGoal = true } -- (7 Dec, WINTER LIFTS phase 2: the WINTER GOAL card, AdventClient; on top only when a trade is READY)
RightColumn.Priority.NextGoal = 60 -- (10 Nov: over today's quest, under a quest to hand in / the posing show / TAP TO GROW)
function RightColumn.Add(frame, order, idleOnly, priority: number?)
	ensure()
	if not RightColumn.Allowed[frame.Name] then
		frame.Parent = nil
		return frame
	end
	local parent = idleOnly == "bottom" and bottom or (idleOnly and idle or always)
	if priority then
		local slot = New("Frame", { Name = frame.Name .. "Slot", LayoutOrder = order or 1, Size = UDim2.fromOffset(WIDTH, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, Visible = false, Parent = always })
		if frame:GetAttribute("CardPriority") == nil then frame:SetAttribute("CardPriority", priority) end
		frame.Parent = slot
		cards[frame] = slot
		if frame.Name == "DailyTracker" then dailyTracker = frame end
		idleCards[frame] = idleOnly == true
		frame:GetPropertyChangedSignal("Visible"):Connect(pickCard)
		frame:GetAttributeChangedSignal("CardPriority"):Connect(pickCard)
		frame:GetAttributeChangedSignal("ShowDuringQuietStart"):Connect(pickCard)
		pickCard()
		return frame
	end
	frame.LayoutOrder = order or 1
	frame.Parent = parent
	return frame
end

-- A tracker card (mockup 01: "DAILY QUESTS  1/3", a line of text, a green bar with "34/50" in it).
-- props: { title, color (bar), order, idleOnly, icon? (an icon name before the title), iconColor?, name?,
--          clickable? (the card is a button: api.Activated), priority? (default Priority.Daily) }
-- Compact (owner, 14 Oct): a small title row, one or two lines of text, a thin bar.
function RightColumn.Tracker(props)
	ensure()
	local card = Theme.Panel({ Name = props.name or "Tracker", Piece = "calm_hud", Size = UDim2.fromOffset(WIDTH, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Clickable = props.clickable }, {
		New("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 5) }), -- (28 Nov MAP-4: card ~18% shorter)
		Theme.List(Enum.FillDirection.Vertical, 1, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top),
	})
	local head = New("Frame", { Name = "Head", LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Parent = card })
	local titleX = 0
	if props.icon then
		require(script.Parent.Parent.Pieces).Icon(props.icon, props.iconColor or Colors.Text, { Size = UDim2.fromOffset(13, 13), Position = UDim2.fromOffset(0, 1), Parent = head })
		titleX = 17
	end
	-- (owner, 23 Oct, chrome reset: clean italic words, no stroke; gold only on the count and the bar)
	local title = Kit.Text({ Name = "Title", Text = props.title or "", Font = "Title", KeepItalic = true, Stroke = false, TextSize = 12, Upper = true, Position = UDim2.fromOffset(titleX, 0),
		Size = UDim2.new(1, -titleX - 44, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
	local count = Kit.Text({ Name = "Count", Text = "", Font = "Number", TextSize = 12, TextColor3 = Colors.Gold, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 44, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, Parent = head })
	local text = Kit.Text({ Name = "Text", LayoutOrder = 2, Text = "", Font = "Strong", TextSize = 10, TextColor3 = Color3.fromHex("#E9E3E5"), Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
	New("UISizeConstraint", { MaxSize = Vector2.new(math.huge, 28), Parent = text }) -- (two lines at most)
	local barRow = New("Frame", { Name = "BarRow", LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Parent = card })
	-- (owner's final kit: progress is teal; a gold tracker keeps its gold)
	local barColor = (props.color == Colors.Gold) and Colors.Gold or Colors.Teal
	local barFrame, setBar, fill = Kit.Bar(barColor, { Size = UDim2.new(1, 0, 0, 11), Position = UDim2.fromOffset(0, 2), Parent = barRow }, { outline = 1 })
	-- (16 Dec, GUI pass, ChatGPT HUD concept) a segmented gauge: 10 dark notches across the bar, over the fill
	for k = 1, 9 do
		New("Frame", { Name = "Notch", BorderSizePixel = 0, BackgroundColor3 = Color3.fromHex("#090B0D"), BackgroundTransparency = 0.15,
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(k / 10, 0, 0, 1), Size = UDim2.new(0, 2, 1, -2), ZIndex = 20, Parent = barFrame })
	end
	local footer = Kit.Text({ Name = "Footer", LayoutOrder = 4, Text = "", Font = "Body", TextSize = 10, TextColor3 = Colors.Muted, Visible = false,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
	RightColumn.Add(card, props.order or 2, props.idleOnly, props.priority or RightColumn.Priority.Daily)
	local api = { frame = card, title = title, text = text, count = count, Activated = props.clickable and card.Activated or nil }
	function api.SetTitle(_, value) title.Text = value end
	function api.SetCount(_, value) count.Text = value or "" end
	function api.SetText(_, value)
		text.Text = value or ""
		text.Visible = (value or "") ~= ""
	end
	-- fraction 0..1 (nil hides the bar) and the numbers in it ("34/50")
	function api.SetProgress(_, fraction, label)
		barRow.Visible = fraction ~= nil
		if fraction then setBar(fraction) end -- (the bar shows no numbers in this kit; the count is in the header)
	end
	function api.SetFooter(_, value)
		footer.Text = value or ""
		footer.Visible = (value or "") ~= ""
	end
	function api.SetColor(_, color)
		local gloss = fill:FindFirstChild("Gloss")
		if gloss then gloss.Color = Kit.Metal(color == Colors.Gold and Colors.Gold or Colors.Teal) end
	end
	return api
end

-- A boost icon (smoothies, the shake, rush hour, server boost): it lives in the row above the stamina bar now.
function RightColumn.Chip(icon: string, color: Color3, order: number?)
	return require(script.Parent.Parent.HudBottom).Chip(icon, color, order)
end

-- Show or hide the whole column.
function RightColumn.SetVisible(visible)
	local c = ensure()
	c:FindFirstAncestorOfClass("ScreenGui").Enabled = visible
end

return RightColumn
