local function run()
-- TopBarClient: the left-hand icons on Roblox's top bar (TopbarPlus, see Shared/UI/TopBar; prompt 46, owner 22 Oct: the HUD
-- mockup 05, one row of dark pills with a thin gold outline):
--   Coins   the coin + the amount ("184,250"), counting up / down to a new amount. It steps aside while a window is open
--           (the window shows its own coins).
--   Level   "LVL 52 · 4'6"" (the average exact level of the 18 muscles, the height; "6'0" MAX" in gold at the cap) with a
--           small gold bar along its bottom: the way to the next LVL. A tap opens Stats. A new LVL shows the LVL UP popup.
-- The right-hand icons (POSING SHOW, DAILY, the gear) come from their own scripts (PosingCompClient, TopBar.AddPill).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TopBar = require(Shared.UI.TopBar)
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local UIBus = require(Shared.UI.UIBus)
local UI = require(Shared.Config.UI)
local Muscles = require(Shared.Config.Muscles)
local GrowthSpurts = require(Shared.Config.GrowthSpurts)
local ClientData = require(Shared.ClientData)
local Notify = require(Shared.UI.Notify)

local player = Players.LocalPlayer
local Colors = Theme.Colors
local GOLD = "#" .. Colors.Gold:ToHex()

------------------------------------------------------------------------
-- Coins, counting to the new amount
------------------------------------------------------------------------
-- (22 Dec, GUI redo round 2) coins + muscle EXP share one plate (TopBar.CurrencyPlate); the height is on Physique and HOME
local money = TopBar.CurrencyPlate(function() UIBus.OpenShop:Fire("Coins") end, function() UIBus.OpenStats:Fire("Muscles") end)
local coins = { setLabel = function(_, text) money.SetCoins(text) end }
local shownCoins = Instance.new("NumberValue")
shownCoins.Changed:Connect(function(value) coins:setLabel(Kit.Format(math.floor(value + 0.5))) end)
local firstCoins = true
local coinTarget = 0         -- (prompt 72) the amount the counter is heading to
local countToken = nil
local lastSmallFly = 0
local BIG_GAIN = 25          -- a gain this big = a reward: a burst of coins
local repGain = 0            -- the usual coins of one rep (a running average while training)
local function setCoins(amount: number)
	if firstCoins then
		firstCoins = false
		shownCoins.Value = amount
		coinTarget = amount
		coins:setLabel(Kit.Format(amount))
		return
	end
	-- (prompt 72, owner: "coins fly to the counter and count up, never just a number change") a gain: coins fly in first
	-- (a burst from the middle of the screen for a reward, one coin from your character for a rep's few coins, nothing new
	-- when a claim button already sent its own), then the counter counts up as they land
	local gain = amount - coinTarget
	coinTarget = amount
	local delay = 0
	if gain > 0 and not UIBus.Training and player:GetAttribute("WindowOpen") ~= true then
		-- on a machine every rep pays a few coins (dozens at a high LVL): those are a trickle, one coin at a time; a reward
		-- is a gain well above the trickle (or any gain of BIG_GAIN+ off a machine)
		local training = UIBus.Training == true
		local trickle = training and gain <= math.max(BIG_GAIN, repGain * 6)
		if training then repGain = if repGain == 0 then gain else repGain * 0.8 + math.min(gain, repGain * 3) * 0.2 end
		if os.clock() - Kit.LastCoinFly < 0.8 and not trickle then
			delay = 0.55
		elseif gain >= BIG_GAIN and not trickle then
			local camera = workspace.CurrentCamera
			local vp = camera and camera.ViewportSize or Vector2.new(800, 600)
			delay = Kit.CoinFly(vp / 2, math.clamp(math.floor(gain / BIG_GAIN) + 4, 5, 10))
		elseif os.clock() - lastSmallFly > 0.5 then
			lastSmallFly = os.clock()
			local camera = workspace.CurrentCamera
			local rootPart = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if camera and rootPart then
				local p, on = camera:WorldToViewportPoint(rootPart.Position + Vector3.new(0, 2, 0))
				if on then delay = Kit.CoinFly(Vector2.new(p.X, p.Y), 1) end
			end
		end
	end
	local token = {}
	countToken = token
	task.delay(delay, function()
		if countToken ~= token then return end
		local steps = math.abs(amount - shownCoins.Value)
		TweenService:Create(shownCoins, TweenInfo.new(if steps < 1 then 0 else math.clamp(0.25 + steps / 4000, 0.25, 0.8), Enum.EasingStyle.Quad), { Value = amount }):Play()
	end)
