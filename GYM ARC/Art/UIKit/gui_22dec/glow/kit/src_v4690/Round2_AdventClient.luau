local function run()
-- AdventClient (26 Nov; 27 Nov: Christmas Strongman): the CHRISTMAS window (two tabs: REWARDS = the Candy Cane Shop,
-- CALENDAR = the 24-day advent calendar), the present reveal, the CHRISTMAS pill and the CANDY CANES counter on the top
-- bar. AdventService pays everything; rules, rewards and the shop: Config/Advent. Only shown while Advent.Active (Studio:
-- Workspace TestChristmas = true, AdventTestDay = N). It never opens by itself: the pill gets a red dot when a present
-- is ready. No ViewportFrames: presents and items are icon tiles / pictures.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Advent = require(Shared.Config.Advent)
local Boosts = require(Shared.Config.Boosts)
local ClientData = require(Shared.ClientData)
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local Pieces = require(Shared.UI.Pieces)
local Notify = require(Shared.UI.Notify)
local TopBar = require(Shared.UI.TopBar)
local Audio = require(Shared.Audio)
local UIConfig = require(Shared.Config.UI)
local XmasFX = require(Shared.VFX.XmasFX)
local UIBus = require(Shared.UI.UIBus)
local New, Colors = Theme.New, Theme.Colors

-- (8 Dec, owner: "everything always change when my resolution change") FIT HELPERS. localHeight = a frame's height in its
-- own units (a 100-unit ruler inside it measures the scale), onResize = run now and on every size change, fitText = the
-- words shrink to their box and never spill out of it.
local function localHeight(frame: GuiObject): number
	local ruler = frame:FindFirstChild("FitRuler") or (frame.Parent and frame.Parent:FindFirstChild("FitRuler"))
	if not ruler then
		ruler = Instance.new("Frame")
		ruler.Name = "FitRuler"
		ruler.BackgroundTransparency = 1
		ruler.Size = UDim2.fromOffset(0, 100)
		-- (a frame with a list / grid layout would stack the ruler as a row: it measures from the parent, same scale)
		ruler.Parent = if frame:FindFirstChildWhichIsA("UIGridStyleLayout") then frame.Parent else frame
	end
	local ppu = ruler.AbsoluteSize.Y / 100
	return if ppu > 0 then frame.AbsoluteSize.Y / ppu else 0
end
local function onResize(frame: GuiObject, fn)
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(fn) end)
	task.defer(fn)
end
local function fitText(label, max: number, min: number?, wrap: boolean?)
	if not label or not label:IsA("TextLabel") and not label:IsA("TextButton") then return end
	label.TextScaled = true
	label.TextWrapped = wrap ~= false
	local c = label:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
	c.MaxTextSize, c.MinTextSize = max, min or 9
	c.Parent = label
end

