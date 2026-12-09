-- GeneticsClient (v2, 10 Dec 2026, batch-3 #2, ui-polish): the GENE screen as a spin on your OWN body.
-- Design: GYM ARC/2026-12-10 Gene rework - study + design.md (+ its Contract). Replaces the 3D plate stage (no stage,
-- no ViewportFrame: owner rule "laggy and no good lighting").
--  * Open: the camera swings to a front 3/4 view of your real character (like Physique / TRY ON), you stand on the left;
--    one kit card on the right: GENETICS + your rolls, your gene (name in its rarity colour, rarity · chance, what it
--    gives), the two pity bars (LEGENDARY+ n/60, MYTHIC n/200), the odds by rarity, ROLL and DONE.
--  * ROLL (~2.5 s): the card's details step back, gene names flash through the name line in their rarity colours (rare
--    ones too, to tease), slowing down; it lands on the server's gene with a pop + sound; the body changes by itself (the
--    server sets the "Gene" attribute; north-star's MuscleRig reads it). Pity bars tick. Tap / Space skips to the end.
--    Reduced Motion: no flashing names, the result fades in.
--  * 0 rolls: ROLL turns into GET ROLLS; a tap opens ONE small kit card: 1 roll for coins, 1 / 3 / 10 for Robux, and
--    "Legendary in N rolls" when pity is close. Never shown by itself.
--  * Kept from v1: the Genetics MENU tile, UIBus.OpenGenetics / GeneticsVisible / TutorialGeneticsDone, the first-join
--    reveal (GeneticsSeen), the tutorial's Dex box (free ROLL, then DONE), Kit.TakeScreen (one screen at a time).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Genetics = require(Config.Genetics)
local ClientData = require(Shared.ClientData)
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local UIBus = require(Shared.UI.UIBus)
local SideMenu = require(Shared.UI.SideMenu)
local Icons = require(Shared.UI.Icons)
local Audio = require(Shared.Audio)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local New, Colors = Theme.New, Theme.Colors

local SPIN_FIRST, SPIN_AGAIN = 2.5, 1.0 -- (kid sims 10 Dec: the first spin ~2.5 s, every one after it 1.0 s)
local spinsDone = 0
local CARD_W, CARD_H = 300, 330
local PITY_CLOSE = 10 -- "Legendary in N rolls" on the GET ROLLS card when N is this or less

------------------------------------------------------------------------
-- Data helpers (Contract names only)
------------------------------------------------------------------------
local function geneOf(data)
	local id = data and data.genetics and data.genetics.gene
	return (id and Genetics.GeneById[id]) or Genetics.GeneById.Baseline
end
local function rolls(data): number
	return (data and data.dnaTokens or 0) + (if data and data.freeReroll then 1 else 0)
end
local function pity(data)
	local p = data and data.genePity or {}
	return p.leg or 0, p.myth or 0
end
local function rarityColor(rarity: string): Color3
	return Theme.RarityColor[rarity] or Colors.Text
end
local function chanceText(chance: number): string
	if chance >= 1 then return (string.format("%.1f", chance):gsub("%.0$", "")) .. "%" end
	return (string.format("%.2f", chance):gsub("0+$", ""):gsub("%.$", "")) .. "%"
end

------------------------------------------------------------------------
-- Screen
------------------------------------------------------------------------
local gui = Theme.ScreenGui({ Name = "GeneticsScreen", Enabled = false, DisplayOrder = 26, Parent = playerGui })
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
local skipCatcher = New("TextButton", { Name = "Skip", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 1, Parent = gui })
local root = Kit.Root(gui)

local card = Kit.Card({ Name = "Gene", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 8), Size = UDim2.fromOffset(CARD_W, CARD_H), Parent = root })
local cardPop = New("UIScale", { Parent = card })
Kit.Text({ Name = "Title", Text = "GENETICS", Font = "Title", TextSize = 18, Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -150, 0, 24),
	TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
local _rollsChip, rollsLabel = Kit.PricePill("0 ROLLS", { Name = "Rolls", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 10),
	Size = UDim2.fromOffset(0, 24), Parent = card })