end
-- (10 Nov, fix prompt part 3: "coins dropped ... with no message") every coin spend floats a red "-341 · Trainer roll"
-- just under the coin counter (the server's PlayerEvent "CoinsSpent", PlayerData.SpendCoins)
local SPENT_WORDS = { ["Shop:PlateTier"] = "Plates", ["Shop:AlterSkin"] = "Skin", ["Shop:DnaToken"] = "DNA token", ["Shop:TrainerSnack"] = "Trainer snack",
	TrainerService = "Trainer roll", PumpShopService = "Pump Shop", CosmeticService = "Gear", StyleService = "Style", AuraService = "Aura",
	MealService = "Meal", StaminaService = "Shake", CrewService = "Crew", ActionService = "DNA token" }
local spentGui = Theme.ScreenGui({ Name = "CoinsSpent", DisplayOrder = 62, Parent = player:WaitForChild("PlayerGui") })
spentGui.IgnoreGuiInset = true
local spentRoot = Kit.Root(spentGui)
local spentToken = 0
local function showSpent(amount: number, reason: string?)
	local at = TopBar.CoinsPosition()
	if not at then return end
	local what = reason and (SPENT_WORDS[reason] or string.match(reason, ":(%w+)$")) or nil
	local s = math.max(Kit.Scale(), 0.01)
	local label = Kit.Text({ Name = "Spent", Text = "-" .. Kit.Format(amount) .. (if what then " · " .. what else ""), Font = "Number", TextSize = 15,
		TextColor3 = Colors.Red, AnchorPoint = Vector2.new(0, 0), Size = UDim2.fromOffset(220, 20), TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset((at.X - 10 - spentRoot.AbsolutePosition.X) / s, (at.Y + 18 - spentRoot.AbsolutePosition.Y) / s), Parent = spentRoot })
	label:SetAttribute("KeepColor", true)
	spentToken += 1
	TweenService:Create(label, TweenInfo.new(1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = label.Position + UDim2.fromOffset(0, 16) }):Play()
	task.delay(1.4, function()
		TweenService:Create(label, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
		local stroke = label:FindFirstChildOfClass("UIStroke")
		if stroke then TweenService:Create(stroke, TweenInfo.new(0.5), { Transparency = 1 }):Play() end
		task.delay(0.6, function() label:Destroy() end)
	end)
end
ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("PlayerEvent").OnClientEvent:Connect(function(kind, info)
	if kind == "CoinsSpent" and type(info) == "table" and tonumber(info.amount) then showSpent(tonumber(info.amount) :: number, info.reason) end
end)

------------------------------------------------------------------------
-- LVL · height, with the small gold EXP bar; a tap opens Stats
------------------------------------------------------------------------
local shownLevel, shownSpurts = nil, 0 -- the LVL shown last (for the LVL UP popup)
-- (owner, 27 Oct: "the lvl up notification is annoying, it keeps showing every rep": heavy weights raise LVL almost every
-- rep) the popup only at a new multiple of LVL_POPUP_STEP, and at most once every LVL_POPUP_GAP seconds
local LVL_POPUP_STEP, LVL_POPUP_GAP = 1, 45 -- (1 Nov: each LVL is a big step now, so every new one counts)
local lastPopup = -math.huge
local function refresh()
	local data = ClientData.Get()
	if not data then return end
	setCoins(data.coins or 0)
	-- (owner, 1 Nov: "remove the entire muscle level system, just use muscle xp") the lifetime muscle EXP (never drops) in
	-- gold instead of LVL; no LVL bar, no LVL UP popup
	money.SetExp(Muscles.FormatSmall(Muscles.ShownTotalExp(data)))
	local average = Muscles.Lvl(data)
	local whole = math.floor(average)
	-- LVL up (prompt 20, 21 Oct): a reward popup. Not on the first read, and not after a Growth Spurt (the level starts over)
	local stage = (data.growthSpurts or 0) * 100 + (type(data.alter) == "table" and data.alter.highest or 0) -- (a Body Alter starts the level over too)
	-- (26 Oct) only past the highest LVL shown: the reset and the banked levels arrive one after the other (a one-frame dip)
	if shownLevel and whole > shownLevel and stage == shownSpurts
		and whole // LVL_POPUP_STEP > shownLevel // LVL_POPUP_STEP and os.clock() - lastPopup >= LVL_POPUP_GAP and false then
		lastPopup = os.clock()
		Notify.Reward("LVL UP", "You are LVL " .. whole .. " now", "arrow-big-up", Colors.Gold, "LevelUp", "lvl")
	end
	shownLevel, shownSpurts = math.max(shownLevel or 0, whole), stage
end

task.spawn(function()
	ClientData.Get()
	refresh()
	ClientData.Changed:Connect(function(path)
		local key = path[1]
		if key == "coins" or key == "muscles" or key == "growthSpurts" or key == "alter" then refresh() end
		-- (28 Oct) the banked levels, and the owner's console "level" command
		if key == "stats" and path[2] == "levelBase" then refresh() end
		-- (28 Oct) the banked levels, and the owner's console "level" command
		if key == "stats" and path[2] == "levelBase" then refresh() end
	end)
end)

end
run()
return true