local CANE_IMAGE = "rbxassetid://106741575929115"
local BOX_COLORS = { Color3.fromHex("#E8343C"), Color3.fromHex("#2FA35A"), Color3.fromHex("#3F7FE0"), Color3.fromHex("#9B59D0") }
local GOLD = Color3.fromHex("#F2B51F")
local GREEN = Color3.fromHex("#4BD37B")
local W, H = 640, 476 --[[ (29 Nov calendar review: +24 for the footer row) ]]
-- (28 Nov, VFX review) how loud each rarity's effects are: XmasFX.Burst tier (rings, sparkles, a gold wash for legendary)
local TIER = { Common = 1, Rare = 1, Epic = 2, Legendary = 3 }
local PRESENT_ART = { Epic = "rbxassetid://77756202102001", Legendary = "rbxassetid://99986850900433", Final = "rbxassetid://93487622925972" }
-- (7 Dec, owner: "all the logos look same and even the high day ones look same as the day 1 ones") the gifts build up
-- toward Christmas, each tier its own material: red paper (1-6), frosted ice (8-13), candy stripes (15-20), faceted
-- crystal with a gold ribbon (21-23; the owner's favourite); the big days are their own: 7 purple, 14 gold, 24 the stack
local GIFT_TIERS = { "rbxassetid://111284911206074", "rbxassetid://89545461518203", "rbxassetid://107285800687821", "rbxassetid://117881387772373" }
local function dayArt(day: number): (string, number)
	if day >= 24 then return PRESENT_ART.Final, 5 end
	if day == 7 then return PRESENT_ART.Epic, 2 end
	if day == 14 then return PRESENT_ART.Legendary, 3 end
	local tier = if day <= 6 then 1 elseif day <= 13 then 2 elseif day <= 20 then 3 else 4
	return GIFT_TIERS[tier], tier
end

-- (7 Dec, phase 2: the Climb tab opened with empty steps the first time, the pictures still loading) every picture the
-- window shows is fetched at join: shop + climb items, the presents, the Star Present prize icons. ImageLabels, not
-- bare ids (a bare id string makes PreloadAsync fail at once without fetching, LoadingScreen 29 Nov).
task.spawn(function()
	local ids, seen = {}, {}
	local function add(id) if type(id) == "string" and id ~= "" and not seen[id] then seen[id] = true table.insert(ids, id) end end
	add(CANE_IMAGE)
	-- (v12c) the cane pack slabs' tier art: a first fetch of a new image can come back blank, so fetch them at join
	add("rbxassetid://88787690136424") add("rbxassetid://92287095867559") add("rbxassetid://124496836344443") add("rbxassetid://88004561154309")
	-- (v12h) the cane row's new art (slabs, snow, value plate, gift box)
	for _, id in ipairs({ 74339273088042, 74859149306788, 109559279338926, 78906466700981, 95564322197294, 123244635177626, 121488784888175, 95766442197354, 137201280687163, 108638840518730, 122600196960797, 111528915090123, 116983247375888 }) do add("rbxassetid://" .. id) end
	add("rbxassetid://74745709929233") -- the Blizzard snowflake (BlizzardClient chip, WINTER LIFTS card, boost pill)
	for _, list in ipairs({ Advent.Shop or {}, Advent.Climb or {}, Advent.Saturday or {} }) do for _, it in ipairs(list) do add(it.image) end end
	add("rbxassetid://124004657230547") add("rbxassetid://100331900688423") -- (the SATURDAY showcase's light + rays)
	for _, id in pairs(PRESENT_ART) do add(id) end
	for _, id in ipairs(GIFT_TIERS) do add(id) end
	if type(Advent.Present) == "table" then
		for _, r in ipairs(Advent.Present.Rewards or {}) do local b = r.item and Boosts.ById[r.item] add(b and b.icon) end
	end
	local list = {}
	for _, id in ipairs(ids) do local img = Instance.new("ImageLabel") img.Image = id table.insert(list, img) end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
	player:SetAttribute("XmasArtLoaded", #list)
	-- (tested: downloaded is not enough; a picture on a hidden page still came up blank for a moment the first time the
	-- tab was opened, until it was first drawn) keep each one drawn at 1 px, all but invisible, so it's ready on screen
	local warm = Instance.new("ScreenGui")
	warm.Name = "XmasArtWarm"
	warm.ResetOnSpawn = false
	warm.DisplayOrder = -10
	for i, img in ipairs(list) do
		img.BackgroundTransparency = 1
		img.ImageTransparency = 0.98
		img.Size = UDim2.fromOffset(1, 1)
		img.Position = UDim2.fromOffset(i - 1, 0)
		img.Parent = warm
	end
	warm.Parent = player:WaitForChild("PlayerGui")
end)

while not Advent.Active(player) do task.wait(5) end
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Advent", 60) :: RemoteEvent
local data = ClientData.Get()

local function xmas()
	local x = type(data.xmas) == "table" and data.xmas or {}
	return x, type(x.claimed) == "table" and x.claimed or {}
end
local function canesNow(): number return tonumber((xmas()).canes) or 0 end
local function owns(id: string): boolean
	local x = xmas()
	return type(x.unlocks) == "table" and x.unlocks[id] == true
end
local function wearing(item): boolean
	if item.kind == "hat" then return require(Shared.Config.Seasonal).Worn(data, item.id) end -- (6 Dec: per-item off table)
	return type(data.alter) == "table" and data.alter.variant == item.id
end

local function rewardText(r): string
	if r.name then return string.upper(r.name) end
	if r.coins then return Kit.Format(r.coins) .. " COINS" end
	if r.item then
		local b = Boosts.ById[r.item]
		return (r.n or 1) .. "x " .. string.upper(b and b.name or r.item)
	end
	if r.dna then return r.dna .. " DNA TOKEN" .. (r.dna > 1 and "S" or "") end
	return "A PRESENT"
end

local function rewardIcon(r): string
	if r.unlock then return "trophy" end
	if r.coins then return "coin" end
	if r.item then return "cup-soda" end
	if r.dna then return "sparkles" end
	return "gift"
end

local function boxColor(day: number): Color3
	return Advent.Rewards[day].big and GOLD or BOX_COLORS[(day - 1) % #BOX_COLORS + 1]
end

local function caneRow(text: string, size: number, props)
	local row = New("Frame", props, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	row.BackgroundTransparency = 1
	New("ImageLabel", { Name = "Cane", Image = CANE_IMAGE, BackgroundTransparency = 1, LayoutOrder = 1, Size = UDim2.fromOffset(size, size), Parent = row })
	local label = Kit.Text({ Name = "Text", Text = text, Font = "Title", TextSize = size - 4, LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, size), Parent = row })
	return row, label
end

local function shake(gui)
	local base = gui.Position
	task.spawn(function()
		for _, dx in ipairs({ -5, 5, -4, 4, -2, 2, 0 }) do
			gui.Position = base + UDim2.fromOffset(dx, 0)
			task.wait(0.035)
		end
		gui.Position = base
	end)
end

local function hm(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	return string.format("%dh %02dm", seconds // 3600, (seconds % 3600) // 60)
end

------------------------------------------------------------------------
-- Top bar: CHRISTMAS pill (red dot = a present to open) and the CANDY CANES counter
------------------------------------------------------------------------
local pill = TopBar.AddPill("Advent", "Advent")
-- (6 Dec, owner screenshot "what is this??") no CANDY CANES counter on the top bar any more: on a phone it ran past the
-- left row and covered the TOP tile, and a cane with "0" told a kid nothing. The count is in the CHRISTMAS window (the
-- Have pill); canes that fly up go to the XMAS tile.
-- (6 Dec, owner later: "the xmas buttons and stuff and candycanes disappeared") the count is back, on the XMAS tile itself:
-- a candy cane + the number in place of the word, so it can never cover another button
local caneMark
local function showCanes(text: string)
	local label = pill.label
	if not label then return end
	local none = text == "0" or text == ""
	label.Text = if none then "XMAS" else text -- (no canes yet: the tile keeps its word; a lone "0" read as a stray number)
	local word = text == "TRADE!" or text == "OPEN!" or string.find(text, ":", 1, true) ~= nil -- (a word, no cane beside it)
	if caneMark then caneMark.Visible = not none and not word end
	if none or word then return end
	if not caneMark then
		caneMark = Instance.new("ImageLabel")
		caneMark.Name = "Cane"
		caneMark.BackgroundTransparency = 1
		caneMark.Image = CANE_IMAGE
		caneMark.ScaleType = Enum.ScaleType.Fit
		caneMark.SizeConstraint = Enum.SizeConstraint.RelativeYY
		caneMark.Size = UDim2.fromScale(1.25, 1.25)
		caneMark.AnchorPoint = Vector2.new(1, 0.5)
		caneMark.ZIndex = label.ZIndex + 1
		caneMark.Parent = label
		local function place() caneMark.Position = UDim2.new(0.5, -math.floor(label.TextBounds.X / 2) - 1, 0.5, 0) end
		label:GetPropertyChangedSignal("TextBounds"):Connect(place)
		place()
	end
end
local canes = setmetatable({ setLabel = function(_, text) showCanes(text) end }, { __index = function(_, key)
	if key ~= "widget" then return nil end
	local tiles = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("TopTiles")
	return tiles and tiles:FindFirstChild("TopAdvent", true)
end })

local modal
local tiles = {}
local cards = {}
local refresh, paintShop, paintSaturday

-- (6 Dec, WINTER LIFTS; kid sims: a bar that moves on EVERY rep kept 95% of kids feeling the event at 60 s vs 64%
-- with cane pops alone) a thin cane bar along the XMAS tile's bottom edge, filling toward the next cane
-- (AdventService sets the player attribute CaneRing 0-1 on every rep)
local ringBar, setRing
local ringToken = 0
local function paintRing()
	local widget = canes.widget
	if not widget then return end
	if not ringBar or ringBar.Parent ~= widget then
		ringBar, setRing = Kit.Bar(Color3.fromHex("#E8343C"), { Name = "CaneRing", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 2),
			Size = UDim2.new(0.78, 0, 0, 7), ZIndex = 8, Parent = widget }, { outline = 1 })
	end
	local value = tonumber(player:GetAttribute("CaneRing")) or 0
	setRing(value)
	-- (7 Dec, owner's phone test: an empty dark pill hung under the XMAS tile) the bar shows only for a moment after a rep
	-- moved it, and never empty
	ringBar.Visible = value > 0
	ringToken += 1
	local token = ringToken
	task.delay(2.5, function()
		if token == ringToken and ringBar then ringBar.Visible = false end
	end)
end
player:GetAttributeChangedSignal("CaneRing"):Connect(paintRing)

-- (7 Dec, blind noob test: "what's the reward I'm grinding for?") the XMAS tile shows the GOAL: canes / the next
-- reward's price ("5/40") and the tile's picture becomes that reward (the Santa hat); gold + the red dot when you
-- can trade. (A separate picture on the corner overlapped the number on a phone-size tile.)
local tileArt -- the tile's own gift picture, put back when there's no goal
local function goalItem()
	for _, it in ipairs(Advent.Shop) do
		if not owns(it.id) then return it end
	end
	-- (7 Dec, phase 2) then the Blizzard Climb's next step
	for _, it in ipairs(Advent.Climb or {}) do
		if not owns(it.id) then return it end
	end
	return nil
end
-- (7 Dec, phase 2: the HUD goal) a WINTER GOAL card in the right column (the kit's tracker card, one card at a time by
-- priority): the next reward's name, canes / price and a gold bar; READY + a higher priority when you can trade; a tap
-- opens the window on that reward's tab. Its own touch: the reward itself breaks out of the card's top-right corner.
-- Only after the tutorial, and only once you have canes (the blind noob test: canes mean nothing before the first lift).
local RightColumn = require(Shared.UI.RightColumn)
local goalCard = RightColumn.Tracker({ name = "XmasGoal", title = "Winter goal", color = Colors.Gold, icon = "gift", iconColor = GOLD,
	order = 2, idleOnly = true, clickable = true, priority = 45 })
goalCard.frame.Visible = false
goalCard.title.Size = UDim2.new(1, -17 - 40, 1, 0) -- (the reward picture sits where the count was; the numbers go in the footer)
goalCard.count.Visible = false
local goalPic = New("ImageLabel", { Name = "Reward", BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, 8, 0, 4), Size = UDim2.fromOffset(40, 40), ZIndex = 8, Parent = goalCard.frame:FindFirstChild("Head") })
local goalShown = nil
local tutorialOver = false
UIBus.AfterTutorial(function() tutorialOver = true end)
local function paintGoal(goal, have: number)
	goalShown = goal
	local show = tutorialOver and goal ~= nil and have > 0 and not (UIBus.FeatureLocked and UIBus.FeatureLocked("Events")) -- (15 Dec: events at GS6)
	goalCard.frame.Visible = show
	if not show then return end
	local ready = have >= goal.price
	goalCard:SetText(string.upper(goal.name))
	goalCard:SetProgress(math.clamp(have / goal.price, 0, 1))
	goalCard:SetFooter(if ready then "READY! Tap to trade" else Kit.Format(have) .. " / " .. Kit.Format(goal.price) .. " Candy Canes")
	goalCard.frame:SetAttribute("CardPriority", if ready then 85 else 45)
	local footer = goalCard.frame:FindFirstChild("Footer")
	if footer then footer.TextColor3 = if ready then GOLD else Colors.Muted end
	goalPic.Image = goal.image or CANE_IMAGE
	goalPic.Visible = true
end

local function paintTop()
	local x, claimed = xmas()
	local have = tonumber(x.canes) or 0
	local goal = goalItem()
	local canTrade = goal ~= nil and have >= goal.price
	-- (7 Dec, owner's phone test: "79/40" + the cane ran out of the tile) the tile holds the cane + your count only (the
	-- WINTER GOAL card shows count / price); TRADE! when you can trade
	-- (22 Dec, rating) a present to open says OPEN!, and the last hour before the next one counts down on the tile
	local waiting = Advent.ReadyCount(claimed) > 0
	local left = math.floor(tonumber(Advent.SecondsToNext()) or 0)
	canes:setLabel(if waiting then "OPEN!" elseif left > 0 and left <= 3600 then string.format("%d:%02d", left // 60, left % 60)
		elseif have <= 0 then "0" elseif canTrade then "TRADE!" else Kit.Format(have))
	if pill.label then pill.label.TextColor3 = if canTrade then GOLD else Colors.Text end
	pill:SetDot(Advent.ReadyCount(claimed) > 0 or canTrade)
	local widget = canes.widget
	local picture = widget and widget:FindFirstChild("Picture", true)
	if picture and picture:IsA("ImageLabel") then
		if tileArt == nil then tileArt = picture.Image end
		picture.Image = if have > 0 and goal and goal.image then goal.image else tileArt
	end
	paintRing()
	paintGoal(goal, have)
end

------------------------------------------------------------------------
-- The window: tabs, REWARDS page, CALENDAR page
------------------------------------------------------------------------
local selectTab
modal = Kit.Modal({ name = "Christmas", title = "Christmas", icon = "gift", width = W, height = H, displayOrder = 27,
	onOpen = function() refresh() paintShop() end })
-- (7 Dec, owner on a real phone: the header sat under the top bar and the bottom row was cut off) the window shrinks to
-- the room under the top bar (a margin kept), never past 0.6; it's sized from the screen every time it changes
do
	local panel = modal.panel
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	local fitScale = New("UIScale", { Name = "PhoneFit", Parent = panel })
	local root = panel.Parent and panel.Parent.Parent
	local function fit()
		if not root then return end
		local s = Kit.Scale()
		local screenH = if root.AbsoluteSize.Y > 0 then root.AbsoluteSize.Y / s else Kit.Base.Y
		local room = screenH - Kit.UnderTopbar(root) - 16
		local need = (H + Kit.HeaderExtra) * Kit.PanelScale
		fitScale.Scale = math.clamp(room / need, 0.6, 1)
		player:SetAttribute("XmasFit", fitScale.Scale)
	end
	Kit.OnTopbar(fit)
	if root then root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit) end
	task.defer(fit)
end

local pages = {}
local tabRow
-- (7 Dec, WINTER LIFTS phase 2) + CLIMB (the Blizzard Climb) and PRESENT (the Frost Present)
tabRow, selectTab = Kit.Tabs({ { id = "Rewards", text = "Rewards" }, { id = "Climb", text = "Climb" }, { id = "Present", text = "Present" },
	{ id = "Saturday", text = "Saturday" }, { id = "Calendar", text = "Calendar" } }, function(id)
	for name, page in pairs(pages) do page.Visible = name == id end
end, { Name = "Tabs", Size = UDim2.fromOffset(0, 32), Parent = modal.body })
local function page(name: string)
	local f = New("Frame", { Name = name, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 1, -42),
		Visible = name == "Rewards", Parent = modal.body })
	pages[name] = f
	return f
end
local rewardsPage, calendarPage = page("Rewards"), page("Calendar")
local function openTab(id: string)
	-- (6 Dec: Advent funnel step 3, deferred so "calendar opened" goes first)
	if id == "Rewards" then task.defer(function() game:GetService("ReplicatedStorage").Remotes.PlayerAction:FireServer("ShopEvent", { event = "AdventShopOpened" }) end) end
	selectTab(id)
	for name, p in pairs(pages) do p.Visible = name == id end
end

-- REWARDS: what you have, then one card per shop item (big picture, big name, one line, the price / WEAR)
-- (27 Nov review) what you have: a pill on the tab row, top right, on both tabs
-- (7 Dec, phase 2: four tabs filled the tab row) the pill and the days-left line moved up into the title bar
-- (7 Dec, owner: the Christmas pills "look very bad") the Christmas colours for the kit badges below
local XMAS_RED, XMAS_GREEN = Color3.fromHex("#D7263A"), Color3.fromHex("#1E9E4C")
local havePill = New("Frame", { Name = "Have", BackgroundColor3 = XMAS_GREEN, AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -50, 0, -46), ZIndex = 5, Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, Parent = modal.body }, {
	New("UICorner", { CornerRadius = UDim.new(1, 0) }),
})
-- (a kit badge: lit top, lip, near-black edge, gloss; was a flat see-through pill with a thin gold ring)
Kit.Badge(havePill, XMAS_GREEN, { z = 5, edge = 2.5 })
local haveRow, haveLabel = caneRow("0", 24, { Name = "Row", Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, Parent = havePill })
New("UIPadding", { Name = "Inset", PaddingLeft = UDim.new(0, 15), PaddingRight = UDim.new(0, 16), Parent = haveRow }) -- (8 Dec: on the row, so the pill's gloss spans the whole pill)
-- (27 Nov review round 3) on the CALENDAR tab the pill shows the next present instead of the canes
-- (27 Nov review round 4) how long the event has left, between the tabs and the pill
local endsLabel = Kit.Text({ Name = "Ends", Text = "", Font = "Title", TextSize = 16, TextColor3 = Color3.fromRGB(205, 205, 215), AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.fromOffset(176, -46), Size = UDim2.fromOffset(130, 34), ZIndex = 5, Parent = modal.body })
local haveGift = Pieces.Icon("gift", GOLD, { Name = "Gift", Size = UDim2.fromOffset(22, 22), LayoutOrder = 0, Visible = false, Parent = haveRow })
-- (7 Dec, owner: "put a OPEN ALL button") 2+ presents ready: OPEN ALL beside the READY! pill (in place of the days-left
-- line). One request; the server opens every ready day (AdventService claimAll) and saves once.
local openAll = Kit.Button("Green", "OPEN ALL", { Name = "OpenAll", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -50, 0, -46), ZIndex = 6,
	Visible = false, Parent = modal.body }, { width = 118, height = 34, textSize = 15, icon = "gift" })
local claimingAll = false
openAll.Activated:Connect(function()
	if claimingAll then return end
	claimingAll = true
	openAll.Visible = false
	Audio.PlayUI("Click")
	remote:FireServer("ClaimAll")
	task.delay(4, function() claimingAll = false end) -- (no answer = nothing was ready; the button can come back)
end)
local cardRow = New("Frame", { Name = "Cards", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 1, -46), -- (7 Dec: -46 leaves room for the packs' value tags)
	Parent = rewardsPage }, {
	New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }),
})
-- (6 Dec, WINTER LIFTS) HOW: the event's one explainer card again (WinterLiftsClient)
-- (in the tab row right of the tabs: at the bottom it covered the first cane pack on phones)
-- (7 Dec, phase 2: four tabs now) HOW? sits at the end of the tab row itself
local howButton = Kit.Button("Quiet", "HOW?", { Name = "How", LayoutOrder = 99, ZIndex = 3, Parent = tabRow },
	{ width = 62, height = 32, textSize = 14 })
howButton.Activated:Connect(function()
	Audio.PlayUI("Click")
	player:SetAttribute("OpenWinterLifts", nil)
	player:SetAttribute("OpenWinterLifts", os.clock())
end)
-- (4 Dec, owner: "create the new products") the cane packs + the Holiday Pass, small priced buttons on the right of the bottom line;
-- a tap opens Roblox's own purchase prompt (the same as the Store)
do
	local MarketplaceService = game:GetService("MarketplaceService")
	local Monetization = require(Shared.Config.Monetization)
	local packRow = New("Frame", { Name = "Packs", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 38), Parent = rewardsPage }, { -- (v12h: the mock's taller slabs)
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }),
	})
	-- (v12h, owner's ChatGPT mock 8 Dec: "chatgpt said this look better") the mock's look on our slabs: heavy italic words with a
	-- thick outline, the Robux hex tinted in the button's own colour, a big cane, snow caps (ChatGPT art) on chosen corners
	local CA = Kit.CaneArt12
	-- (v12i, owner's v2 target) the row sits on a dark navy panel with a thin glowing blue border
	if CA and CA.panel then
		New("ImageLabel", { Name = "PacksPanel12", BackgroundTransparency = 1, Image = CA.panel, ScaleType = Enum.ScaleType.Slice,
			SliceCenter = CA.panelRect, SliceScale = 0.42, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 7),
			Size = UDim2.new(1, 14, 0, 50), ZIndex = 0, Parent = rewardsPage })
	end
	local function caneDress(slab, tint, glow)
		local content = slab:FindFirstChild("Content")
		if not content then return end
		for _, n in ipairs({ "Text", "Price" }) do
			local t = content:FindFirstChild(n)
			if t then
				local f = t.FontFace
				t.FontFace = Font.new(f.Family, Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
			end
		end
		local rbx = content:FindFirstChild("Robux")
		if rbx and tint then rbx.ImageColor3 = tint rbx:SetAttribute("KeepColor", true) end
		local function thick()
			for _, n in ipairs({ "Text", "Price" }) do
				local t = content:FindFirstChild(n)
				local s = t and t:FindFirstChild("TextStroke")
				if s then s.Thickness = math.max(2, t.TextSize * 0.15) end
			end
		end
		slab:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(thick) end)
		task.delay(0.1, thick)
		-- (v12i, owner's v2 target: no snow) a soft neon line along the bottom edge, in the button's own colour
		if glow and CA and CA.glowLine then
			New("ImageLabel", { Name = "Glow12", BackgroundTransparency = 1, Image = CA.glowLine, ImageColor3 = glow, ScaleType = Enum.ScaleType.Stretch,
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(0.82, 0, 0, 12),
				ZIndex = (slab.ZIndex or 1) + 3, Parent = slab })
		end
	end
	for order, key in ipairs({ "Canes150", "Canes500", "Canes1600" }) do
		local product = Monetization.ProductByKey[key]
		if product and product.id then
			-- (v12, owner: "slightly taller ... blade ball style buttons but less slanted") the half-slant ChatGPT slab, blue
			-- (v12c, owner: "dont make all the blue button colors the same ... more candy cane = more superior color and also put
			-- candy cane icon on the left side") blue / purple / hot pink, the cane picture before the amount, small gaps; the
			-- earlier button draws over the later one so a value word reaching past its right edge stays on top
			local tier = ({ Canes150 = "BlueCane", Canes500 = "PurpleCane", Canes1600 = "PinkCane" })[key] or "BlueCane"
			local button = Kit.Slab(tier, { Name = key, LayoutOrder = order, ZIndex = 10 - order * 2,
				Size = UDim2.fromOffset(({ Canes150 = 132, Canes500 = 136, Canes1600 = 148 })[key] or 136, 38), Parent = packRow }, -- (v12h: the mock's size)
				{ text = "+" .. Kit.Format(product.canes), robux = product.price, textScale = 0.5, icon = "gift", iconScale = 1.5 })
			caneDress(button, ({ Canes150 = Color3.fromHex("#6FD2FF"), Canes500 = Color3.fromHex("#D9A6FF"), Canes1600 = Color3.fromHex("#FF9AD2") })[key],
				({ Canes150 = Color3.fromHex("#7FDBFF"), Canes500 = Color3.fromHex("#E1A2FF"), Canes1600 = Color3.fromHex("#FF8AD0") })[key])
			local caneIcon = button:FindFirstChild("Content") and button.Content:FindFirstChild("Icon")
			if caneIcon and caneIcon:IsA("ImageLabel") then
				caneIcon.Image, caneIcon.ImageColor3 = CANE_IMAGE, Color3.new(1, 1, 1)
				caneIcon.ImageRectOffset, caneIcon.ImageRectSize = Vector2.zero, Vector2.zero
				caneIcon:SetAttribute("KeepColor", true)
				caneIcon.ScaleType = Enum.ScaleType.Fit
			end
			-- (7 Dec, founder + owner OK) honest value labels: canes per Robux vs the 150 pack, worked out from the config (never typed in)
			local base = Monetization.ProductByKey.Canes150
			if key ~= "Canes150" and base and base.canes and product.canes then
				local pct = math.floor(((product.canes / product.price) / (base.canes / base.price) - 1) * 20 + 0.5) * 5
				if pct > 0 then
					local best = key == "Canes1600"
					local holder = New("Folder", { Name = "Value10", Parent = button })
					-- (v12, owner: "the 10% bonus and 30% best value to not have any frame and instead have glow and rainbow conveyor
					-- text animation vfx and the texts should be at like the top right corner 65% outside the frame to the top and 25%
					-- outside frame to the right") no plate: heavy italic words, a soft glow, the rainbow conveyor (Kit.ConveyorText)
					-- (a box pinned to the corner; inside it a plain copy of the words carries the glow, since Roblox's text glow
					-- (UIShadow, Text mode) does not draw on words that have an outline; the outlined rainbow words sit on top)
					-- (v12h, owner's mock) on a dark slanted plate with a thin glowing edge, on the top edge right of centre, 25% over the button
					-- (v12i, owner's v2 target) a solid coloured slanted plate (green +10%, purple +30%) above the button, its bottom
					-- tucked just over the button's top edge
					local vbox = New("Frame", { Name = "ValueBox", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -2),
						Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 20, Parent = holder })
					if CA then -- (the plate is the box's sibling: inside it, AutomaticSize grew the box round the plate forever)
						local plate = New("ImageLabel", { Name = "Plate12", BackgroundTransparency = 1, Image = if best then (CA.platePurple or CA.plate) else (CA.plateGreen or CA.plate),
							ScaleType = Enum.ScaleType.Slice, SliceCenter = CA.plateRect2 or CA.plateRect, SliceScale = 23 / (CA.plateH2 or CA.plateH),
							AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -1), Size = UDim2.fromOffset(40, 23), ZIndex = 19, Parent = holder })
						local function fitPlate()
							local sc, g = 1, vbox.Parent
							while g and g:IsA("GuiBase2d") do local u = g:FindFirstChildOfClass("UIScale") if u then sc *= u.Scale end g = g.Parent end
							plate.Size = UDim2.fromOffset(math.floor(vbox.AbsoluteSize.X / math.max(sc, 0.01)) + 28, 23)
						end
						vbox:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitPlate)
						task.defer(fitPlate)
					end
					local vtext = "+" .. pct .. "% " .. (best and "BEST VALUE" or "BONUS")
					local glowInk = if best then Color3.fromHex("#FFD43B") else Color3.fromHex("#8CFF3A")
					local glowCopy = Kit.Text({ Name = "GlowCopy", Text = vtext, Font = "Chunky", TextSize = 14, TextColor3 = glowInk,
						Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 9, Parent = vbox })
					glowCopy:SetAttribute("AllowSmall", true)
					glowCopy:SetAttribute("KeepColor", true)
					glowCopy.Visible = false -- (v12i: the words sit on a plate now, no glow behind them)
					local vtag = Kit.Text({ Name = "ValueTag", Text = vtext, Font = "Chunky", TextSize = 14,
						TextColor3 = Color3.new(1, 1, 1), Size = UDim2.fromOffset(0, 20),
						AutomaticSize = Enum.AutomaticSize.X, ZIndex = 10, Parent = vbox })
					vtag:SetAttribute("AllowSmall", true)
					vtag:SetAttribute("KeepColor", true)
					local f = vtag.FontFace
					vtag.FontFace = Font.new(f.Family, Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
					glowCopy.FontFace = vtag.FontFace
					for _, s0 in ipairs(glowCopy:GetChildren()) do if s0:IsA("UIStroke") then s0:Destroy() end end
					New("UIStroke", { Name = "TextStroke", Color = Color3.fromHex("#101019"), Thickness = 2, LineJoinMode = Enum.LineJoinMode.Round, Parent = vtag })
					-- (v12i, owner 8 Dec: "make the +30% BEST VALUE rainbow conveyor effect animation") +30% runs the Kit rainbow
					-- (the same as CUSTOM LIFT VFX; still under Reduced Motion); +10% BONUS is bold yellow-gold on its green plate
					if best and Kit.ConveyorText then Kit.ConveyorText(vtag) else vtag.TextColor3 = Color3.fromHex("#FFE14A") end
					vtag.TextStroke.Thickness = 2.4
					local okS, sh = pcall(Instance.new, "UIShadow")
					if okS and sh then
						pcall(function()
							sh.Name = "Glow12"
							sh.Color = if best then Color3.fromHex("#FFD43B") else Color3.fromHex("#8CFF3A")
							sh.Transparency = 0
							sh.BlurRadius = UDim.new(0, 12)
							sh.Spread = UDim2.fromOffset(3, 3)
							sh.Offset = UDim2.new()
							sh.Mode = Enum.ApplyShadowMode.Text -- (the glow hugs the letters)
						end)
						sh.Parent = glowCopy
						local core = sh:Clone() -- (a tight inner layer + the wide soft one: one alone is too faint to read)
						core.Name, core.BlurRadius, core.Spread = "Glow12b", UDim.new(0, 5), UDim2.fromOffset(1, 1)
						core.Parent = glowCopy
					end
				end
			end
			button.Activated:Connect(function()
				Audio.PlayUI("Click")
				pcall(function() MarketplaceService:PromptProductPurchase(player, product.id) end)
			end)
		end
	end
	local pass = Monetization.PassByKey.HolidayPass
	if pass and pass.id then
		local holiday = Kit.Slab("GoldCane", { Name = "HolidayPass", LayoutOrder = 9, Size = UDim2.fromOffset(176, 38), Parent = packRow },
			{ text = "HOLIDAY PASS x2", robux = pass.price, textScale = 0.45 }) -- (v12h: the mock's gold slab + snow top-right)
		caneDress(holiday, Color3.fromHex("#FFB52E"), Color3.fromHex("#FFE58A"))
		local function refreshPass() holiday.Visible = player:GetAttribute("Pass_HolidayPass") ~= true end
		player:GetAttributeChangedSignal("Pass_HolidayPass"):Connect(refreshPass)
		refreshPass()
		holiday.Activated:Connect(function()
			Audio.PlayUI("Click")
			pcall(function() MarketplaceService:PromptGamePassPurchase(player, pass.id) end)
		end)
	end
	-- (owner, 7 Dec: "GIFT option for every gamepass and product") GIFT a cane pack or the Holiday Pass to a player in this
	-- server: the shared kit picker (Shared/UI/GiftPicker) with a chip per item; the server does the rest (PassSocialService)
	-- (v12h) every slab is as wide as its own words (the mock's tight fill); when the row is wider than the window, the whole
	-- row scales down together (one UIScale), never a clipped word
	task.defer(function()
		local rowScale = New("UIScale", { Name = "Fit12", Parent = packRow })
		local busy = false
		local function fitRow()
			if busy then return end
			busy = true
			local sc, g = 1, packRow
			while g and g:IsA("GuiBase2d") do local u = g:FindFirstChildOfClass("UIScale") if u then sc *= u.Scale end g = g.Parent end
			if sc <= 0 then busy = false return end
			-- (v12k, owner 8 Dec: "our one needs to be taller") the mock's height / width per slab (measured on the owner's v2
			-- target, bottom row); the words shrink to fit their slab (Shrink12) instead of widening it; the row fills the panel
			local RATIO = { Canes150 = 0.306, Canes500 = 0.301, Canes1600 = 0.276, HolidayPass = 0.225, GiftPacks = 0.44 }
			local total, n = 0, 0
			for _, b in ipairs(packRow:GetChildren()) do
				local c = b:IsA("GuiObject") and b.Visible and b:FindFirstChild("Content")
				if c then
					local h = b.Size.Y.Offset
					local width = math.floor(h / (RATIO[b.Name] or 0.3))
					b.Size = UDim2.fromOffset(width, h)
					local shrink = c:FindFirstChild("Shrink12") or New("UIScale", { Name = "Shrink12", Parent = c })
					-- (v12n) Kit.Slab now keeps Content centred itself (a UIScale shrinks about the AnchorPoint), so nothing to do here
					local w = 0
					for _, x in ipairs(c:GetChildren()) do if x:IsA("GuiObject") and x.Visible then w += x.AbsoluteSize.X / (sc * shrink.Scale) + 4 end end
					local k = math.clamp((width - h * 0.46) / math.max(w, 1), 0.55, 1) -- (v12n: 0.46, a little air before the slanted ends)
					if math.abs(shrink.Scale - k) > 0.01 then shrink.Scale = k end
					total += width
					n += 1
				end
			end
			total += math.max(0, n - 1) * 5
			local room = packRow.Parent.AbsoluteSize.X / (sc / rowScale.Scale)
			local s = math.clamp(room / math.max(total, 1), 0.6, 1.8)
			rowScale.Scale = s
			packRow.Size = UDim2.new(1 / s, 0, 0, 38)
			-- (v12k) the taller row + the value plates over it need room: the reward cards shrink as one (Room12, centred,
			-- their own layout untouched) and the navy panel follows the row's height
			local cards = rewardsPage:FindFirstChild("Cards")
			if cards then
				local H = rewardsPage.AbsoluteSize.Y / (sc / rowScale.Scale)
				local k = math.clamp((H - math.ceil(64 * s + 6)) / math.max(H - 46, 1), 0.7, 1)
				local room = cards:FindFirstChild("Room12") or New("UIScale", { Name = "Room12", Parent = cards })
				room.Scale = k
				cards.AnchorPoint, cards.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 0)
			end
			local pnl = rewardsPage:FindFirstChild("PacksPanel12")
			if pnl then pnl.Size = UDim2.new(1, 14, 0, math.ceil(38 * s + 12)) end
			busy = false
		end
		packRow.Parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(fitRow) end)
		for _, b in ipairs(packRow:GetChildren()) do
			if b:IsA("GuiObject") then b:GetPropertyChangedSignal("Visible"):Connect(function() task.defer(fitRow) end) end
		end
		task.delay(0.2, fitRow)
		task.delay(1.5, fitRow)
	end)
	local GiftPicker = require(Shared.UI.GiftPicker)
	local giftChoices = {}
	for _, key in ipairs({ "Canes150", "Canes500", "Canes1600" }) do
		local p = Monetization.ProductByKey[key]
		if p and GiftPicker.Can("product", key) then table.insert(giftChoices, { kind = "product", key = key, label = "+" .. Kit.Format(p.canes), width = 84 }) end
	end
	if GiftPicker.Can("pass", "HolidayPass") then table.insert(giftChoices, { kind = "pass", key = "HolidayPass", label = "Holiday Pass", width = 124 }) end
	if #giftChoices > 0 then
		-- (v12d, founder: the blue pill was a different style from the Store's gift tiles) the same kit gift tile, row height
		-- (v12h, owner's mock) GIFT is a blue slab with the red gift box (this row only)
		local giftPacks = Kit.Slab("BlueSquare", { Name = "GiftPacks", LayoutOrder = 10, Size = UDim2.fromOffset(84, 38), Parent = packRow },
			{ text = "GIFT", textScale = 0.45, icon = "gift", iconScale = 1.45 })
		caneDress(giftPacks, nil, Color3.fromHex("#7FDBFF"))
		local gi = giftPacks:FindFirstChild("Content") and giftPacks.Content:FindFirstChild("Icon")
		if gi and gi:IsA("ImageLabel") and CA then
			gi.Image, gi.ImageColor3 = CA.gift, Color3.new(1, 1, 1)
			gi.ImageRectOffset, gi.ImageRectSize = Vector2.zero, Vector2.zero
			gi.ScaleType = Enum.ScaleType.Fit
			gi:SetAttribute("KeepColor", true)
		end
		giftPacks.Activated:Connect(function()
			Audio.PlayUI("Click")
			GiftPicker.Open(giftChoices[1].kind, giftChoices[1].key, { choices = giftChoices, back = function() modal.open() end })
		end)
	end
end

-- (7 Dec, owner: "i think these should have boosts") every cane item's boost while worn, as ONE label line under its name:
-- skins Config/Alters.SkinPerks, auras Config/Auras.Perks, wearables Config/Seasonal effect (the same numbers the server uses)
local BOOST_INK = Color3.fromHex("#FFD36B")
local function boostText(item): string?
	local text
	if item.kind == "skin" then
		local p = require(ReplicatedStorage.Shared.Config.Alters).SkinPerks[item.id]
		text = p and p.text
	elseif item.kind == "aura" then
		local p = require(ReplicatedStorage.Shared.Config.Auras).Perks[item.id]
		text = p and p.text
	else
		local s = require(ReplicatedStorage.Shared.Config.Seasonal).ById[item.id]
		text = s and s.effect
	end
	return text and string.upper(text) or nil
end
for order, item in ipairs(Advent.Shop) do
	local color = Color3.fromHex(item.color)
	-- (27 Nov, owner's shop recording + ChatGPT/Gemini review) the top item is the hero: a wider card and a frost shimmer
	-- (10 Dec: one card left after the Pass items moved out = one centred hero card; never a divide by 0)
	local share = if #Advent.Shop <= 1 then 0.46 elseif item.top then 0.38 else (1 - 0.38) / (#Advent.Shop - 1)
	local card = Theme.Panel({ Name = item.id, Piece = item.top and "hud_box_gold" or "hud_box", LayoutOrder = order,
		Size = UDim2.new(share, -9, 1, 0), Parent = cardRow })
	local tint = color
	local bg = item.bg and Color3.fromHex(item.bg) or color:Lerp(Color3.new(), 0.6)
	-- (8 Dec, resolution fix) RESERVED ROWS, from the card's BOTTOM: button 12-56, description / canes bar 62-80, boost
	-- 84-104, the name over it; the picture fills the rest from the top. Offsets from the bottom: no screen size can push a
	-- row under the button (they were placed from the top before, so a shorter card slid them under it).
	local hasBoost = boostText(item) ~= nil
	local nameTop = (if hasBoost then 106 else 86) + 26
	local picTop = item.top and 4 or 14
	local picBottom = nameTop - 14 -- (the name sits on the picture's foot, as before)
	local pic
	if item.image then
		-- the art is a cut-out (no square box): it stands on a soft glow in the item's own colour, like the top shops' items
		local stage = New("Frame", { Name = "Stage", BackgroundColor3 = bg, Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -(6 + picBottom - 8)),
			ClipsDescendants = true, Parent = card }, {
			New("UICorner", { CornerRadius = UDim.new(0, 10) }),
			New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.75, 0.35), NumberSequenceKeypoint.new(1, 1) }) }),
		})
		New("ImageLabel", { Name = "Glow", Image = UIConfig.SoftGlow, ImageColor3 = tint, ImageTransparency = item.top and 0 or 0.35,
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, (picTop - picBottom) / 2),
			Size = UDim2.fromOffset(item.top and 250 or 200, item.top and 250 or 200), Parent = card })
		pic = New("ImageLabel", { Name = "Picture", Image = item.image, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, picTop),
			Size = UDim2.new(1, -4, 1, -(picTop + picBottom)), Parent = card })
		if item.top then
			for i = 1, 9 do
				local s = 3 + (i % 3) * 2
				New("Frame", { Name = "Mote", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.25, AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(s, s), Position = UDim2.fromScale((i * 0.37) % 1, (i * 0.61) % 1), ZIndex = 2, Parent = stage },
					{ New("UICorner", { CornerRadius = UDim.new(1, 0) }) }):SetAttribute("Seed", i)
			end
			New("Frame", { Name = "Shimmer", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = stage }, {
				New("UIGradient", { Rotation = 25, Offset = Vector2.new(-1.2, 0), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.38, 1), NumberSequenceKeypoint.new(0.5, 0.86), NumberSequenceKeypoint.new(0.62, 1), NumberSequenceKeypoint.new(1, 1) }) }),
			})
		end
	else
		pic = Kit.IconTile(item.icon, color, 110, { Name = "Picture", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 24), Parent = card })
	end
	-- (27 Nov, owner's shop recording) a rarity tag on the picture, like the top simulator shops
	local rarity = item.rarity and Advent.Rarity[item.rarity]
	if rarity then
		-- (7 Dec, owner: "RARE EPIC LEGENDARY frames look placeholder too") the kit's finished rarity tag
		Kit.RarityTag(string.upper(item.rarity), rarity.color, { Name = "Rarity", Position = UDim2.fromOffset(6, 4), Size = UDim2.fromOffset(0, 18), ZIndex = 5, Parent = card },
			{ textSize = 11, star = item.top, top = item.top, pad = 7 })
		if item.top then
			New("ImageLabel", { Name = "ChipGlow", Image = UIConfig.SoftGlow, ImageColor3 = rarity.color, ImageTransparency = 0.35, BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(52, 13), Size = UDim2.fromOffset(150, 56), ZIndex = 4, Parent = card })
		end
	end
	-- (7 Dec: with a boost line the name sits one row higher, on the picture's foot, so the canes bar keeps its place)
	local nameLabel = Kit.Text({ Name = "Name", Text = string.upper(item.name), Font = "Display", TextSize = 22, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, -nameTop), Size = UDim2.new(1, -10, 0, 26), ZIndex = 4, Parent = card })
	fitText(nameLabel, 22, 13, false)
	local boost = boostText(item)
	if boost then
		Kit.Tag(boost, BOOST_INK, { Name = "Boost", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -104), Size = UDim2.fromOffset(0, 20), ZIndex = 4, Parent = card },
			{ textSize = 13 })
	end
	local lineText = Kit.Text({ Name = "Line", Text = item.line, Font = "Text", TextSize = 14, TextColor3 = Colors.Muted, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, -80), Size = UDim2.new(1, -10, 0, 18), Parent = card })
	fitText(lineText, 14, 9) -- (8 Dec: a long description shrinks into its row; it ran under the WEARING button)
	-- (6 Dec, WINTER LIFTS) your canes toward it (study: every top event shows a bar with a count), in place of the line
	local progress, setProgress = Kit.Bar(color, { Name = "Progress", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -80),
		Size = UDim2.new(1, -28, 0, 18), Parent = card }, { text = true, textSize = 12, outline = 1.5 })
	local button, label = Kit.Button("Gold", tostring(item.price), { Name = "Buy", AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12), Parent = card }, { width = 150, height = 44, textSize = 22 })
	local cane = New("ImageLabel", { Name = "Cane", Image = CANE_IMAGE, BackgroundTransparency = 1, LayoutOrder = 1, Size = UDim2.fromOffset(24, 24), Parent = button })
	cards[item.id] = { card = card, button = button, label = label, cane = cane, pic = pic, line = lineText, progress = progress, setProgress = setProgress }
	button.Activated:Connect(function()
		if owns(item.id) then
			Audio.PlayUI("Click")
			remote:FireServer(wearing(item) and "TakeOff" or "Wear", item.id)
		elseif canesNow() >= item.price then
			Audio.PlayUI("Click")
			remote:FireServer("Buy", item.id)
		else
			Audio.Denied()
			shake(card)
			Notify.Reward("NEED " .. (item.price - canesNow()) .. " MORE", "Every lift gives Candy Canes. BLIZZARD = 3x!", "gift", Colors.Muted)
		end
	end)
