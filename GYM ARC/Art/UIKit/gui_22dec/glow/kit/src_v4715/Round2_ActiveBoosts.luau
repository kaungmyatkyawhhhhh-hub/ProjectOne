local function run()
-- Show the current boost multipliers above the item bar.
-- (16 Dec, GUI pass: both blind reviewers' #1 weakness was this line as plain white text, "looks like debug info") each boost is
-- a small HUD plate badge (Loadline.HudPlate: graphite, one clipped corner, ember glint) with its 3D icon and its words.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local UIBus = require(Shared.UI.UIBus)
local RightColumn = require(Shared.UI.RightColumn) -- (owner, 16 Dec: the boosts stack under the growth card)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local gui = Theme.ScreenGui({ Name = "ActiveBoosts", DisplayOrder = 6, Enabled = false, Parent = playerGui })
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
local root = Kit.Root(gui)

local FONT = Enum.Font.Arial
local TEXT_SIZE = 15
local LINE_HEIGHT = 18
local EDGE = 12
local TOUCH_SIDE_ROOM = 145
local ITEM_GAP = 8
local LIFT_PROMPT_CLEARANCE = 58
local SEPARATOR = "   "
local MEASURE_LIMIT = Vector2.new(10000, 10000)

local text = Theme.New("TextLabel", {
	Name = "BoostText", BackgroundTransparency = 1, BorderSizePixel = 0,
	AnchorPoint = Vector2.new(0.5, 1), Font = FONT, TextSize = TEXT_SIZE, TextColor3 = Color3.new(1, 1, 1),
	TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Bottom,
	Text = "", Visible = false, TextStrokeTransparency = 1,
})
text:SetAttribute("KeepFont", true)
text:SetAttribute("KeepColor", true)
text.Parent = root
local Icon3D = require(Shared.Config.UI).Icon3D or {}
local Loadline = require(Shared.UI.Loadline)
local iconOf: {[string]: string} = {} -- boost words -> its Icon3D key (filled by activeLabels)
local badgeHolder = Theme.New("Frame", { Name = "Badges", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = root })
local BADGE_H, BADGE_GAP, ROW_GAP, BADGE_TEXT = 34, 6, 6, 14 -- (round 3: 34; r4: 30 / 13 px on phones, set in refresh)
-- (22 Dec, GUI redo round 2) the boosts share ONE plate under the growth card: a picture and a number each ("2.25x", "2x LEGS")
local PER_ROW = 4
local function shortOf(label: string): string
	local num, rest = label:match("^(%S+)%s+(.+)$")
	if string.find(label, "^infinite stamina") then return "∞" end
	local today = rest and rest:match("^(.-) today")
	return if today then string.upper(today:sub(1, 1)) .. today:sub(2) .. " " .. num else (num or label)
end
local function itemWidth(text: string): number
	return BADGE_H - 9 + 5 + math.ceil(TextService:GetTextSize(text, BADGE_TEXT, Enum.Font.GothamBlack, MEASURE_LIMIT).X) + 4
end
local function makeRow(row: {string}, right: number, y: number)
	local w = 10
	for _, label in ipairs(row) do w += itemWidth(shortOf(label)) + 10 end
	local plate = Theme.New("Frame", { Name = "Boosts", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(right, y),
		Size = UDim2.fromOffset(w, BADGE_H), Parent = badgeHolder })
	Loadline.HudPlate(plate, true)
	local x, icon = 10, BADGE_H - 9
	for _, label in ipairs(row) do
		local words = shortOf(label)
		local iw = itemWidth(words)
		Theme.New("ImageLabel", { Name = "Icon", BackgroundTransparency = 1, Image = Icon3D[iconOf[label] or "sparkles"] or Icon3D.sparkles, ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, x, 0.5, 0), Size = UDim2.fromOffset(icon, icon), ZIndex = 3, Parent = plate })
		local t = Kit.Text({ Name = "Words", Text = words, Font = "Number", TextSize = BADGE_TEXT, TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, x + icon + 5, 0.5, 0), Size = UDim2.new(0, iw - icon - 3, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3, Parent = plate })
		t:SetAttribute("KeepColor", true)
		x += iw + 10
	end
end

local function readMultiplier(name: string): number
	local value = player:GetAttribute(name)
	return if type(value) == "number" then value else 1
end

local ICON_FOR = { strength = "biceps-flexed", cash = "coin", ["rep speed"] = "timer", ["stamina refill"] = "zap", ["infinite stamina"] = "zap",
	cardio = "heart-pulse", pump = "flame" }