rollsLabel.TextSize = 13
Kit.GoldText(rollsLabel)

-- the gene: name (rarity colour), "LEGENDARY · 0.65%", what it gives
local nameLabel = Kit.Text({ Name = "GeneName", Text = "", Font = "Title", TextSize = 26, Position = UDim2.fromOffset(14, 42), Size = UDim2.new(1, -28, 0, 32),
	TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
Kit.Fit(nameLabel, 26, 14)
local namePop = New("UIScale", { Parent = nameLabel })
local rarityLabel = Kit.Text({ Name = "Rarity", Text = "", Font = "Label", TextSize = 13, Position = UDim2.fromOffset(14, 74), Size = UDim2.new(1, -28, 0, 16),
	TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
local lineLabel = Kit.Body({ Name = "Gives", Text = "", TextSize = "Body", Position = UDim2.fromOffset(14, 92), Size = UDim2.new(1, -28, 0, 18),
	TextXAlignment = Enum.TextXAlignment.Left, Parent = card })

-- details (step back during the spin): pity bars + odds
local details = New("Frame", { Name = "Details", BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 118), Size = UDim2.new(1, -28, 0, 150), Parent = card })
local function pityRow(order: number, word: string, color: Color3)
	local row = New("Frame", { Name = word, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, (order - 1) * 34), Size = UDim2.new(1, 0, 0, 30), Parent = details })
	local label = Kit.Text({ Name = "Label", Text = word, Font = "Label", TextSize = 12, TextColor3 = color, Size = UDim2.new(1, 0, 0, 14),
		TextXAlignment = Enum.TextXAlignment.Left, Parent = row })
	local bar = Kit.Bar(color, { Name = "Bar", Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 12), Parent = row })
	return label, bar
end
local legLabel, legBar = pityRow(1, "LEGENDARY+", rarityColor("Legendary"))
local mythLabel, mythBar = pityRow(2, "MYTHIC", rarityColor("Mythic"))
local function setBar(bar: GuiObject, amount: number)
	local fill = bar:FindFirstChild("Fill", true)
	if fill and fill:IsA("GuiObject") then fill.Size = UDim2.fromScale(math.clamp(amount, 0, 1), 1) end
end
-- odds by rarity: two columns of plain coloured text ("Rare 13%")
local odds = New("Frame", { Name = "Odds", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 74), Size = UDim2.new(1, 0, 0, 66), Parent = details }, {
	New("UIGridLayout", { CellSize = UDim2.new(0.5, -4, 0, 18), CellPadding = UDim2.fromOffset(8, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
})
for index, r in ipairs(Genetics.Rarities) do
	Kit.Text({ Name = r.id, LayoutOrder = index, RichText = true, Font = "Label", TextSize = 12, TextColor3 = rarityColor(r.id),
		Text = r.id .. '  <font color="#FFFFFF">' .. chanceText(r.chance) .. "</font>", TextXAlignment = Enum.TextXAlignment.Left, Parent = odds })
end

-- buttons: ROLL (or GET ROLLS) and DONE
local buttons = New("Frame", { Name = "Buttons", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12),
	Size = UDim2.new(1, -28, 0, 44), Parent = card }, { Theme.List(Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
local rollButton = Kit.Button("Red", "Roll", { Name = "Roll", LayoutOrder = 1, Parent = buttons }, { width = 160, height = 44, textSize = 16 })
local doneButton = Kit.Button("Green", "Done", { Name = "Done", LayoutOrder = 2, Parent = buttons }, { width = 104, height = 44, textSize = 16 })

------------------------------------------------------------------------
-- GET ROLLS (one small kit card; only after ROLL at 0 rolls)
------------------------------------------------------------------------
local BUY = { DNA = require(Config.DNA) }
for _, product in ipairs(require(Config.Monetization).Products) do
	if product.key == "DnaToken" then BUY.one = product end
	if product.key == "DnaTokenPack" then BUY.three = product end
	if product.key == "DnaTokenPack10" then BUY.ten = product end -- (dup-systems: the 10-pack, hidden until its id is set)
end
local getCard = Kit.Card({ Name = "GetRolls", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(CARD_W - 20, 236),
	Visible = false, ZIndex = 20, Parent = card })
Kit.Text({ Name = "Title", Text = "GET ROLLS", Font = "Title", TextSize = 18, Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -60, 0, 24),
	TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21, Parent = getCard })
local getClose = Kit.CloseButton({ Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 6), Size = UDim2.fromOffset(36, 36), ZIndex = 22, Parent = getCard })
local pityLine = Kit.Text({ Name = "Pity", Text = "", Font = "Label", TextSize = 13, TextColor3 = rarityColor("Legendary"), Position = UDim2.fromOffset(12, 36),
	Size = UDim2.new(1, -24, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, Visible = false, ZIndex = 21, Parent = getCard })
local getList = New("Frame", { Name = "Options", BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 58), Size = UDim2.new(1, -24, 1, -66), ZIndex = 21, Parent = getCard }, {
	Theme.List(Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top),
})
local function coinPrice(): number
	local ok, price = pcall(function() return require(Config.PumpShop).DnaPriceFor(ClientData.Get(), BUY.DNA.CoinPrice) end)
	return if ok and type(price) == "number" then price else BUY.DNA.CoinPrice
end
BUY.coins = Kit.Button("Gold", "1 roll  " .. Kit.Format(coinPrice()), { Name = "Coins", LayoutOrder = 1, ZIndex = 22, Parent = getList },
	{ width = CARD_W - 44, height = 36, textSize = 15, icon = "coin" })
local function robuxButton(order: number, product, count: number)
	if not product or type(product.id) ~= "number" or product.id <= 0 then return nil end -- (a product without its id yet stays hidden)
	local b, label = Kit.Button("Red", count .. (if count == 1 then " roll  R$ " else " rolls  R$ ") .. Kit.Format(product.price or 0),
		{ Name = "Robux" .. count, LayoutOrder = order, ZIndex = 22, Parent = getList }, { width = CARD_W - 44, height = 36, textSize = 15 })
	b.Activated:Connect(function()
		if require(Config.Monetization).Allowed(product.key) then MarketplaceService:PromptProductPurchase(player, product.id) end
	end)
	task.spawn(function() -- (Roblox's real price)
		local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, product.id, Enum.InfoType.Product)
		if ok and info and info.PriceInRobux then label.Text = count .. (if count == 1 then " roll  R$ " else " rolls  R$ ") .. Kit.Format(info.PriceInRobux) end
	end)
	return b
end
BUY.r1 = robuxButton(2, BUY.one, 1)
BUY.r3 = robuxButton(3, BUY.three, 3)
BUY.r10 = robuxButton(4, BUY.ten, 10)
function BUY.policy()
	local M = require(Config.Monetization)
	for _, pair in ipairs({ { BUY.r1, BUY.one }, { BUY.r3, BUY.three }, { BUY.r10, BUY.ten } }) do
		if pair[1] then pair[1].Visible = M.Allowed(pair[2].key) end
	end
end
function BUY.shake(g: GuiObject)
	local base = g.Position
	task.spawn(function()
		for _, dx in ipairs({ -6, 6, -5, 5, -3, 3, 0 }) do g.Position = base + UDim2.fromOffset(dx, 0) task.wait(0.035) end
		g.Position = base
	end)
end
local function closeGet() getCard.Visible = false end
local function openGet()
	local data = ClientData.Get()
	local leg = pity(data)
	local left = Genetics.Pity.Legendary - leg
	pityLine.Visible = left > 0 and left <= PITY_CLOSE
	pityLine.Text = "Legendary in " .. left .. (if left == 1 then " roll!" else " rolls!")
	local label = BUY.coins:FindFirstChild("Label", true)
	if label and label:IsA("TextLabel") then label.Text = "1 roll  " .. Kit.Format(coinPrice()) end
	BUY.policy()
	getCard.Visible = true
	Theme.Fade(getCard, true, 0.2)
	Audio.PlayUI("Click")
	Remotes.PlayerAction:FireServer("ShopEvent", { event = "OfferShown", offer = "GetRolls" })
end
getClose.Activated:Connect(closeGet)
BUY.coins.Activated:Connect(function()
	if (ClientData.Get().coins or 0) < coinPrice() then
		BUY.shake(BUY.coins)
		require(Shared.UI.Notify).Toast("Not enough coins", "A roll costs " .. Kit.Format(coinPrice()) .. " coins", "coin", Colors.Red, "dnacoins")
		return
	end
	Remotes.PlayerAction:FireServer("BuyDnaToken") -- (the server checks and takes the coins)
end)

------------------------------------------------------------------------
-- Paint
------------------------------------------------------------------------
local isOpen, spinning, skipping = false, false, false
local shownGene = nil
local function paintGene(gene)
	shownGene = gene
	nameLabel.Text = string.upper(gene.name)
	nameLabel.TextColor3 = rarityColor(gene.rarity)
	rarityLabel.Text = string.upper(gene.rarity) .. " · " .. chanceText(gene.chance)
	rarityLabel.TextColor3 = rarityColor(gene.rarity)
	lineLabel.Text = gene.line or ""
end
local function paintPity()
	local leg, myth = pity(ClientData.Get())
	legLabel.Text = "LEGENDARY+  " .. leg .. " / " .. Genetics.Pity.Legendary
	mythLabel.Text = "MYTHIC  " .. myth .. " / " .. Genetics.Pity.Mythic
	setBar(legBar, leg / Genetics.Pity.Legendary)
	setBar(mythBar, myth / Genetics.Pity.Mythic)
end
local function paintButtons()
	local data = ClientData.Get()
	local n = rolls(data)
	rollsLabel.Text = n .. (if n == 1 then " ROLL" else " ROLLS")
	local starter = tonumber(player:GetAttribute("StarterDnaRolls")) or 0
	if spinning then
		Kit.SetButton(rollButton, "Quiet", "Rolling…")
	elseif starter > 0 and n > 0 and spinsDone > 0 then
		-- (playtime's STARTER DNA: after the gift's first roll) ROLL N MORE / LATER
		Kit.SetButton(rollButton, "Red", "Roll " .. math.min(starter, n) .. " more")
	elseif data.freeReroll then
		Kit.SetButton(rollButton, "Red", "Roll · free")
	elseif n > 0 then
		Kit.SetButton(rollButton, "Red", "Roll")
	else
		Kit.SetButton(rollButton, "Gold", "Get rolls")
	end
	rollButton.Active = not spinning
	doneButton.Visible = not spinning
	Kit.SetButton(doneButton, nil, if starter > 0 and spinsDone > 0 then "Later" else "Done")
end

------------------------------------------------------------------------
-- Camera on your own body (front 3/4, you on the left of the card)
------------------------------------------------------------------------
local cam = nil
local function startCamera()
	local camera = Workspace.CurrentCamera
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not camera or not rootPart then return end
	local size = character:GetExtentsSize()
	local facing = rootPart.CFrame.LookVector * Vector3.new(1, 0, 1)
	facing = if facing.Magnitude > 0.1 then facing.Unit else Vector3.new(0, 0, -1)
	local dir = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(35)) * facing
	local distance = math.max(size.Y, size.X) * 1.05 + 4
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local function clear(from: Vector3, to: Vector3): Vector3
		local hit = Workspace:Raycast(from, to - from, params)
		return if hit then hit.Position + (from - to).Unit * 0.6 else to
	end
	cam = { type = camera.CameraType, fov = camera.FieldOfView }
	camera.CameraType = Enum.CameraType.Scriptable
	local function view(): CFrame?
		local r = character.Parent and character:FindFirstChild("HumanoidRootPart")
		if not r then return nil end
		local target = r.Position + Vector3.new(0, size.Y * 0.08, 0)
		local eye = clear(target, target + dir * distance + Vector3.new(0, size.Y * 0.05, 0))
		local look = CFrame.lookAt(eye, target)
		return CFrame.lookAt(eye, target + look.RightVector * (eye - target).Magnitude * 0.42)
	end
	local first = view()
	if first then
		if Theme.ReducedMotion and Theme.ReducedMotion() then camera.CFrame = first
		else TweenService:Create(camera, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = first }):Play() end
	end
	local started = os.clock()
	cam.conn = RunService.RenderStepped:Connect(function()
		if os.clock() - started < 0.45 then return end
		local cf = view()
		if cf then camera.CFrame = cf end
	end)
end
local function stopCamera()
	if not cam then return end
	if cam.conn then cam.conn:Disconnect() end
	local camera = Workspace.CurrentCamera
	camera.CameraType = if cam.type == Enum.CameraType.Scriptable then Enum.CameraType.Custom else cam.type
	camera.FieldOfView = cam.fov
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then camera.CameraSubject = humanoid end
	cam = nil
end

------------------------------------------------------------------------
-- The spin (~2.5 s): names flash in their rarity colours, slowing down, then land on the server's gene
------------------------------------------------------------------------
local function landPop()
	namePop.Scale = 1.3
	TweenService:Create(namePop, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end
local function spinTo(gene, rarityRank: number)
	spinning, skipping = true, false
	paintButtons()
	closeGet()
	Theme.Fade(details, false, 0.15)
	lineLabel.Text = ""
	rarityLabel.Text = ""
	if not (Theme.ReducedMotion and Theme.ReducedMotion()) then
		-- (kid sims 10 Dec, HARD FAIL fixed: rarity-coloured names were >3 flashes/s) the names change in ONE steady colour on
		-- a steady card; the only colour is the final gene's. A tick at most every 0.15 s.
		local duration = if spinsDone == 0 then SPIN_FIRST else SPIN_AGAIN
		local list = Genetics.Genes
		local t, last, lastTick = 0, nil, -1
		nameLabel.TextColor3 = Colors.Text
		while t < duration - 0.2 and not skipping and isOpen do
			local pick = list[math.random(1, #list)]
			if pick == last then pick = list[(table.find(list, pick) % #list) + 1] end
			last = pick
			nameLabel.Text = string.upper(pick.name)
			if t - lastTick >= 0.15 then Audio.PlayUI("TabTick") lastTick = t end
			local step = 0.04 + 0.2 * (t / duration) ^ 2 -- (slows down toward the end)
			task.wait(step)
			t += step
		end
	end
	spinsDone += 1
	paintGene(gene)
	landPop()
	Theme.Fade(details, true, 0.25)
	paintPity()
	Audio.PlayUI(if rarityRank >= 5 then "GeneticsBlessed" else "GeneticsPop")
	-- ONE colour bloom, on the final gene only (outline + soft glow in its rarity colour; stronger for Legendary+)
	pcall(function() Theme.SetGlow(card, rarityColor(gene.rarity), if rarityRank >= 5 then 0.35 else 0.6, 14) end)
	task.delay(if rarityRank >= 5 then 1.6 else 0.9, function() pcall(function() Theme.SetGlow(card, nil, nil, 14) end) end)
	spinning = false
	paintButtons()
end

------------------------------------------------------------------------
-- Tutorial (Dex: the free ROLL, then DONE) — kept from v1
------------------------------------------------------------------------
local GeneTutorial = { phase = nil, rerolled = false }
function GeneTutorial.on(): boolean -- (v1's rule: only while the tutorial's step is a real genetics step)
	local Onboarding = require(Config.Onboarding)
	local data = ClientData.Get()
	local step = Onboarding.Steps[(data.onboarding or {}).tutorialStep or Onboarding.Done]
	return step ~= nil and step.id == "Genetics" and step.done.type == "genetics"
end
do
	local CoachDialog = require(Shared.UI.CoachDialog)
	local Spotlight = require(Shared.UI.Spotlight)
	local tutGui = Theme.ScreenGui({ Name = "GeneticsCoach", DisplayOrder = gui.DisplayOrder + 3, Enabled = false, Parent = playerGui })
	tutGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	local tutDialog = CoachDialog.new(Kit.Root(tutGui), nil)
	tutDialog.frame.Position = UDim2.new(0.35, 0, 0.78, 0) -- (over the body's feet, clear of the card)
	local function point(button)
		local dim = playerGui:FindFirstChild("SpotlightDim")
		if dim and dim:IsA("ScreenGui") then dim.DisplayOrder = gui.DisplayOrder + 2 end
		Spotlight.Point(button, "Tap it")
	end
	function GeneTutorial.clear()
		Spotlight.Point(nil)
		local dim = playerGui:FindFirstChild("SpotlightDim")
		if dim and dim:IsA("ScreenGui") then dim.DisplayOrder = Spotlight.DimOrder end
		tutDialog.Hide()
	end
	function GeneTutorial.hide()
		GeneTutorial.clear()
		tutGui.Enabled = false
		GeneTutorial.phase = nil
		doneButton.Visible = true
	end
	function GeneTutorial.step()
		if not GeneTutorial.on() or not isOpen then doneButton.Visible = true return end
		tutGui.Enabled = true
		local data = ClientData.Get()
		if not GeneTutorial.rerolled and rolls(data) > 0 then
			doneButton.Visible = false
			GeneTutorial.phase = "roll"
			tutDialog.Show({ "This is your GENE. Rarer genes grow you faster. Your first ROLL is FREE!" }, function()
				if GeneTutorial.phase == "roll" and isOpen then point(rollButton) end
			end)
		else
			doneButton.Visible = true
			GeneTutorial.phase = "done"
			tutDialog.Show({ if GeneTutorial.rerolled then "Your new gene! Tap DONE." else "Happy with it? Tap DONE." }, function()
				if GeneTutorial.phase == "done" and isOpen then point(doneButton) end
			end)
		end
	end
end

------------------------------------------------------------------------
-- Open / close
------------------------------------------------------------------------
local menuButton = SideMenu.Add("Genetics", "Genetics", Icons.DNA, 3)
local geneScreen = {}
local function freeze() return Enum.ContextActionResult.Sink end
local doRoll -- (set below, with the ROLL button)
local function open()
	if isOpen then return end
	isOpen = true
	menuButton:SetActive(true)
	SideMenu.SetHidden(true)
	UIBus.GeneticsVisible:Fire(true)
	Kit.TakeScreen(geneScreen)
	ContextActionService:BindActionAtPriority("GeneticsFreeze", freeze, false, Enum.ContextActionPriority.High.Value + 100,
		Enum.PlayerActions.CharacterForward, Enum.PlayerActions.CharacterBackward,
		Enum.PlayerActions.CharacterLeft, Enum.PlayerActions.CharacterRight, Enum.PlayerActions.CharacterJump)
	Audio.PlayUI("Whoosh")
	closeGet()
	local data = ClientData.Get()
	paintGene(geneOf(data))
	paintPity()
	paintButtons()
	gui.Enabled = true
	cardPop.Scale = 0.9
	TweenService:Create(cardPop, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	Theme.Fade(card, true, 0.2)
	startCamera()
	task.delay(0.5, function() if isOpen then GeneTutorial.step() end end)
	-- (playtime's STARTER DNA: its ROLL! sets "StarterDnaRolls" and opens this screen) the gift's first roll spins by itself
	if (tonumber(player:GetAttribute("StarterDnaRolls")) or 0) > 0 and not GeneTutorial.on() then
		spinsDone = 0
		task.delay(0.6, function() if isOpen then doRoll() end end)
	end
end
local function close()
	if not isOpen then return end
	isOpen = false
	skipping = true
	menuButton:SetActive(false)
	ContextActionService:UnbindAction("GeneticsFreeze")
	GeneTutorial.hide()
	stopCamera()
	SideMenu.SetHidden(false)
	UIBus.GeneticsVisible:Fire(false)
	Kit.FreeScreen(geneScreen)
	gui.Enabled = false
	player:SetAttribute("StarterDnaRolls", nil) -- (LATER / close: the gift's rolls stay as tokens on the Genetics button)
end
geneScreen.close = function() task.spawn(close) end
geneScreen.isOpen = function() return isOpen end

local function done()
	if spinning then return end
	local tutorialDone = GeneTutorial.on()
	if tutorialDone and GeneTutorial.phase ~= "done" then return end
	if not ClientData.Get().onboarding.geneticsRevealed then Remotes.PlayerAction:FireServer("GeneticsSeen") end
	close()
	if tutorialDone then UIBus.TutorialGeneticsDone:Fire() end
end
doneButton.Activated:Connect(done)

-- ROLL: the server rolls (pity, token / free roll, chat line); "Rerolled" carries gene, rarity, pity
local pending = false
function doRoll()
	if spinning or pending or not isOpen then return end
	local data = ClientData.Get()
	if rolls(data) <= 0 then openGet() return end
	if GeneTutorial.phase == "roll" then
		GeneTutorial.rerolled, GeneTutorial.phase = true, nil
		GeneTutorial.clear()
	end
	pending = true
	spinning = true
	paintButtons()
	Remotes.PlayerAction:FireServer("Reroll", {})
	task.delay(6, function() -- (no answer: give the button back)
		if pending then pending, spinning = false, false paintButtons() end
	end)
end
rollButton.Activated:Connect(doRoll)
skipCatcher.Activated:Connect(function() if spinning and not GeneTutorial.on() then skipping = true end end)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not isOpen or not spinning or GeneTutorial.on() then return end
	if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.Return then skipping = true end
end)

Remotes.PlayerEvent.OnClientEvent:Connect(function(kind, info)
	if kind == "Rerolled" then
		pending = false
		info = type(info) == "table" and info or {}
		if info.failed then
			spinning = false
			paintButtons()
			openGet()
			return
		end
		local gene = (info.gene and Genetics.GeneById[info.gene]) or geneOf(ClientData.Get())
		local starter = tonumber(player:GetAttribute("StarterDnaRolls")) or 0
		if starter > 0 then player:SetAttribute("StarterDnaRolls", if starter > 1 then starter - 1 else nil) end
		task.spawn(function()
			spinTo(gene, Theme.RarityRank[gene.rarity] or 1)
			if isOpen and GeneTutorial.on() then GeneTutorial.step() end
		end)
	elseif kind == "DnaTokenBought" and type(info) == "table" and info.failed then
		BUY.shake(BUY.coins)
	end
end)
ClientData.Changed:Connect(function(path)
	local key = path[1]
	if key == "dnaTokens" or key == "freeReroll" then
		if getCard.Visible and rolls(ClientData.Get()) > 0 then closeGet() end
		if isOpen then paintButtons() end
	elseif key == "genePity" and isOpen and not spinning then
		paintPity()
	elseif key == "genetics" and isOpen and not spinning then
		paintGene(geneOf(ClientData.Get()))
	end
end)

menuButton.Activated:Connect(function() if isOpen then done() else open() end end)
UIBus.OpenGenetics.Event:Connect(function()
	if UIBus.IsLocked and UIBus.IsLocked("Genetics") then UIBus.ShowLocked("Genetics") return end
	open()
end)
player:GetAttributeChangedSignal("OnMachine"):Connect(function() if player:GetAttribute("OnMachine") == true then close() end end)

-- First join: your gene, right after PLAY on the menu screen (the tutorial's Dex box offers the free roll)
task.spawn(function()
	local data = ClientData.Get()
	UIBus.WaitForMenu()
	if not data.onboarding.geneticsRevealed then
		task.wait(0.6)
		open()
	end
end)