end

------------------------------------------------------------------------
-- (7 Dec, WINTER LIFTS phase 2) CLIMB: the BLIZZARD CLIMB (Config/Advent.Climb). Its own idea: a climb you can SEE. Three
-- ice steps rising left to right, each item standing on its step, the CROWN on the top one; along the bottom one ALTITUDE
-- bar (the canes you have + the steps you own, out of the whole climb) with a flag at each step.
------------------------------------------------------------------------
local ICE = Color3.fromHex("#9FE3FF")
-- (the crown's picture until its model's photo is in: Config/Advent.Climb image)
local climbPage, presentPage = page("Climb"), page("Present")
local climbCards = {}
local CLIMB_TOTAL = 0
for _, it in ipairs(Advent.Climb or {}) do CLIMB_TOTAL += it.price end
local function climbWearing(item): boolean
	if item.kind == "aura" then return type(data.auras) == "table" and data.auras.equipped == item.id end
	return wearing(item)
end
Kit.Text({ Name = "Head", Text = "THE BLIZZARD CLIMB", Font = "Display", TextSize = 24, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(6, 0), Size = UDim2.new(0.6, 0, 0, 28), Parent = climbPage })
Kit.Text({ Name = "Sub", Text = "Three steps above the shop. Every lift climbs.", Font = "Text", TextSize = 13, TextColor3 = Colors.Muted,
	TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(6, 28), Size = UDim2.new(0.6, 0, 0, 16), Parent = climbPage })