-- (23 Dec, publish check + look E) every bought boost shows how long it still runs: the item that ends first ("14m", then seconds)
local function clock(left: number): string
	if left <= 0 or left == math.huge then return "" end
	return if left > 60 then " (" .. math.ceil(left / 60) .. "m)" else " (" .. math.ceil(left) .. "s)"
end
local function timeLeft(...: string): string
	local soonest = math.huge
	for _, item in ipairs(require(Shared.Config.Boosts).Items) do
		for _, key in ipairs({ ... }) do
			local power = item.effects and item.effects[key]
			local ends = if type(power) == "number" and power > 1 then player:GetAttribute("Item_" .. item.id) else nil
			local left = if type(ends) == "number" then ends - Workspace:GetServerTimeNow() else 0
			if left > 0 then soonest = math.min(soonest, left) end
		end
	end
	return clock(soonest)
end
local function addMultiplier(labels: {string}, value: number, name: string, suffix: string?)
	if value <= 1.005 then return end
	local numberText = string.format("%.2f", value)
	numberText = numberText:gsub("0+$", "")
	numberText = numberText:gsub("%.$", "")
	local label = numberText .. "x " .. name .. (suffix or "")
	iconOf[label] = ICON_FOR[name]
	table.insert(labels, label)
end

local function activeLabels(): {string}
	local labels = {}
	addMultiplier(labels, readMultiplier("GainsBoost") * readMultiplier("GainsPass"), "strength", timeLeft("gains"))
	addMultiplier(labels, readMultiplier("CoinsBoost"), "cash", timeLeft("coins"))
	addMultiplier(labels, readMultiplier("RepSpeed"), "rep speed", timeLeft("repSpeed", "repAdd"))
	local endless = math.max(
		tonumber(player:GetAttribute("EndlessStaminaUntil")) or 0,
		tonumber(player:GetAttribute("BoostEndlessUntil")) or 0
	)
	if endless > Workspace:GetServerTimeNow() then
		local label = "infinite stamina" .. clock(endless - Workspace:GetServerTimeNow())
		table.insert(labels, label)
		iconOf[label] = "zap"
	else
		addMultiplier(labels, readMultiplier("RegenBoost"), "stamina refill", timeLeft("regen"))
	end
	addMultiplier(labels, readMultiplier("CardioBoost"), "cardio")
	addMultiplier(labels, readMultiplier("PumpBoost"), "pump")
	-- (16 Dec audit: Muscle of the Day) today's group trains at 2x for everyone, until the daily reset (UTC midnight)
	local okM, MotD = pcall(require, Shared.Config.MuscleOfTheDay)
	if okM then
		local group = require(Shared.Config.Muscles).GroupById[MotD.GroupId()]
		if group then
			local left = MotD.SecondsLeft()
			local label = MotD.Multiplier .. "x " .. string.lower(group.name) .. " today (" .. (if left >= 3600 then (left // 3600) .. "h" else math.max(1, left // 60) .. "m") .. ")"
			iconOf[label] = "dumbbell"
			table.insert(labels, label)
		end
	end
	return labels
end

local function itemBar(): GuiObject?
	local hotbar = playerGui:FindFirstChild("Hotbar")
	local slots = hotbar and hotbar:IsA("ScreenGui") and hotbar.Enabled and hotbar:FindFirstChild("Slots", true)
	if slots and slots:IsA("GuiObject") and slots.Visible and slots.AbsoluteSize.X > 0 then return slots end
	return nil
end

local function widthOf(label: string): number
	return math.ceil(TextService:GetTextSize(label, TEXT_SIZE, FONT, MEASURE_LIMIT).X) + 2
end

local lastLayout = ""

local function refresh()
	local show = not UIBus.InTutorial() and not UIBus.MenuOpen and player:GetAttribute("WindowOpen") ~= true and player:GetAttribute("LiftHud") ~= true
	gui.Enabled = show
	local labels = if show then activeLabels() else {}
	text.Visible = false
	badgeHolder.Visible = #labels > 0
	if #labels == 0 then
		player:SetAttribute("BoostsInCard", nil)
		player:SetAttribute("BoostsInGoal", nil)
		lastLayout = ""
		return
	end

	local scale = Kit.Scale()
	local origin = root.AbsolutePosition
	local rootW, rootH = root.AbsoluteSize.X / scale, root.AbsoluteSize.Y / scale
	-- (owner, 16 Dec 2026: "the boosts in middle arent good ... it has to not bother mobile players") a right-aligned column
	-- under the growth card (under the fold tab when the column is folded); phone-size screens show the icon + number only
	local short = UserInputService.PreferredInput == Enum.PreferredInput.Touch or math.min(rootW, rootH) <= 420
	BADGE_H, BADGE_TEXT = if short then 30 else 32, 16
	local top = 8
	local rc = playerGui:FindFirstChild("RightColumn")
	local drawer = rc and rc:FindFirstChild("Drawer", true)
	if drawer then
		local folded = RightColumn.IsCollapsed()
		local anchor = if folded then drawer:FindFirstChild("Tab") else drawer:FindFirstChild("Column")
		if anchor and anchor:IsA("GuiObject") and anchor.AbsoluteSize.Y > 0 then
			top = math.ceil((anchor.AbsolutePosition.Y + anchor.AbsoluteSize.Y - origin.Y) / scale) + (if folded then 6 else 8)
		end
	end
	local rightX = math.floor(rootW - EDGE)
	local strip = UIBus.SpurtStrip
	-- (23 Dec, coordinator) the boosts stand on the foot of the card that is up: the growth card or the goal card
	local function isUp(card): boolean
		if not card or not card:IsDescendantOf(playerGui) or not card.Visible or card.AbsoluteSize.X <= 0 or RightColumn.IsCollapsed() then return false end
		local p = card.Parent
		while p and p ~= playerGui do
			if p:IsA("GuiObject") and not p.Visible then return false end
			p = p.Parent
		end
		return true
	end
	local goalCard = require(Shared.UI.GlowHud).GoalCard
	local onStrip = isUp(strip)
	local onGoal = not onStrip and isUp(goalCard)
	local inCard = onStrip or onGoal
	if onGoal then strip = goalCard end
	player:SetAttribute("BoostsInCard", onStrip)
	player:SetAttribute("BoostsInGoal", onGoal)
	local cardWidth = require(game:GetService("ReplicatedStorage").Shared.UI.GlowHud).StripBox().X.Offset
	local cardTop = 0
	if inCard then
		cardTop = math.floor((strip.AbsolutePosition.Y + strip.AbsoluteSize.Y - origin.Y) / scale - 40 * (if short then 0.74 else 0.806))
		rightX = math.floor((strip.AbsolutePosition.X + strip.AbsoluteSize.X - origin.X) / scale)
	end
	local layout = tostring(inCard) .. cardTop .. table.concat(labels, "|") .. ":" .. top .. ":" .. rightX .. ":" .. BADGE_H
	if layout == lastLayout then return end
	lastLayout = layout
	for _, old in ipairs(badgeHolder:GetChildren()) do old:Destroy() end
	do
		-- (look E) on the growth card's foot when it is up, else on a plate of its own under the column
		local items = {}
		for i, label in ipairs(labels) do
			items[i] = { text = shortOf(label), icon = iconOf[label], order = i,
				time = string.match(label, "%((%d+[ms])%)$"), today = string.find(label, " today (", 1, true) ~= nil,
				power = if string.find(label, "^infinite stamina") then math.huge else tonumber(string.match(label, "^[%d%.]+")) or 0 }
		end
		-- (23 Dec) the strongest first; the card shows at most three, then "+1"
		table.sort(items, function(a, b)
			-- (what you paid for and is running out comes first, so it never hides in the "+1")
			local ta, tb = a.time ~= nil and not a.today, b.time ~= nil and not b.today
			if ta ~= tb then return ta end
			if ta then return a.order < b.order end
			if a.power ~= b.power then return a.power > b.power end
			return a.order < b.order
		end)
		require(game:GetService("ReplicatedStorage").Shared.UI.GlowHud).Boosts(badgeHolder, items, rightX, if inCard then cardTop else top, cardWidth, inCard, Icon3D)
		text.Text = table.concat(labels, SEPARATOR)
		return
	end
	for from = 1, #labels, PER_ROW do
		makeRow(table.move(labels, from, math.min(from + PER_ROW - 1, #labels), 1, {}), rightX, top + ((from - 1) // PER_ROW) * (BADGE_H + ROW_GAP))
	end
	text.Text = table.concat(labels, SEPARATOR)
end

UIBus.WaitForMenu()
while gui.Parent do
	refresh()
	task.wait(0.15)
end

end
run()
return true