-- (8 Dec, resolution fix) the header keeps its own band (title, line, Winter Legend); the steps start under it
-- (8 Dec, owner on this tab: "this look awful") THE CLIMB, rebuilt to the paintover target (Art/WinterLegend/climb_redesign):
-- a solid frosty page, three EQUAL cards with the prize on a lit snow stage, STEP ribbons, states you read at a glance (next
-- goal glows, later steps are dimmed with a lock), chevrons 1 -> 2 -> 3, and one altitude track under the cards.
local CLIMB_GOLD = Color3.fromHex("#F2B51F")
-- (8 Dec kit pass) the kit's own art, never coded pills: the selected-card soft glow (store-design's HeroSoftGlow 9-slice),
-- the flat kit tile + bar (GYM ARC/Art/UIKit/flat_8dec/ids.md)
local KIT_GLOW = { id = "rbxassetid://81131895241307", rect = Rect.new(72, 72, 184, 184), extra = 100, slice = 0.9 } -- (Play check: 78/0.7 hid most of the glow behind the card)
local KIT_TILE = { id = "rbxassetid://130962253255554", rect = Rect.new(100, 100, 156, 156) }
local KIT_BAR = { id = "rbxassetid://77405234312948", rect = Rect.new(300, 127, 724, 129) }
local function kitImage(art, props)
	props.BackgroundTransparency = 1
	props.Image = art.id
	props.ScaleType = Enum.ScaleType.Slice
	props.SliceCenter = art.rect
	return New("ImageLabel", props)
end
local function reducedMotion(): boolean
	local ok, on = pcall(function() return Theme.ReducedMotion and Theme.ReducedMotion() end)
	return ok and on == true
end
Theme.Panel({ Name = "Backing", Piece = "hud_box", Position = UDim2.fromOffset(-4, -4), Size = UDim2.new(1, 8, 1, 6), ZIndex = 0, Parent = climbPage })
local steps = New("Frame", { Name = "Steps", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 1, -96), Parent = climbPage })
local CLIMB_N = #(Advent.Climb or {})
local CUM = {} -- canes needed to reach each step on the altitude track
do
	local sum = 0
	for i, it in ipairs(Advent.Climb or {}) do sum += it.price CUM[i] = sum end
end
for i, item in ipairs(Advent.Climb or {}) do
	local color = Color3.fromHex(item.color)
	local bg = item.bg and Color3.fromHex(item.bg) or color:Lerp(Color3.new(), 0.6)
	local col = New("Frame", { Name = item.id, BackgroundTransparency = 1, Position = UDim2.new((i - 1) / CLIMB_N, 11, 0, 11),
		Size = UDim2.new(1 / CLIMB_N, -22, 1, -11), Parent = steps })
	-- the NEXT goal's frame glow (ice; gold on the top step), shown by paintClimb
	local focusColor = if item.top then CLIMB_GOLD else ICE
	local focus = New("Frame", { Name = "Focus", BackgroundTransparency = 1, Position = UDim2.fromOffset(-2, -2), Size = UDim2.new(1, 4, 1, 4), ZIndex = 1, Visible = false, Parent = col }, {
		New("UICorner", { CornerRadius = UDim.new(0, 14) }),
		New("UIStroke", { Name = "Edge", Color = focusColor, Thickness = 2 }),
	})
	local halo = kitImage(KIT_GLOW, { Name = "Halo", ImageColor3 = focusColor, ImageTransparency = 0.3, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, KIT_GLOW.extra, 1, KIT_GLOW.extra), SliceScale = KIT_GLOW.slice, ZIndex = 0, Parent = focus })
	local pulse = TweenService:Create(halo, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { ImageTransparency = 0.45 })
	focus:GetPropertyChangedSignal("Visible"):Connect(function()
		if focus.Visible and not reducedMotion() then
			halo.ImageTransparency = 0.15
			pulse:Play()
		else
			pulse:Cancel()
			halo.ImageTransparency = 0.3
		end
	end)
	local step = Theme.Panel({ Name = "Step", Piece = item.top and "hud_box_gold" or "hud_box", Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = col })
	-- RESERVED ROWS from the card's bottom (the 8 Dec resolution rule): button 10-54, bar 62-80, perk 84-104, name 106-132;
	-- the stage takes the rest from the top
	local stage = New("Frame", { Name = "Stage", BackgroundColor3 = bg:Lerp(color, 0.3), Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -134),
		ClipsDescendants = true, ZIndex = 3, Parent = step }, {
		New("UICorner", { CornerRadius = UDim.new(0, 10) }),
		New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0.25), NumberSequenceKeypoint.new(1, 1) }) }),
	})
	New("ImageLabel", { Name = "Glow", Image = UIConfig.SoftGlow, ImageColor3 = color, ImageTransparency = 0, BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.55), Size = UDim2.fromScale(1.5, 1.35), ZIndex = 3, Parent = stage })
	New("ImageLabel", { Name = "Core", Image = UIConfig.SoftGlow, ImageColor3 = color:Lerp(Color3.new(1, 1, 1), 0.45), ImageTransparency = 0.25, BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.6), Size = UDim2.fromScale(0.85, 0.7), ZIndex = 3, Parent = stage })
	-- the snow pedestal the prize stands on
	New("ImageLabel", { Name = "Pedestal", Image = UIConfig.SoftGlow, ImageColor3 = Color3.new(1, 1, 1), ImageTransparency = 0.15, BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(1, 0, 0, 40), ZIndex = 4, Parent = stage })
	if item.top then
		for k = 1, 7 do
			local sz = 3 + (k % 3) * 2
			New("Frame", { Name = "Mote", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.25, AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(sz, sz), Position = UDim2.fromScale((k * 0.37) % 1, (k * 0.61) % 0.7), ZIndex = 4, Parent = stage },
				{ New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		end
	end
	local pic
	if item.image then
		pic = New("ImageLabel", { Name = "Picture", Image = item.image, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.new(1, -14, 1, -20), ZIndex = 5, Parent = stage })
	else
		pic = Kit.IconTile(item.icon, color, 74, { Name = "Picture", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 5, Parent = stage })
	end
	-- later steps: the stage dims (the prize still shows, the state reads at a glance)
	New("Frame", { Name = "Dim", BackgroundColor3 = Color3.fromHex("#050A12"), BackgroundTransparency = 0.72, Size = UDim2.fromScale(1, 1), ZIndex = 6, Visible = false, Parent = stage })
	-- the STEP ribbon on the card's top edge (the kit's rarity tag)
	Kit.SlantTag("STEP " .. i, if item.top then "GoldHalf" else "BlueHalf", { Name = "StepTag", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromOffset(92, 26), ZIndex = 8, Parent = col })
	local nameLabel = Kit.Text({ Name = "Name", Text = string.upper(item.name), Font = "Display", TextSize = 24, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, -134), Size = UDim2.new(1, -10, 0, 30), ZIndex = 7, Parent = step })
	-- (8 Dec) one fixed size stepped down until it fits (TextScaled went stale after a resize: one card's name shrank to 15)
	onResize(nameLabel, function()
		nameLabel.TextScaled, nameLabel.TextWrapped = false, false
		-- (TextBounds are screen pixels, after the window's UIScale: cap the drawn height at 24 px like the old MaxTextSize, floor 12)
		local size = 40
		nameLabel.TextSize = size
		while size > 4 and nameLabel.TextBounds.Y > 12 and (nameLabel.TextBounds.Y > 24 or nameLabel.TextBounds.X > nameLabel.AbsoluteSize.X - 4) do
			size -= 1
			nameLabel.TextSize = size
		end
	end)
	local stepBoost = boostText(item)
	if stepBoost then
		Kit.Tag(stepBoost, BOOST_INK, { Name = "Boost", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -104), Size = UDim2.fromOffset(0, 20), ZIndex = 7, Parent = step },
			{ textSize = 13 })
	else
		local line = Kit.Text({ Name = "Line", Text = item.line, Font = "Text", TextSize = 13, TextColor3 = Colors.Muted, AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 1, -103), Size = UDim2.new(1, -12, 0, 18), ZIndex = 7, Parent = step })
		fitText(line, 13, 9, false)
	end
	local progress, setProgress = Kit.Bar(color, { Name = "Progress", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -80),
		Size = UDim2.new(1, -28, 0, 18), ZIndex = 7, Parent = step }, { text = true, textSize = 12, outline = 1.5 })
	local button, label = Kit.Button("Gold", Kit.Format(item.price), { Name = "Buy", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), ZIndex = 7, Parent = step },
		{ width = 150, height = 44, textSize = 21 })
	local cane = New("ImageLabel", { Name = "Cane", Image = CANE_IMAGE, BackgroundTransparency = 1, LayoutOrder = 1, Size = UDim2.fromOffset(22, 22), Parent = button })
	local lockHolder = cane.Parent -- (the button's content row: the cane sits in it)
	local lockIcon = Pieces.Icon("lock", Color3.fromHex("#FFD36B"), { Name = "Lock", LayoutOrder = 9, Size = UDim2.fromOffset(18, 18), Visible = false, Parent = lockHolder })
	lockIcon:SetAttribute("KeepColor", true)
	-- on a short card the perk goes first, then the bar (the altitude track still shows the canes)
	onResize(step, function()
		local h = localHeight(step)
		if h <= 0 then return end
		local boost = step:FindFirstChild("Boost") or step:FindFirstChild("Line")
		if boost then boost.Visible = h >= 214 end
		progress:SetAttribute("Room", h >= 196)
		progress.Visible = h >= 196 and progress:GetAttribute("Show") ~= false
	end)
	climbCards[item.id] = { card = step, col = col, focus = focus, button = button, label = label, cane = cane, lock = lockIcon, pic = pic,
		dim = stage:FindFirstChild("Dim"), progress = progress, setProgress = setProgress }
	cards[item.id] = climbCards[item.id] -- (the Bought burst finds it)
	button.Activated:Connect(function()
		if owns(item.id) then
			Audio.PlayUI("Click")
			local on = climbWearing(item)
			if item.kind == "aura" then
				ReplicatedStorage.Remotes.PlayerAction:FireServer("AuraEquip", if on then nil else item.id)
			else
				remote:FireServer(on and "TakeOff" or "Wear", item.id)
			end
		elseif canesNow() >= item.price then
			Audio.PlayUI("Click")
			remote:FireServer("Buy", item.id)
		else
			Audio.Denied()
			shake(step)
			Notify.Reward("NEED " .. Kit.Format(item.price - canesNow()) .. " MORE", "Every lift gives Candy Canes. BLIZZARD = 3x!", "gift", Colors.Muted)
		end
	end)
	-- the chevron to the next step (1 -> 2 -> 3)
	if i < CLIMB_N then
		Kit.Text({ Name = "Chevron" .. i, Text = "»", Font = "Display", TextSize = 34, TextColor3 = ICE, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(i / CLIMB_N, 0, 0.5, 0), Size = UDim2.fromOffset(22, 40), ZIndex = 9, Parent = steps })
	end
end
-- ALTITUDE: one track under the cards. The words sit over its left end; the step nodes sit under the card centres, and the
-- fill reaches node n when your canes + owned steps reach step n (so the bar and the cards always agree)
local altRow = New("Frame", { Name = "Altitude", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, 42), Parent = climbPage })
local altWord = Kit.Text({ Name = "Word", Text = "ALTITUDE", Font = "Title", TextSize = 14, TextColor3 = ICE, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(8, 0), Size = UDim2.new(0.5, 0, 0, 16), Parent = altRow })
local altBar, setAlt = Kit.Bar(ICE, { Name = "Bar", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -4), Size = UDim2.new(1, -12, 0, 18), Parent = altRow },
	{ text = false, outline = 1.5 })
local altNodes = {}
for i, it in ipairs(Advent.Climb or {}) do
	local c = if it.top then CLIMB_GOLD else ICE
	-- (8 Dec, owner on thin-ring nodes: "very placeholder") each step's own prize, small, on the track: grey until reached
	altNodes[i] = New("ImageLabel", { Name = "Node" .. i, Image = it.image or UIConfig.Icon3D.gift, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new((i - 0.5) / CLIMB_N, 0, 1, -14), Size = UDim2.fromOffset(32, 32), ZIndex = 20, Parent = altRow })
	altNodes[i]:SetAttribute("KeepColor", true)
	altNodes[i]:SetAttribute("Lit", false)
end
local function paintClimb()
	local have, climbed = canesNow(), 0
	for _, item in ipairs(Advent.Climb or {}) do
		if owns(item.id) then climbed += item.price end
	end
	local total = math.max(CLIMB_TOTAL, 1)
	local alt = math.min(have + climbed, CLIMB_TOTAL)
	altWord.Text = "ALTITUDE  " .. Kit.Format(alt) .. " / " .. Kit.Format(CLIMB_TOTAL)
	-- the fill in the bar's own width: piecewise through the nodes (absolute x, so any screen size lines up)
	local bw, bx = altBar.AbsoluteSize.X, altBar.AbsolutePosition.X
	local f = alt / total
	if bw > 0 and #altNodes > 0 then
		local xs, cs = { bx }, { 0 }
		for i, node in ipairs(altNodes) do
			table.insert(xs, node.AbsolutePosition.X + node.AbsoluteSize.X / 2)
			table.insert(cs, CUM[i])
		end
		if alt >= CLIMB_TOTAL then
			f = 1
		else
			for k = 1, #cs - 1 do
				if alt <= cs[k + 1] then
					local t = (alt - cs[k]) / math.max(cs[k + 1] - cs[k], 1)
					f = (xs[k] + (xs[k + 1] - xs[k]) * t - bx) / bw
					break
				end
			end
		end
	end
	setAlt(math.clamp(f, 0, 1), "")
	local nextId
	for _, item in ipairs(Advent.Climb or {}) do
		if not owns(item.id) then nextId = item.id break end
	end
	for i, item in ipairs(Advent.Climb or {}) do
		local c = climbCards[item.id]
		local mine = owns(item.id)
		local ready = not mine and have >= item.price
		local isNext = item.id == nextId
		local lit = mine or alt >= CUM[i]
		local node = altNodes[i]
		if node then
			node.ImageColor3 = if lit then Color3.new(1, 1, 1) else Color3.fromHex("#A9B6C6")
			node.ImageTransparency = if lit then 0 else 0.35
		end
		c.focus.Visible = ready or (isNext and not mine)
		c.dim.Visible = not mine and not ready and not isNext
		c.lock.Visible = not mine and not ready and not isNext
		c.progress:SetAttribute("Show", not mine)
		c.progress.Visible = not mine and c.progress:GetAttribute("Room") ~= false
		c.setProgress(math.min(have / item.price, 1), if ready then "READY!" else Kit.Format(math.min(have, item.price)) .. " / " .. Kit.Format(item.price))
		if mine then
			local on = climbWearing(item)
			local word = if item.kind ~= "aura" then (on and "WEARING" or "WEAR") else (on and "EQUIPPED" or "EQUIP")
			Kit.SetButton(c.button, on and "Flat" or "Green", word)
			if on then c.label.TextColor3 = Color3.new(1, 1, 1) end
			c.cane.Visible = false
		elseif ready then
			-- (7 Dec, owner: "40/40" with the price still on the button was confusing) enough canes = a green BUY
			Kit.SetButton(c.button, "Green", "BUY " .. Kit.Format(item.price))
			c.cane.Visible = true
		elseif isNext then
			Kit.SetButton(c.button, "Gold", Kit.Format(item.price))
			c.cane.Visible = true
		else
			Kit.SetButton(c.button, "Flat", Kit.Format(item.price))
			c.label.TextColor3 = Color3.new(1, 1, 1)
			c.cane.Visible = true
		end
	end
end
onResize(altRow, function() task.defer(paintClimb) end)

------------------------------------------------------------------------
-- (7 Dec, WINTER LIFTS Saturday waves) SATURDAY: one new reward every Saturday (Config/Advent.Saturday), opened by the
-- real date (00:00 UTC that Saturday; Advent.DropOpen). Its own idea: this week's drop as ONE big lit showcase in the
-- Store's dark steel ("Premium Iron Arcade": the item's colour only as the light behind it and the rim), and the next
-- Saturday as a plain tear-off calendar page beside it. No timers, no "last chance" words.
------------------------------------------------------------------------
local satPage = page("Saturday")
local satCards = {}
local SAT_LIGHT = { glow = "rbxassetid://124004657230547", rays = "rbxassetid://100331900688423" }
local MONTHS = { "JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC" }
local function satTime(day: number)
	return DateTime.fromUnixTimestamp(Advent.DayOne + (day - 1) * 86400):ToUniversalTime()
end
local function satDate(day: number): string
	local t = satTime(day)
	return "SAT " .. t.Day .. " " .. MONTHS[t.Month]
end
-- this week's drop: the newest one that's open, else the first one coming
local function satCurrent()
	local cur
	for _, it in ipairs(Advent.Saturday or {}) do if Advent.DropOpen(it) then cur = it end end
	return cur or (Advent.Saturday or {})[1]
end
local function satNext(after: number): number?
	for _, d in ipairs(Advent.SaturdayDates or {}) do if d > after then return d end end
	return nil
end
-- the Store's iron card: dark steel, a dark lip under it, a faint inner ring, the item's colour as the rim
local function ironPanel(props, rim: Color3)
	-- (8 Dec, placeholder sweep row 4) the kit panel, not a coded steel card (gradient + stroke rim + inner ring)
	props.Piece = if rim == GOLD then "hud_box_gold" else "hud_box"
	local panel = Theme.Panel(props)
	return panel, panel
end
-- (7 Dec, owner: "SATURDAY DROP · SAT 12 DEC ... these look very bad") the Christmas badge: a Kit.RarityTag (lit top, lip,
-- near-black edge, white stroked word, a shine sweep every ~3 s) in a Christmas colour with a white icon in front.
local function xmasBadge(text: string, color: Color3, icon: string?, props, top: boolean?)
	local h = props.Size.Y.Offset
	local tag, word = Kit.RarityTag(text, color, props, { top = top, textSize = math.floor(h * 0.6) })
	word:SetAttribute("KeepColor", true)
	if icon then
		Pieces.Icon(icon, Color3.new(1, 1, 1), { Name = "Icon", Size = UDim2.fromOffset(math.floor(h * 0.72), math.floor(h * 0.72)), LayoutOrder = 0,
			ZIndex = (props.ZIndex or 1) + 2, Parent = tag:FindFirstChild("Content") })
	end
	return tag, word
end
-- time until a Saturday opens: "4d 6h", "6h 12m", "12m"
local function satLeft(day: number): string
	local s = math.max(0, Advent.DayOne + (day - 1) * 86400 - Advent.Now())
	local d, h, m = s // 86400, (s % 86400) // 3600, (s % 3600) // 60
	if d > 0 then return d .. "d " .. h .. "h" elseif h > 0 then return h .. "h " .. m .. "m" end
	return math.max(m, 1) .. "m"
end
-- (7 Dec, owner on the first version: "this doesnt look good at all") ONE lit showcase across the whole page: the aura
-- itself (the v6 cut-out, no square photo) standing big in its own light on the left; on the right its name, one readable
-- line, rarity + perk chips, the canes saved toward it, then the ONE countdown as three flip tiles (DAYS / HOURS / MINS)
-- that becomes the buy button when it opens; under it the coming Saturdays as small tear-off pages (this one lit).
local AuraCfg = require(ReplicatedStorage.Shared.Config.Auras)
local function satParts(day: number)
	local s = math.max(0, Advent.DayOne + (day - 1) * 86400 - Advent.Now())
	return s // 86400, (s % 86400) // 3600, (s % 3600) // 60
end
local function miniPage(day: number, props)
	local t = satTime(day)
	-- (8 Dec, placeholder sweep row 3) flat kit art: an ink tile (the rim), the paper tile on it, a red kit bar for the month
	local z = props.ZIndex or 1
	local pg = New("Frame", props)
	pg.BackgroundTransparency = 1
	local rim = kitImage(KIT_TILE, { Name = "Rim", ImageColor3 = Color3.fromHex("#080A0E"), Position = UDim2.fromOffset(-2, -2), Size = UDim2.new(1, 4, 1, 4),
		SliceScale = 0.12, ZIndex = z, Parent = pg })
	rim:SetAttribute("KeepColor", true)
	local paper = kitImage(KIT_TILE, { Name = "Paper", ImageColor3 = Color3.fromHex("#F4EFE6"), Size = UDim2.fromScale(1, 1), SliceScale = 0.1, ZIndex = z + 1, Parent = pg })
	paper:SetAttribute("KeepColor", true)
	local top = kitImage(KIT_BAR, { Name = "Month", ImageColor3 = Color3.fromHex("#C8202B"), Size = UDim2.new(1, 0, 0, 17), SliceScale = 0.08, ZIndex = z + 1, Parent = pg })
	top:SetAttribute("KeepColor", true)
	Kit.Text({ Name = "Word", Text = MONTHS[t.Month], Font = "Title", TextSize = 12, Size = UDim2.fromScale(1, 1), ZIndex = (props.ZIndex or 1) + 2, Parent = top })
	local num = Kit.Text({ Name = "Day", Text = tostring(t.Day), Font = "Display", TextSize = 26, TextColor3 = Color3.fromHex("#1B1F27"), Position = UDim2.fromOffset(0, 18),
		Size = UDim2.new(1, 0, 1, -20), ZIndex = (props.ZIndex or 1) + 2, Parent = pg })
	num:SetAttribute("KeepColor", true)
	local st = num:FindFirstChildOfClass("UIStroke")
	if st then st.Enabled = false end
	return pg, rim
end
for _, item in ipairs(Advent.Saturday or {}) do
	local color = Color3.fromHex(item.color)
	local holder, face = ironPanel({ Name = "Drop_" .. item.id, Position = UDim2.fromOffset(6, 10), Size = UDim2.new(1, -12, 1, -16), Visible = false, Parent = satPage }, color)
	face.ClipsDescendants = true
	-- LEFT: the aura in its own light (slow rays, a soft glow, a colour wash), the v6 cut-out big
	local stage = New("Frame", { Name = "Stage", BackgroundTransparency = 1, Size = UDim2.fromScale(0.48, 1), ZIndex = 3, Parent = face })
	New("Frame", { Name = "Wash", BackgroundColor3 = color, BackgroundTransparency = 0.82, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = stage }, {
		New("UICorner", { CornerRadius = UDim.new(0, 8) }),
		New("UIGradient", { Rotation = 0, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.75, 0.5), NumberSequenceKeypoint.new(1, 1) }) }),
	})
	local rays = New("ImageLabel", { Name = "Rays", Image = SAT_LIGHT.rays, ImageColor3 = color:Lerp(Color3.new(1, 1, 1), 0.3), ImageTransparency = 0.5, BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.25, 1.25), SizeConstraint = Enum.SizeConstraint.RelativeYY, ZIndex = 3, Parent = stage })
	TweenService:Create(rays, TweenInfo.new(40, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 }):Play()
	New("ImageLabel", { Name = "Light", Image = SAT_LIGHT.glow, ImageColor3 = color, ImageTransparency = 0.15, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.05, 1.05), SizeConstraint = Enum.SizeConstraint.RelativeYY, ZIndex = 3, Parent = stage })
	local aura = item.kind == "aura" and AuraCfg.ById[item.id]
	local pic = New("ImageLabel", { Name = "Picture", Image = (aura and aura.Icon) or item.image or "", BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.fromScale(1.02, 1.02), SizeConstraint = Enum.SizeConstraint.RelativeYY, ZIndex = 4, Parent = stage })
	-- the badge on the frame's top edge: names it (the date lives on the page strip, the countdown on the tiles)
	local _, dateWord = xmasBadge("SATURDAY DROP", XMAS_RED, "gift", { Name = "Date", AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(0, 26), ZIndex = 7, Parent = face }, true)
	-- RIGHT: what it is, what you have, when it opens
	local info = New("Frame", { Name = "Info", BackgroundTransparency = 1, Position = UDim2.new(0.48, 6, 0, 0), Size = UDim2.new(0.52, -14, 1, 0), ZIndex = 4, Parent = face })
	local desc, perk = string.match(item.line or "", "^(.-)%s*·%s*(.+)$")
	desc = desc or item.line
	perk = boostText(item) or perk
	Kit.Text({ Name = "Name", Text = string.upper(item.name), Font = "Display", TextSize = 26, Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 30), ZIndex = 5, Parent = info })
	Kit.Text({ Name = "Desc", Text = desc, Font = "Title", TextSize = 15, TextColor3 = Color3.fromHex("#E6E9EF"), Position = UDim2.fromOffset(0, 50), Size = UDim2.new(1, 0, 0, 18),
		ZIndex = 5, Parent = info })
	local chips = New("Frame", { Name = "Chips", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 74), Size = UDim2.new(1, 0, 0, 22), ZIndex = 5, Parent = info }, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local rr = Advent.Rarity[item.rarity]
	Kit.RarityTag(string.upper(item.rarity), rr and rr.color or color, { Name = "Rarity", LayoutOrder = 1, Size = UDim2.fromOffset(0, 22), ZIndex = 6, Parent = chips }, { textSize = 14 })
	if perk then Kit.Tag(string.upper(perk), Color3.fromHex("#FFD36B"), { Name = "Perk", LayoutOrder = 2, Size = UDim2.fromOffset(0, 22), ZIndex = 6, Parent = chips }) end
	local progress, setProgress = Kit.Bar(color, { Name = "Progress", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 108), Size = UDim2.new(1, -24, 0, 20),
		ZIndex = 5, Parent = info }, { text = true, textSize = 12, outline = 1.5 })
	New("ImageLabel", { Name = "Cane", Image = CANE_IMAGE, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(28, 28), ZIndex = 8, Parent = progress })
	-- the locked state: "OPENS IN" + three flip tiles (a designed lock, not a grey slab)
	local lock = New("Frame", { Name = "Lock", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 146), Size = UDim2.new(1, 0, 0, 84), ZIndex = 5, Parent = info })
	local lockHead = New("Frame", { Name = "Head", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), ZIndex = 5, Parent = lock }, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local lockIcon = Pieces.Icon("lock", GOLD, { Name = "Icon", LayoutOrder = 1, Size = UDim2.fromOffset(16, 16), ZIndex = 6, Parent = lockHead })
	lockIcon:SetAttribute("KeepColor", true)
	local lockWord = Kit.Text({ Name = "Word", Text = "OPENS IN", Font = "Title", TextSize = 14, TextColor3 = GOLD, Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2, ZIndex = 6, Parent = lockHead })
	lockWord:SetAttribute("KeepColor", true)
	local tileRow = New("Frame", { Name = "Tiles", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 58), ZIndex = 5, Parent = lock }, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local tiles = {}
	for i, unit in ipairs({ "DAYS", "HOURS", "MINS" }) do
		local tile = New("Frame", { Name = unit, BackgroundColor3 = Color3.fromHex("#2B313C"), Size = UDim2.fromOffset(72, 58), LayoutOrder = i, ZIndex = 6, Parent = tileRow },
			{ New("UICorner", { CornerRadius = UDim.new(0, 8) }) })
		Kit.Badge(tile, Color3.fromHex("#2B313C"), { z = 6, edge = 2 })
		New("Frame", { Name = "Split", BackgroundColor3 = Color3.fromHex("#080A0E"), BackgroundTransparency = 0.55, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 3, 0, 22), Size = UDim2.new(1, -6, 0, 2), ZIndex = 7, Parent = tile })
		local n = Kit.Text({ Name = "N", Text = "0", Font = "Display", TextSize = 30, Position = UDim2.fromOffset(0, 3), Size = UDim2.new(1, 0, 0, 36), ZIndex = 8, Parent = tile })
		local u = Kit.Text({ Name = "Unit", Text = unit, Font = "Title", TextSize = 11, TextColor3 = Color3.fromHex("#AEB6C4"), Position = UDim2.new(0, 0, 1, -19),
			Size = UDim2.new(1, 0, 0, 14), ZIndex = 8, Parent = tile })
		u:SetAttribute("KeepColor", true)
		tiles[i] = n
	end
	-- the open state: the kit buy button in the same spot
	local button, label = Kit.Button("Gold", Kit.Format(item.price), { Name = "Buy", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 150), ZIndex = 6, Parent = info },
		{ width = 230, height = 48, textSize = 21 })
	local cane = New("ImageLabel", { Name = "Cane", Image = CANE_IMAGE, BackgroundTransparency = 1, LayoutOrder = 1, Size = UDim2.fromOffset(24, 24), ZIndex = 8, Parent = button })
	-- the coming Saturdays: small tear-off pages, this one lit gold, the rest a mystery gift
	local strip = New("Frame", { Name = "Coming", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -10), Size = UDim2.new(1, 0, 0, 82),
		ZIndex = 5, Parent = info })
	local stripHead = Kit.Text({ Name = "Head", Text = "EVERY SATURDAY", Font = "Title", TextSize = 12, TextColor3 = Color3.fromHex("#AEB6C4"), Size = UDim2.new(1, 0, 0, 14), ZIndex = 5, Parent = strip })
	stripHead:SetAttribute("KeepColor", true)
	local row = New("Frame", { Name = "Pages", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 58), ZIndex = 5, Parent = strip }, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	for i, d in ipairs(Advent.SaturdayDates or {}) do
		local mine = d == item.day
		local pg, rim = miniPage(d, { Name = "Sat" .. d, Size = UDim2.fromOffset(mine and 50 or 44, mine and 58 or 52), LayoutOrder = i, ZIndex = 6, Parent = row })
		if mine then
			rim.ImageColor3, rim.Position, rim.Size = GOLD, UDim2.fromOffset(-3, -3), UDim2.new(1, 6, 1, 6)
		else
			-- (8 Dec, placeholder sweep row 1) the kit's drawn gift (Kit.GiftArt12), not a coded dot + line glyph
			New("ImageLabel", { Name = "Mystery", Image = UIConfig.Icon3D.gift, BackgroundTransparency = 1, -- (GiftArt12.icon is a pale line glyph: the drawn 3D gift reads)
				ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, 1, 1, 1), Size = UDim2.fromOffset(24, 24), ZIndex = 11, Parent = pg })
		end
	end
	-- (8 Dec, resolution fix) the right column from its REAL height: the coming-Saturdays strip shows only when it fits under
	-- the lock / buy button (the date is on the badge too); shorter still, the chips go and the rest moves up
	fitText(info:FindFirstChild("Name"), 26, 15, false)
	fitText(info:FindFirstChild("Desc"), 15, 10, false)
	onResize(info, function()
		local h = localHeight(info)
		if h <= 0 then return end
		local tight = h < 236
		chips.Visible = not tight
		local up = if tight then 30 else 0
		progress.Position = UDim2.new(0.5, 0, 0, 108 - up)
		lock.Position = UDim2.fromOffset(0, 146 - up)
		button.Position = UDim2.new(0.5, 0, 0, 150 - up)
		strip.Visible = h >= 230 - up + 6 + 92
	end)
	satCards[item.id] = { item = item, holder = holder, card = face, dateWord = dateWord, button = button, label = label, cane = cane, pic = pic, progress = progress,
		setProgress = setProgress, lock = lock, tiles = tiles }
	cards[item.id] = satCards[item.id] -- (the Bought burst finds it)
	button.Activated:Connect(function()
		if not Advent.DropOpen(item) then
			Audio.Denied()
			shake(face)
			Notify.Reward("OPENS IN " .. satLeft(item.day), "Every lift gives Candy Canes. Save them for it!", "gift", Colors.Muted)
		elseif owns(item.id) then
			Audio.PlayUI("Click")
			local on = climbWearing(item)
			if item.kind == "aura" then
				ReplicatedStorage.Remotes.PlayerAction:FireServer("AuraEquip", if on then nil else item.id)
			else
				remote:FireServer(on and "TakeOff" or "Wear", item.id)
			end
		elseif canesNow() >= item.price then
			Audio.PlayUI("Click")
			remote:FireServer("Buy", item.id)
		else
			Audio.Denied()
			shake(face)
			Notify.Reward("NEED " .. Kit.Format(item.price - canesNow()) .. " MORE", "Every lift gives Candy Canes. BLIZZARD = 3x!", "gift", Colors.Muted)
		end
	end)
end
function paintSaturday()
	local cur = satCurrent()
	for _, c in pairs(satCards) do c.holder.Visible = c.item == cur end
	if not cur then return end
	local c, have, open = satCards[cur.id], canesNow(), Advent.DropOpen(cur)
	c.dateWord.Text = if open then "SATURDAY DROP · " .. satDate(cur.day) else "SATURDAY DROP"
	c.progress.Visible = not owns(cur.id)
	c.setProgress(math.min(have / cur.price, 1), if have >= cur.price then "READY!" else Kit.Format(have) .. " / " .. Kit.Format(cur.price))
	c.lock.Visible = not open and not owns(cur.id)
	c.button.Visible = not c.lock.Visible
	if c.lock.Visible then
		local d, h, m = satParts(cur.day)
		c.tiles[1].Text, c.tiles[2].Text, c.tiles[3].Text = tostring(d), tostring(h), tostring(m)
	elseif owns(cur.id) then
		local on = climbWearing(cur)
		local word = if cur.kind ~= "aura" then (on and "WEARING" or "WEAR") else (on and "EQUIPPED" or "EQUIP")
		Kit.SetButton(c.button, on and "Flat" or "Green", word)
		if on then c.label.TextColor3 = Color3.new(1, 1, 1) end
		c.cane.Visible = false
	elseif have >= cur.price then
		Kit.SetButton(c.button, "Green", "BUY " .. Kit.Format(cur.price))
		c.cane.Visible = true
	else
		Kit.SetButton(c.button, "Gold", Kit.Format(cur.price))
		c.cane.Visible = true
	end
end
-- (a drop opens at midnight UTC: an open window catches it within half a minute)
task.spawn(function()
	while true do
		task.wait(30)
		if modal.isOpen() and pages.Saturday and pages.Saturday.Visible then paintSaturday() end
	end
end)

------------------------------------------------------------------------
-- (7 Dec, WINTER LIFTS phase 2) PRESENT: the STAR PRESENT, the cane spend you can repeat (Config/Advent.Present). Its
-- own idea: one big present to open on the left, WHAT'S INSIDE on the right with every chance in numbers (paid random =
-- odds shown). The prize appears where the present was.
------------------------------------------------------------------------
local P = Advent.Present
local presentText
do
	presentText = function(r): string
		local parts = {}
		if r.item then
			local b = Boosts.ById[r.item]
			table.insert(parts, (r.n or 1) .. "x " .. string.upper(b and b.name or r.item))
		end
		if r.dna then table.insert(parts, r.dna .. " DNA TOKEN" .. (r.dna > 1 and "S" or "")) end
		if r.coins then table.insert(parts, Kit.Format(r.coins) .. " COINS") end
		return table.concat(parts, " + ")
	end
end
-- a prize's picture: the boost's own icon, else the kit icon (coins / DNA)
local function presentPicture(r, color: Color3, size: number, props)
	local b = r.item and Boosts.ById[r.item]
	if b and b.icon then
		props.Image = b.icon
		props.BackgroundTransparency = 1
		props.ScaleType = Enum.ScaleType.Fit
		props.Size = UDim2.fromOffset(size, size)
		return New("ImageLabel", props)
	end
	return Kit.IconTile(rewardIcon(r), color, size, props)
end
local presentStage = New("Frame", { Name = "Stage", BackgroundTransparency = 1, Size = UDim2.new(0.44, 0, 1, 0), Parent = presentPage })
Kit.Text({ Name = "Head", Text = "STAR PRESENT", Font = "Display", TextSize = 26, Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 30), Parent = presentStage })
New("ImageLabel", { Name = "Glow", Image = UIConfig.SoftGlow, ImageColor3 = ICE, ImageTransparency = 0.15, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.48, 0), Size = UDim2.fromOffset(250, 230), Parent = presentStage })
local presentPic = New("ImageLabel", { Name = "Present", Image = PRESENT_ART.Final, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.48, 0), Size = UDim2.fromOffset(170, 170), ZIndex = 3, Parent = presentStage })
-- the prize, shown where the present was
local prize = New("Frame", { Name = "Prize", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.48, 0),
	Size = UDim2.new(1, 0, 0, 170), Visible = false, ZIndex = 4, Parent = presentStage })
local prizeTile = Kit.IconTile("gift", GOLD, 96, { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), ZIndex = 5, Parent = prize })
local prizeRarity = Kit.Text({ Name = "Rarity", Text = "", Font = "Title", TextSize = 15, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 104),
	Size = UDim2.new(1, 0, 0, 18), ZIndex = 5, Parent = prize })
local prizeText = Kit.Text({ Name = "Text", Text = "", Font = "Display", TextSize = 19, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 124),
	Size = UDim2.new(1, -8, 0, 44), TextWrapped = true, ZIndex = 5, Parent = prize })
local openButton, openLabel = Kit.Button("Gold", "OPEN  " .. (P and P.Price or 100), { Name = "Open", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Parent = presentStage },
	{ width = 210, height = 48, textSize = 22 })
New("ImageLabel", { Name = "Cane", Image = CANE_IMAGE, BackgroundTransparency = 1, LayoutOrder = 9, Size = UDim2.fromOffset(26, 26), Parent = openButton })
-- WHAT'S INSIDE: every prize with its chance
local inside = Theme.Panel({ Name = "Inside", Piece = "hud_box", Position = UDim2.new(0.46, 0, 0, 0), Size = UDim2.new(0.54, 0, 1, 0), Parent = presentPage })
Kit.Text({ Name = "Head", Text = "WHAT'S INSIDE", Font = "Display", TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -28, 0, 24), Parent = inside })
local oddsTotal = 0
for _, r in ipairs(P and P.Rewards or {}) do oddsTotal += r.w end
local ROW_H = 40
for i, r in ipairs(P and P.Rewards or {}) do
	local rr = Advent.Rarity[r.rarity]
	local rc = rr and rr.color or Colors.Text
	local row = New("Frame", { Name = "Row" .. i, BackgroundColor3 = Colors.Shadow, BackgroundTransparency = 0.55, Position = UDim2.fromOffset(12, 40 + (i - 1) * (ROW_H + 4)),
		Size = UDim2.new(1, -24, 0, ROW_H), Parent = inside }, { New("UICorner", { CornerRadius = UDim.new(0, 8) }) })
	New("Frame", { Name = "Edge", BackgroundColor3 = rc, Size = UDim2.new(0, 4, 1, -10), Position = UDim2.fromOffset(4, 5), Parent = row },
		{ New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	presentPicture(r, rc, 30, { Name = "Icon", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Parent = row })
	Kit.Text({ Name = "Text", Text = presentText(r), Font = "Title", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
		Position = UDim2.fromOffset(50, 0), Size = UDim2.new(1, -110, 1, 0), Parent = row })
	Kit.Text({ Name = "Chance", Text = string.format("%g%%", math.floor(r.w / oddsTotal * 1000 + 0.5) / 10), Font = "Display", TextSize = 18, TextColor3 = rc,
		TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(0, 60, 1, 0), Parent = row })
end
Kit.Text({ Name = "Note", Text = "Same chances for everyone. Open as many as you like.", Font = "Text", TextSize = 12, TextColor3 = Colors.Muted,
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(1, -20, 0, 14), Parent = inside })
-- (8 Dec, resolution fix) the present and the odds list from their REAL heights: the present fills the room between the
-- title and OPEN; the odds rows share the panel's height (never under the note)
local prizeFit = 1
onResize(presentStage, function()
	local h = localHeight(presentStage)
	if h <= 0 then return end
	local avail = h - 30 - 56 - 6
	local size = math.clamp(avail, 60, 170)
	local mid = 33 + avail / 2
	presentPic.Size = UDim2.fromOffset(size, size)
	presentPic.Position = UDim2.new(0.5, 0, 0, mid)
	prize.Position = UDim2.new(0.5, 0, 0, mid)
	prizeFit = math.clamp(avail / 170, 0.4, 1)
	local sc = prize:FindFirstChildOfClass("UIScale")
	if sc and prize.Visible then sc.Scale = prizeFit end
	local glow = presentStage:FindFirstChild("Glow")
	if glow then
		glow.Position = UDim2.new(0.5, 0, 0, mid)
		glow.Size = UDim2.fromOffset(math.floor(size * 1.47), math.floor(size * 1.35))
	end
end)
onResize(inside, function()
	local h = localHeight(inside)
	local n = #(P and P.Rewards or {})
	if h <= 0 or n == 0 then return end
	local rowH = math.clamp(math.floor((h - 40 - 34 - 4 * (n - 1)) / n), 22, ROW_H)
	local note = inside:FindFirstChild("Note")
	if note then
		note.Size = UDim2.new(1, -20, 0, 24)
		fitText(note, 12, 8) -- (8 Dec: two lines on a phone; it was cut off)
		local full = note:GetAttribute("Full") or note.Text
		note:SetAttribute("Full", full)
		note.Text = full
		task.defer(function() if not note.TextFits then note.Text = full:match("^[^%.]+%.") or full end end) -- the smallest phones keep the first sentence
	end
	for i = 1, n do
		local row = inside:FindFirstChild("Row" .. i)
		if row then
			row.Position = UDim2.fromOffset(12, 40 + (i - 1) * (rowH + 4))
			row.Size = UDim2.new(1, -24, 0, rowH)
			local icon = row:FindFirstChild("Icon")
			if icon then
				local fit = icon:FindFirstChild("RowFit") or (not icon:FindFirstChildOfClass("UIScale") and New("UIScale", { Name = "RowFit", Parent = icon }))
				if fit then fit.Scale = math.min(1, (rowH - 6) / 30) end
			end
			fitText(row:FindFirstChild("Text"), 13, 9)
			fitText(row:FindFirstChild("Chance"), 18, 11, false)
		end
	end
end)
local opening = false
openButton.Activated:Connect(function()
	if opening or not P then return end
	if canesNow() < P.Price then
		Audio.Denied()
		shake(presentStage)
		Notify.Reward("NEED " .. Kit.Format(P.Price - canesNow()) .. " MORE", "Every lift gives Candy Canes. BLIZZARD = 3x!", "gift", Colors.Muted)
		return
	end
	opening = true
	prize.Visible = false
	presentPic.Visible = true
	Audio.PlayUI("Click")
	remote:FireServer("OpenPresent")
	-- the present wobbles while the server rolls
	task.spawn(function()
		for _, r in ipairs({ -10, 10, -14, 14, -8, 8, 0 }) do
			if not opening then break end
			presentPic.Rotation = r
			task.wait(0.06)
		end
		presentPic.Rotation = 0
	end)
	task.delay(4, function() opening = false end)
end)
local function showPrize(index: number)
	local r = P and P.Rewards[index]
	if not r then opening = false return end
	task.wait(0.4)
	local rr = Advent.Rarity[r.rarity]
	local rc = rr and rr.color or GOLD
	presentPic.Rotation = 0
	presentPic.Visible = false
	prizeTile:Destroy()
	prizeTile = presentPicture(r, rc, 96, { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), ZIndex = 5, Parent = prize })
	prizeRarity.Text = string.upper(r.rarity or "")
	prizeRarity.TextColor3 = rc
	prizeText.Text = presentText(r)
	prize.Visible = true
	local sc = prize:FindFirstChildOfClass("UIScale") or New("UIScale", { Parent = prize })
	sc.Scale = 0.5 * prizeFit
	TweenService:Create(sc, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = prizeFit }):Play()
	XmasFX.Burst(XmasFX.Center(prizeTile), rc, 1, TIER[r.rarity] or 1)
	if r.rarity == "Legendary" then Audio.PlayUI("HofFanfare") elseif r.rarity == "Epic" then Audio.PlayUI("TitleUnlocked") else Audio.PlayUI("LevelUp") end
	opening = false
	openLabel.Text = "OPEN AGAIN  " .. P.Price
end

function paintShop()
	paintClimb()
	paintSaturday()
	haveLabel.Text = Kit.Format(canesNow()) .. " CANDY CANES"
	for _, item in ipairs(Advent.Shop) do
		local c = cards[item.id]
		c.line.Visible = owns(item.id)
		c.progress.Visible = not owns(item.id)
		if not owns(item.id) then c.setProgress(canesNow() / item.price, Kit.Format(math.min(canesNow(), item.price)) .. " / " .. Kit.Format(item.price)) end
		if owns(item.id) then
			local on = wearing(item)
			Kit.SetButton(c.button, on and "Flat" or "Green", on and "WEARING" or "WEAR")
			-- (27 Nov review) the flat WEARING text read too dim
			if on then c.label.TextColor3 = Color3.new(1, 1, 1) end
			c.cane.Visible = false
		else
			-- always the bright buy button (a dark one reads as broken); short taps still shake + say how many more
			-- (7 Dec, owner: "40/40" next to the price was confusing) enough canes = a green BUY and READY! on the bar
			if canesNow() >= item.price then
				Kit.SetButton(c.button, "Green", "BUY " .. tostring(item.price))
				c.setProgress(1, "READY!")
			else
				Kit.SetButton(c.button, "Gold", tostring(item.price))
			end
			c.cane.Visible = true
		end
	end
end

-- CALENDAR: 24 presents in a 6 x 4 grid
local grid = New("Frame", { Name = "Grid", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -58), Parent = calendarPage }, {
	New("UIGridLayout", { CellPadding = UDim2.fromOffset(8, 8), CellSize = UDim2.new(1 / 6, -7, 1 / 4, -6),
		SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }),
})
-- (7 Dec: it ran into INVITE) the line stops 12 px short of the button and shrinks to fit (max 16)
local footer = Kit.Text({ Name = "Next", Text = "", Font = "Title", TextSize = 16, RichText = true, AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 6, 1, -25), Size = UDim2.new(1, -262, 0, 24), TextXAlignment = Enum.TextXAlignment.Left, TextScaled = true, TextWrapped = false, Parent = calendarPage })
footer.TextWrapped = false
New("UITextSizeConstraint", { MaxTextSize = 16, MinTextSize = 11, Parent = footer })
--[[ (29 Nov, brief 2c.1) invite a friend from the calendar: Roblox's invite screen (FriendClient); a friend who joins
   through it = Candy Canes for both (FriendService, Advent.InviteCanes) ]]
local inviteButton = Kit.Button("Gold", "Invite: both get " .. (Advent.InviteCanes or 25), { Name = "Invite", AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -8, 1, -25), Parent = calendarPage }, { width = 236, height = 42, textSize = 16, icon = "users" })
New("ImageLabel", { Name = "Cane", Image = CANE_IMAGE, BackgroundTransparency = 1, LayoutOrder = 9, Size = UDim2.fromOffset(22, 22), Parent = inviteButton })
--[[ (review) the people icon reads dark on the gold, like the words' outline ]]
for _, d in ipairs(inviteButton:GetDescendants()) do
	if d:IsA("ImageLabel") and d.Name ~= "Cane" and d.Size.X.Offset > 0 and d.Size.X.Offset <= 24 then d.ImageColor3 = Color3.fromRGB(40, 28, 10) end
end
inviteButton.Activated:Connect(function()
	Audio.PlayUI("Click")
	UIBus.InviteFriends:Fire()
end)

local function overlayClear(tile)
	for _, c in ipairs(tile:GetChildren()) do
		if c:GetAttribute("Overlay") then c:Destroy() end
	end
end

local function overlay(obj)
	obj:SetAttribute("Overlay", true)
	return obj
end

-- (8 Dec, resolution fix) a day's present and glow are a share of its tile's height (TILE_REF = the tile height they were
-- drawn for), so a shorter tile never pushes the present over the day number / OPEN! tag
local TILE_REF = 84
for day = 1, Advent.Days do
	local r = Advent.Rewards[day]
	local tile = Theme.Panel({ Name = "Day" .. day, Piece = "hud_box", Clickable = true, LayoutOrder = day, Parent = grid })
	tile.ClipsDescendants = true
	-- (27 Nov, owner's shop recording) a soft glow in the day's rarity colour behind the present, like the top shops' items
	local glow = New("ImageLabel", { Name = "Glow", Image = UIConfig.SoftGlow, ImageColor3 = (Advent.Rarity[r.rarity] or Advent.Rarity.Common).color,
		ImageTransparency = r.big and 0.1 or 0.35, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromScale((r.big and 96 or 80) / TILE_REF, (r.big and 96 or 80) / TILE_REF), SizeConstraint = Enum.SizeConstraint.RelativeYY, Parent = tile })
	-- (27 Nov review) rarer days get their own present (purple epic, the deluxe stack on the last day), big days 20% bigger
	-- (7 Dec) every day has its tier's gift (dayArt), a little bigger each tier
	local art, tier = dayArt(day)
	local box
	if art then
		local s = day == Advent.Days and 66 or (r.big and 60 or (44 + tier * 2))
		box = New("ImageLabel", { Name = "Present", Image = art, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(s / TILE_REF, s / TILE_REF), SizeConstraint = Enum.SizeConstraint.RelativeYY, Parent = tile })
	else
		box = Kit.IconTile("gift", boxColor(day), 46, { Name = "Present", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Parent = tile })
	end
	box.Active = false
	-- (27 Nov review round 3) epic and legendary tiles get a faint fill in their colour; ready tiles a warm gold one
	local fill = New("Frame", { Name = "Fill", BackgroundColor3 = (Advent.Rarity[r.rarity] or Advent.Rarity.Common).color,
		BackgroundTransparency = PRESENT_ART[r.rarity] and 0.86 or 1, Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6),
		ZIndex = 0, Parent = tile }, { New("UICorner", { CornerRadius = UDim.new(0, 8) }) })
	Kit.Text({ Name = "Num", Text = tostring(day), Font = "Title", TextSize = 21, Position = UDim2.fromOffset(7, 3),
		Size = UDim2.fromOffset(30, 22), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5, Parent = tile })
	-- (7 Dec) what's inside, small in the bottom-right corner: a cane, a coin, a drink, a trophy (skins / the hat)
	local onlyCanes = not (r.coins or r.item or r.unlock or r.dna) or (r.canes or 0) >= 100
	local hint = if onlyCanes then New("ImageLabel", { Name = "Inside", Image = CANE_IMAGE, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -5, 1, -4), Size = UDim2.fromOffset(20, 20), ZIndex = 5, Parent = tile })
		elseif UIConfig.Icon3D and UIConfig.Icon3D[rewardIcon(r)] then New("ImageLabel", { Name = "Inside", Image = UIConfig.Icon3D[rewardIcon(r)], BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -3), Size = UDim2.fromOffset(22, 22), ZIndex = 5, Parent = tile })
		else Pieces.Icon(rewardIcon(r), if r.unlock then GOLD else Color3.fromHex("#E8E6EE"), { Name = "Inside", AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -5, 1, -4), Size = UDim2.fromOffset(18, 18), ZIndex = 5, Parent = tile })
	hint.Active = false
	hint:SetAttribute("Inside", true)
	if r.big then
		local sheen = New("Frame", { Name = "Sheen", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.35,
			Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = tile }, {
			New("UIGradient", { Rotation = 25, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(0.58, 1),
				NumberSequenceKeypoint.new(1, 1) }), Offset = Vector2.new(-1, 0) }),
		})
		sheen.Active = false
	end
	tiles[day] = { tile = tile, box = box, glow = glow, fill = fill }
	tile.Activated:Connect(function()
		local state = tile:GetAttribute("State")
		if state == "ready" then
			Audio.PlayUI("Click")
			XmasFX.Burst(XmasFX.Center(tile), (Advent.Rarity[r.rarity] or Advent.Rarity.Common).color, 0.6, 1)
			remote:FireServer("Claim", day)
		elseif state == "missed" then
			-- (15 Dec monetization review) a missed present is a FREE catch-up now: tap it to open it
			Audio.PlayUI("Click")
			XmasFX.Burst(XmasFX.Center(tile), (Advent.Rarity[r.rarity] or Advent.Rarity.Common).color, 0.6, 1)
			remote:FireServer("Restore", day)
		elseif state == "locked" then
			Audio.Denied()
			shake(tile)
			local wait = (Advent.DateOf(day) - Advent.Today() - 1) * 86400 + Advent.SecondsToNext()
			Notify.Reward("DAY " .. day, "Opens in " .. hm(wait), "lock", Colors.Muted)
		end
	end)
end

function refresh()
	local _, claimed = xmas()
	local today = Advent.Today()
	for day, t in ipairs(tiles) do
		local state = Advent.State(day, claimed, today)
		local tile = t.tile
		if tile:GetAttribute("State") == state then continue end
		tile:SetAttribute("State", state)
		overlayClear(tile)
		local final = day == Advent.Days
		Theme.SetPiece(tile, (state == "ready" or final) and "hud_box_gold" or "hud_box")
		local r0 = Advent.Rewards[day]
		t.fill.BackgroundColor3 = state == "ready" and GOLD or (Advent.Rarity[r0.rarity] or Advent.Rarity.Common).color
		t.fill.BackgroundTransparency = state == "ready" and 0.82 or ((PRESENT_ART[r0.rarity] and state ~= "claimed") and 0.86 or 1)
		if final and state == "locked" then t.fill.BackgroundColor3, t.fill.BackgroundTransparency = GOLD, 0.84 end
		local imgs = t.box:GetDescendants()
		table.insert(imgs, t.box)
		for _, d in ipairs(imgs) do
			if d:IsA("ImageLabel") then d.ImageTransparency = state == "claimed" and 0.6 or (state == "locked" and 0.18 or 0) end
		end
		local r = Advent.Rewards[day]
		local inside = tile:FindFirstChild("Inside")
		if inside then inside.Visible = state ~= "ready" end -- (the OPEN! tag sits there)
		t.glow.ImageTransparency = state == "ready" and 0 or (state == "claimed" and 0.85 or (r.big and 0.45 or 0.7))
		if state == "ready" then
			Theme.Pulse(tile, function() return tile:GetAttribute("State") == "ready" end)
			-- (7 Dec, owner: "the OPEN! frame looks placeholder") the kit's own green button as the tag (not tappable itself:
			-- the tap goes to the tile), on the bottom edge so it never covers the present
			local tag
			if Kit.RarityTag then
				tag = Kit.RarityTag("OPEN!", GREEN, { Name = "Open", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3), ZIndex = 6, Parent = tile },
					{ textSize = 13 })
			else
				tag = Kit.Button("Green", "OPEN!", { Name = "Open", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3), ZIndex = 6, Parent = tile },
					{ width = 64, height = 24, textSize = 13 })
			end
			overlay(tag)
			tag.Active = false
			if tag:IsA("GuiButton") then tag.Interactable = false; tag.AutoButtonColor = false end
			-- (28 Nov, VFX pass) two sparkles blink on every present that's ready
			overlay(XmasFX.MakeTwinkle(tile, UDim2.fromScale(0.26, 0.36))):SetAttribute("Seed", day)
			overlay(XmasFX.MakeTwinkle(tile, UDim2.fromScale(0.76, 0.62))):SetAttribute("Seed", day + 0.5)
		elseif state == "claimed" then
			overlay(Pieces.Icon("check", GREEN, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.55),
				Size = UDim2.fromOffset(34, 34), ZIndex = 6, Parent = tile }))
		elseif state == "locked" then
			overlay(Pieces.Icon("lock", Colors.Muted, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -7, 0, 6),
				Size = UDim2.fromOffset(18, 18), ZIndex = 6, Parent = tile }))
			if final then
				overlay(Kit.Text({ Name = "Final", Text = "FINAL GIFT", Font = "Title", TextSize = 12, TextColor3 = GOLD, AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, -3), Size = UDim2.new(1, 0, 0, 14), ZIndex = 6, Parent = tile }))
			end
		end
	end
	paintTop()
end

-- the wobbling ready presents and the sheen, only while the calendar is open; the hero card's shimmer on the shop page
local spin = 0
RunService.RenderStepped:Connect(function(dt)
	if not modal.isOpen() then return end
	spin += dt
	-- (v11, owner: "something wrong with it") the pill's right end follows the close X's real left edge, >= 8 px apart
	local pillRight = -50
	do
		local close = modal.panel:FindFirstChild("Close")
		local k = if havePill.AbsoluteSize.Y > 0 then havePill.AbsoluteSize.Y / 34 else 0
		if close and close.Visible and k > 0 then
			local bodyRight = modal.body.AbsolutePosition.X + modal.body.AbsoluteSize.X
			local want = close.AbsolutePosition.X - math.max(10, 10 * k)
			pillRight = math.min(-50, -(bodyRight - want) / k)
		end
		havePill.Position = UDim2.new(1, pillRight, 0, -46)
	end
	local cal = calendarPage.Visible
	local left = Advent.EndsAt - Advent.Now()
	endsLabel.Text = left > 2 * 86400 and (math.floor(left / 86400) .. " DAYS LEFT") or (hm(left) .. " LEFT")
	haveRow.Cane.Visible, haveGift.Visible = not cal, cal
	if cal then
		local _, c = xmas()
		local n = Advent.ReadyCount(c)
		haveLabel.Text = n > 0 and (n .. " READY!") or (Advent.Today() >= Advent.Days and "ALL OPENED" or ("NEXT IN " .. hm(Advent.SecondsToNext())))
		openAll.Visible = n >= 2 and not claimingAll
		if openAll.Visible then
			-- just left of the READY! pill (its screen width back in the window's own units)
			local k = if havePill.AbsoluteSize.Y > 0 then havePill.AbsoluteSize.Y / 34 else 1
			openAll.Position = UDim2.new(1, pillRight - havePill.AbsoluteSize.X / k - 8, 0, -46)
		end
		endsLabel.Visible = not openAll.Visible
	else
		openAll.Visible = false
		endsLabel.Visible = true
		haveLabel.Text = Kit.Format(canesNow()) .. " CANDY CANES"
	end
	if rewardsPage.Visible then
		for _, item in ipairs(Advent.Shop) do
			local sh = item.top and cards[item.id].card:FindFirstChild("Shimmer", true)
			if sh then
				sh.UIGradient.Offset = Vector2.new(((spin * 0.5) % 3) - 1.2, 0)
				for _, m in ipairs(sh.Parent:GetChildren()) do
					local k = m:GetAttribute("Seed")
					if k then
						local y = ((k * 0.61) - spin * (0.06 + (k % 3) * 0.025)) % 1
						m.Position = UDim2.fromScale(((k * 0.37) % 1) + math.sin(spin * 1.3 + k) * 0.03, y)
						m.BackgroundTransparency = 0.2 + 0.8 * (1 - math.sin(y * math.pi))
					end
				end
			end
		end
		return
	end
	if not calendarPage.Visible then return end
	for day, t in ipairs(tiles) do
		t.box.Rotation = t.tile:GetAttribute("State") == "ready" and math.sin(spin * 3 + day) * 8 or 0
		for _, tw in ipairs(t.tile:GetChildren()) do
			if tw.Name == "Twinkle" then XmasFX.Twinkle(tw, spin, tw:GetAttribute("Seed") or day) end
		end
		local sheen = t.tile:FindFirstChild("Sheen")
		-- only our big-day Frame: Theme.Pulse puts a UIGradient called "Sheen" on ready tiles (that error stopped the footer)
		if sheen and sheen:IsA("Frame") then sheen.UIGradient.Offset = Vector2.new(((spin * 0.45 + day * 0.1) % 2.4) - 1.2, 0) end
	end
	local _, claimed = xmas()
	local ready = Advent.ReadyCount(claimed)
	local opened = 0
	for day = 1, Advent.Days do if Advent.State(day, claimed, Advent.Today()) == "claimed" then opened += 1 end end
	--[[ (29 Nov, brief 2c.5) the daily login streak (DailyService: data.daily.streak) in the calendar ]]
	local streak = type(data.daily) == "table" and tonumber(data.daily.streak) or 0
	-- (7 Dec) the parts joined by one dot each (no empty part left a stray "·  ·")
	local partsF = { "<font color=\"#" .. Colors.Muted:ToHex() .. "\">" .. opened .. "/" .. Advent.Days .. " OPENED</font>" }
	if streak > 0 then table.insert(partsF, "<font color=\"#FFA53C\">" .. streak .. "-DAY STREAK</font>") end
	if ready <= 0 and streak <= 0 then table.insert(partsF, Advent.Today() >= Advent.Days and "MERRY CHRISTMAS!" or ("Next in " .. hm(Advent.SecondsToNext()))) end
	footer.Text = table.concat(partsF, "  ·  ")
	-- (4 Dec, Christmas review: "show the next free prize") the next big day, so a kid knows what tomorrow's visits lead to
	local today = Advent.Today()
	for day = math.max(today + 1, 1), Advent.Days do
		local r = Advent.Rewards[day]
		if r and r.big then
			local inDays = day - today
			footer.Text ..= "<font color=\"#FFCA42\">  ·  DAY " .. day .. ": " .. string.upper(r.name or "BIG PRIZE")
				.. (if inDays == 1 then " TOMORROW" else " IN " .. inDays .. " DAYS") .. "</font>"
			break
		end
	end
end)

local function openWindow(tab: string?)
	if not modal.isOpen() then game:GetService("ReplicatedStorage").Remotes.PlayerAction:FireServer("ShopEvent", { event = "AdventOpened" }) end -- (6 Dec: Advent funnel step 1)
	local _, claimed = xmas()
	openTab(tab or (Advent.ReadyCount(claimed) > 0 and "Calendar" or "Rewards"))
	if not modal.isOpen() then modal.open() end
end

pill.Activated:Connect(function()
	if modal.isOpen() then modal.close() else openWindow() end
end)
if goalCard.Activated then
	goalCard.Activated:Connect(function()
		Audio.PlayUI("Click")
		openWindow(if goalShown and goalShown.climb then "Climb" else "Rewards")
	end)
end
UIBus.AfterTutorial(function() task.defer(paintTop) end)

------------------------------------------------------------------------
-- The reveal: shake (rising ticks, the rarity's light) -> flash + boom -> ribbons and snow fly -> the reward pops ->
-- its name slams in. Big days shake longer with a drum roll and a fanfare. Reduced Motion: no shake and no burst.
------------------------------------------------------------------------
local revealing = false
local function tween(obj, t, props, style, dir)
	local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function reveal(day: number, restored: boolean?)
	while revealing do task.wait(0.2) end
	revealing = true
	local r = Advent.Rewards[day]
	local rarity = Advent.Rarity[r.rarity] or Advent.Rarity.Common
	local big = r.big == true
	local reduced = Theme.ReducedMotion()
	-- phones: the reward and the lines under it shrink with the screen height (laid out for ~640 px)
	local k = math.clamp(require(game:GetService("ReplicatedStorage").Shared.UI.Layout).Screen().Y / 640, 0.6, 1)
	local ks = math.max(k, 0.72)
	-- (review round 2) above the HUD, tutorial hints and toasts (TapHint 61), just under XmasFX (85)
	local gui = Theme.ScreenGui({ Name = "AdventReveal", DisplayOrder = 84, Parent = playerGui })
	gui.IgnoreGuiInset = true
	local back = New("TextButton", { Name = "Back", Text = "", AutoButtonColor = false, BackgroundColor3 = Colors.Shadow,
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = gui })
	-- (28 Nov, VFX review) darker, so the reward reads over the calendar grid
	tween(back, 0.25, { BackgroundTransparency = 0.25 })
	local glow = New("Frame", { Name = "Glow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromOffset(120, 120),
		BackgroundTransparency = 1, Parent = gui })
	-- (28 Nov, VFX pass) soft glows in the rarity colour (a white core inside) instead of flat rings
	for i, c in ipairs({ rarity.color, rarity.color:Lerp(Color3.new(1, 1, 1), 0.5) }) do
		New("ImageLabel", { Name = "Glow" .. i, Image = UIConfig.SoftGlow, ImageColor3 = c, ImageTransparency = i == 1 and 0.1 or 0.35,
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(i == 1 and 1.6 or 0.9, i == 1 and 1.6 or 0.9), Parent = glow })
	end
	local art = dayArt(day)
	local box = art and New("ImageLabel", { Name = "Present", Image = art, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromOffset(170, 170), ZIndex = 9, Parent = gui })
		or Kit.IconTile("gift", boxColor(day), 150, { Name = "Present", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46),
			ZIndex = 9, Parent = gui })
	local boxScale = New("UIScale", { Scale = 0.4, Parent = box })
	tween(boxScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	Audio.PlayUI("Whoosh")
	Audio.PlayUI("XmasBells") -- (28 Nov review) a Christmas sound for the gift, not only Hall of Fame ones
	task.wait(0.3)

	local shakeTime = reduced and 0.4 or (big and 2.2 or 1.1)
	local ticks = reduced and 2 or (big and 14 or 8)
	if big and not reduced then Audio.PlayUI("HofDrumRoll") end
	tween(glow, shakeTime, { Size = UDim2.fromOffset(360, 360) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local t0 = os.clock()
	local nextTick, tickN = 0, 0
	while os.clock() - t0 < shakeTime do
		local k = (os.clock() - t0) / shakeTime
		if os.clock() - t0 >= nextTick and tickN < ticks then
			tickN += 1
			Audio.PlayUI("TabTick", { pitch = 0.8 + tickN * (big and 0.06 or 0.1) })
			nextTick = shakeTime * tickN / ticks
		end
		if not reduced then
			box.Rotation = math.sin(os.clock() * (30 + 30 * k)) * (6 + 14 * k)
			boxScale.Scale = 1 + 0.12 * k
		end
		RunService.RenderStepped:Wait()
	end
	-- anticipation: a quick squash just before it pops
	if not reduced then
		box.Rotation = 0
		tween(boxScale, 0.1, { Scale = 0.82 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Wait()
	end

	local flash = New("Frame", { Name = "Flash", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = reduced and 0.6 or 0,
		Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = gui })
	tween(flash, 0.45, { BackgroundTransparency = 1 })
	Audio.PlayUI("HofBoom")
	box:Destroy()
	-- drawn inside this gui, under the reward: in XmasFX's own top layer the legendary glow hid the trophy
	local burst = New("Frame", { Name = "Burst", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 9, Parent = gui })
	XmasFX.Burst(XmasFX.Center(glow), rarity.color, big and 2.2 or 1.6, math.max(TIER[r.rarity] or 1, big and 2 or 1), burst)
	tween(glow, 0.5, { Size = UDim2.fromOffset(260, 260) })

	if not reduced then
		local colors = { rarity.color, Color3.fromHex("#E8343C"), Color3.fromHex("#2FA35A"), Color3.new(1, 1, 1), GOLD }
		for i = 1, big and 44 or 28 do
			local snow = i % 3 == 0
			local bit = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46), BorderSizePixel = 0,
				Size = snow and UDim2.fromOffset(7, 7) or UDim2.fromOffset(6, 16), Rotation = math.random(0, 360),
				BackgroundColor3 = snow and Color3.new(1, 1, 1) or colors[math.random(1, #colors)], ZIndex = 8, Parent = gui },
				{ snow and New("UICorner", { CornerRadius = UDim.new(1, 0) }) or nil })
			local ang = math.random() * math.pi * 2
			local dist = math.random(160, 360)
			tween(bit, math.random(55, 95) / 100, { Position = UDim2.new(0.5, math.cos(ang) * dist, 0.46, math.sin(ang) * dist * 0.75 + 40),
				Rotation = bit.Rotation + math.random(-260, 260), BackgroundTransparency = 1 })
			task.delay(1, function() bit:Destroy() end)
		end
	end

	local tile = Kit.IconTile(rewardIcon(r), rarity.color, math.floor((big and 130 or 104) * k), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42),
		ZIndex = 10, Parent = gui })
	local tileScale = New("UIScale", { Scale = 0, Parent = tile })
	tween(tileScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	Audio.PlayUI("LevelUp")
	task.wait(0.25)

	-- (review round 2) the rarity sits in a pill in its colour, so it reads through the legendary wash
	-- (7 Dec) the kit's finished rarity tag (same place, size and words)
	Kit.RarityTag(string.upper(r.rarity) .. (restored and "  ·  RESTORED" or ""), rarity.color, { Name = "Rarity", AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.42, (big and 92 or 78) * ks), Size = UDim2.fromOffset(0, 26), ZIndex = 10, Parent = gui },
		{ textSize = 17, textColor = Colors.Shadow, noStroke = true, pad = 12, top = r.rarity == "Legendary" })
	local name = Kit.Text({ Name = "Reward", Text = rewardText(r), Font = "Display", TextSize = math.floor((big and 40 or 34) * math.max(k, 0.75)), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.42, (big and 128 or 114) * ks), Size = UDim2.fromOffset(640, 46), ZIndex = 10, Parent = gui })
	local nameScale = New("UIScale", { Scale = reduced and 1 or 2.2, Parent = name })
	tween(nameScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(0.18, function() Audio.PlayUI("HofThump") end)
	if r.canes then
		local line = caneRow("+" .. r.canes .. " CANDY CANES", 24, { Name = "Canes", AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.42, (big and 166 or 152) * ks), Size = UDim2.fromOffset(240, 28), ZIndex = 10, Parent = gui })
		for _, d in ipairs(line:GetChildren()) do if d:IsA("GuiObject") then d.ZIndex = 10 end end
		-- the canes fly from the line into the top bar's counter, which bumps as each lands
		-- (review round 2) after the name has landed, so the canes never cross the words while they slam in
		task.delay(0.9, function()
			if not line.Parent then return end
			-- the scrim lifts so the counter's bump reads at full brightness as each cane lands
			tween(back, 0.3, { BackgroundTransparency = 0.6 })
			XmasFX.Fly(CANE_IMAGE, XmasFX.Center(line), canes.widget, math.clamp(math.floor(r.canes / 10), 3, 8), function(i)
				XmasFX.Bump(canes.widget)
				Audio.PlayUI("TabTick", { pitch = 1 + i * 0.06 })
			end)
		end)
	end
	if r.coins then
		task.delay(0.3, function() Kit.CoinFly(tile.AbsolutePosition + tile.AbsoluteSize / 2, 12) end)
	end
	if big then
		task.delay(0.35, function() Audio.PlayUI("TitleUnlocked") end)
		task.delay(0.6, function() Audio.PlayUI("HofFanfare") end)
	end

	local hint = Kit.Text({ Name = "Hint", Text = "TAP TO CONTINUE", Font = "Title", TextSize = 16, TextColor3 = Colors.Muted, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.42, (big and 204 or 190) * ks), Size = UDim2.fromOffset(300, 20), TextTransparency = 1, ZIndex = 10, Parent = gui })
	local hs = hint:FindFirstChild("TextStroke")
	if hs then hs:Destroy() end
	tween(hint, 0.3, { TextTransparency = 0.15 })
	local done = false
	back.Activated:Connect(function() done = true end)
	local untilT = os.clock() + (big and 4 or 2.6)
	while not done and os.clock() < untilT do task.wait(0.05) end
	for _, obj in ipairs(gui:GetDescendants()) do
		if obj:IsA("GuiObject") then
			tween(obj, 0.25, obj:IsA("TextLabel") and { TextTransparency = 1, BackgroundTransparency = 1 } or { BackgroundTransparency = 1 })
		end
	end
	task.wait(0.27)
	gui:Destroy()
	revealing = false
	refresh()
end

local askedNotify = false
remote.OnClientEvent:Connect(function(kind, info)
	if kind == "Claimed" then
		task.spawn(reveal, info.day, info.restored)
		--[[ (29 Nov, brief 2c.3) Roblox's "turn on notifications?" after a calendar claim (once a session, when Roblox allows),
		   so tomorrow's present can remind you (NotifyService) ]]
		if not askedNotify then
			askedNotify = true
			task.delay(6, function()
				local service = game:GetService("ExperienceNotificationService")
				local ok, can = pcall(service.CanPromptOptInAsync, service)
				if ok and can then pcall(service.PromptOptIn, service) end
			end)
		end
	elseif kind == "Canes" then
		task.defer(function() paintTop() paintShop() end)
		-- (28 Nov, VFX pass) earned canes fly into the counter (the present reveal flies its own; reps: one small cane)
		local amount = type(info) == "table" and tonumber(info.amount) or 0
		if amount > 0 and info.source ~= "Advent" and info.source ~= "Refund" then
			local view = require(game:GetService("ReplicatedStorage").Shared.UI.Layout).Screen()
			local from = (info.source == "Reps" or info.source == "Golden" or info.source == "FirstLift") and Vector2.new(view.X * 0.86, view.Y * 0.86) or view / 2
			-- (6 Dec, WINTER LIFTS) a GOLDEN CANE: a gold burst where it pops, its name, a bigger sound (kids: "it better look expensive")
			if info.source == "Golden" then
				XmasFX.Burst(Vector2.new(view.X * 0.5, view.Y * 0.62), GOLD, 1.1, 2)
				Audio.PlayUI("LevelUp")
				local gg = playerGui:FindFirstChild("GoldenCane") or Theme.ScreenGui({ Name = "GoldenCane", DisplayOrder = 40, Parent = playerGui })
				local word = Kit.Text({ Name = "Word", Text = "GOLDEN CANE! +" .. math.floor(amount + 0.5) .. " CANDY CANES", Font = "Display", TextSize = 30, TextColor3 = GOLD,
					AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.6), Size = UDim2.fromOffset(560, 40), Parent = gg })
				local sc = New("UIScale", { Scale = 0.4, Parent = word })
				TweenService:Create(sc, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
				TweenService:Create(word, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromScale(0.5, 0.5), TextTransparency = 1 }):Play()
				task.delay(1.5, function() word:Destroy() end)
			end
			XmasFX.Fly(CANE_IMAGE, from, modal.isOpen() and havePill or canes.widget, math.clamp(amount, 1, 6), function(i)
				XmasFX.Bump(modal.isOpen() and havePill or canes.widget)
				if i == 1 or info.source ~= "Reps" then Audio.PlayUI("TabTick", { pitch = 1.1 + i * 0.05 }) end
				paintRing()
			end)
		end
	elseif kind == "OpenCalendar" then
		openWindow("Calendar")
	elseif kind == "OpenShop" then
		openWindow("Rewards")
	elseif kind == "Bought" then
		local item = Advent.ShopById[info.id]
		Audio.PlayUI("LevelUp")
		-- (28 Nov, VFX pass) the bought card bursts in its rarity colour and pops
		local c = item and cards[item.id]
		if c and modal.isOpen() then
			local rr = Advent.Rarity[item.rarity]
			XmasFX.Burst(XmasFX.Center(c.pic), rr and rr.color or GOLD, 1.2, TIER[item.rarity])
			XmasFX.Bump(c.card)
		end
		-- the unlock showcase: the item big in the middle, its tier's burst, "<RARITY> UNLOCKED!" (bigger tier, bigger sound)
		if item and item.image then
			local rr = Advent.Rarity[item.rarity]
			XmasFX.Showcase(Kit, item.image, item.rarity or "New", item.name, rr and rr.color or GOLD, TIER[item.rarity] or 1)
			if item.rarity == "Legendary" then Audio.PlayUI("HofFanfare") elseif item.rarity == "Epic" then Audio.PlayUI("TitleUnlocked") end
		end
		Notify.Reward(string.upper(item and item.name or "NEW!") .. " IS YOURS!", item and item.kind == "skin" and "You're wearing it now" or "Wearing it now",
			"sparkles", GOLD, "QuestComplete")
		task.defer(paintShop)
	elseif kind == "Present" then
		task.spawn(showPrize, type(info) == "table" and tonumber(info.index) or 0)
	elseif kind == "NotEnough" then
		opening = false
		Audio.Denied()
		Notify.Toast("Not enough Candy Canes", "Train, claim the calendar and lift the Mega Gift for more", "gift", GOLD, "canesneed")
	elseif kind == "ClaimedAll" then
		-- (7 Dec, OPEN ALL) a quick combined reveal: each present pops ~0.15 s apart, then one summary
		local days = type(info) == "table" and info.days or {}
		task.spawn(function()
			local coins, gotCanes, things = 0, 0, {}
			for i, d in ipairs(days) do
				local r = Advent.Rewards[d]
				local t = tiles[d]
				if r then
					coins += r.coins or 0
					gotCanes += r.canes or 0
					if r.unlock or r.item or r.dna then table.insert(things, rewardText(r)) end
				end
				if t and modal.isOpen() then
					XmasFX.Burst(XmasFX.Center(t.tile), (Advent.Rarity[r and r.rarity] or Advent.Rarity.Common).color, 0.7, 1)
					XmasFX.Bump(t.tile)
				end
				Audio.PlayUI("TabTick", { pitch = 1 + i * 0.08 })
				task.wait(0.15)
			end
			Audio.PlayUI("LevelUp")
			if gotCanes > 0 and modal.isOpen() then
				XmasFX.Fly(CANE_IMAGE, XmasFX.Center(grid), havePill, math.clamp(#days * 2, 3, 8), function(i)
					XmasFX.Bump(havePill)
				end)
			end
			if coins > 0 then Kit.CoinFly(XmasFX.Center(grid), 12) end
			local parts = {}
			if gotCanes > 0 then table.insert(parts, "+" .. gotCanes .. " Candy Canes") end
			if coins > 0 then table.insert(parts, "+" .. Kit.Format(coins) .. " coins") end
			for _, s in ipairs(things) do table.insert(parts, s) end
			Notify.Reward(#days .. " PRESENTS OPENED!", table.concat(parts, ", "), "gift", GOLD, "QuestComplete")
			claimingAll = false
			refresh()
		end)
	elseif kind == "BossScarf" then
		-- (7 Dec: titles removed) a Blizzard Boss buyer gets the Frost Scarf, step 1 of the Climb now
		Notify.Reward("FROST SCARF!", "Blizzard Boss became the Frost Scarf. It's yours, wearing it now.", "sparkles", Color3.fromHex("#7FC8F0"), "QuestComplete")
	elseif kind == "FreeGift" then
		Notify.Reward("FREE GIFT!", "+" .. Kit.Format(info.coins) .. " coins, +" .. info.canes .. " Candy Canes", "gift", GOLD, "QuestComplete")
	end
end)

ClientData.Changed:Connect(function(path)
	if path[1] == "xmas" or path[1] == "alter" or path[1] == "titles" or path[1] == "auras" then
		if modal.isOpen() then refresh() paintShop() else paintTop() end
	end
end)

local shownDay = Advent.Today()
task.spawn(function()
	while true do
		if Advent.Today() ~= shownDay then
			shownDay = Advent.Today()
			refresh()
		end
		local x = xmas()
		paintTop()
		local gift = workspace:FindFirstChild("FreeGift", true)
		if gift and gift:IsA("Model") then
			local taken = x.freeGift == true
			for _, d in ipairs(gift:GetDescendants()) do
				if d:IsA("BasePart") then d.LocalTransparencyModifier = taken and 1 or 0 end
				if d:IsA("BillboardGui") then d.Enabled = not taken end
				if d:IsA("ParticleEmitter") then d.Enabled = not taken end -- (28 Nov) the gold glint goes with the gift
			end
		end
		task.wait(1)
	end
end)

paintTop()
refresh()
paintShop()

end
run()
return true
