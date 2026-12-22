-- PumpShopClient (owner, prompt 19, 21 Oct): the shop window and its HUD bits (PumpShopService sells; numbers in
-- Config.PumpShop). Coins only.
-- (prompt 31, 22 Oct) ONE window for the three shops (Config.PumpShop.Shops): Coach Dex (normal supplements, Basic / Pro
-- gear, ALTERS), the PUMP SHOP (specials, Elite / Champion gear, DNA LAB) and the coconut stand (Coconut Water x1 / x5).
-- (prompt 47) The window is a row of Store-style tiles + a detail strip (see "The window" below).
-- The title and tabs follow the shop that opened it; tabs are always SUPPLEMENTS / GEAR (+ ALTERS / DNA LAB). Apparel
-- is off sale (no try-on any more).
--   * The window (a counter's "Shop" prompt opens it on that section; every section has a tab): on the left the picked
--     item big (art, name, what it does, price, buttons), on the right the section's tiles.
--       SUPPLEMENTS  the boosts (Config.Boosts): BUY x1 / x5 / x10 (into the inventory)
--       GEAR         belt, wraps, straps, sleeves: Basic -> Pro -> Elite, what each helps, BUY the next level
--       APPAREL      shorts and tank top colors, headbands, shakers, gym bags: TRY ON (a few seconds) and BUY
--       DNA LAB      a DNA token (this week's price: +10% for each one bought this week) and "Reroll genetics"
--     Gear and Apparel show a lock until Growth Spurt 2.
--   * Going there (10 s cooldown): the Shop window's "Go to PUMP SHOP" link (UIBus.GoPumpShop; prompt 28: it was a tile in
--     the left menu, the menu keeps 8 buttons).
--   * "You can afford: Pro Lifting Belt!": a small gold note once a newly affordable thing appears (at most every 5 min);
--     tapping it goes to the shop.
-- (prompts 57 / 59 / 60, 23 Oct)
--   * Robux items (Config.Monetization products; an item whose product isn't set up yet is hidden): Coach Dex's
--     SUPPLEMENTS end with SHAKE BUNDLE, DNA TOKEN and DNA TOKEN x3; the PUMP SHOP's DNA LAB shows the coin DNA token next to
--     the two Robux ones (the DNA token picture on all). Their price button has the Robux icon; BUY opens Roblox's purchase
--     prompt (ProcessReceipt gives the item on the server). DNA x3 shows "SAVE n%" only when it really is cheaper per token.
--   * The PUMP SHOP's specials (Mass Gainer, Elite Pre-Workout, Whey Isolate, BCAA) cost Robux: x1 and x5 (no coin price);
--     a product not set up yet shows SOON. You can't buy past the carry limit (MAX).
--   * GEAR (prompt 59, Coach Dex only): two rows, LIFTING BELT (lower body) and WRIST WRAPS (upper body), each with its
--     BASIC and PRO tiles side by side (the gear pictures, the boost, the price or OWNED). Only the level right above your
--     best can be bought. The one-time "Gear got simpler!" note after the gear migration (PlayerEvent GearSimpler).
--   * (prompt 61) STYLE (PUMP SHOP): name tag and title colours, colours for the auras you own, tints for the alters you
--     reached (Config/Style; fixed coin prices, bought once). The strip previews it (your name in the colour), TRY shows an
--     aura colour / alter tint on you for a few seconds, then BUY; owned: WEAR / TAKE OFF (StyleService).
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PumpShop = require(Shared.Config.PumpShop)
local Boosts = require(Shared.Config.Boosts)
local Body = require(Shared.Config.Body)
local Cosmetics = require(Shared.Config.Cosmetics)
local DNA = require(Shared.Config.DNA)
local GrowthSpurts = require(Shared.Config.GrowthSpurts)
local Alters = require(Shared.Config.Alters)
local AlterThemes = require(Shared.Config.AlterThemes)
local Muscles = require(Shared.Config.Muscles)
local Machines = require(Shared.Config.Machines)
local Monetization = require(Shared.Config.Monetization)
local Style = require(Shared.Config.Style)
local Auras = require(Shared.Config.Auras)
local UIConfig = require(Shared.Config.UI)
local ShopPrices = require(Shared.ShopPrices)
local ClientData = require(Shared.ClientData)
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local Notify = require(Shared.UI.Notify)
local UIBus = require(Shared.UI.UIBus)
local Audio = require(Shared.Audio)
local AlterFX = require(Shared.VFX.AlterFX)
local TitanPreview = require(Shared.UI.TitanPreview) -- (6 Nov: the TITAN SERUM card's looping preview of you in TITAN MODE)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local remote = Remotes:WaitForChild("PumpShop", 60) :: RemoteEvent
if not remote then return end

local player = Players.LocalPlayer
local New, Colors = Theme.New, Theme.Colors

local H_PLATES = 340 -- (6 Dec) a shop with the PLATES tab (Coach Dex): PlateForgeUI's layout is 280 px tall
local W, H = 770, 290 -- (wide enough for the title, the tabs and the coins pill; prompt 47: taller for the tile row + detail strip)
local shopId = "Pump" -- the shop the window shows (PumpShop.Shops)
local function shop() return PumpShop.Shops[shopId] or PumpShop.Shops.Pump end

------------------------------------------------------------------------
-- What's on sale
------------------------------------------------------------------------
local function data() return ClientData.Get() or {} end
local function spurts() return data().growthSpurts or 0 end
local function coins() return data().coins or 0 end
local function owned() return (data().cosmetics or {}).owned or {} end
local function sectionOpen(id: string): boolean
	local open = player:GetAttribute("PumpShop")
	if not open then return false end
	for _, section in ipairs(PumpShop.Sections) do
		if section.id == id then
			if section.atMax then return GrowthSpurts.IsMaxed(spurts()) and require(ReplicatedStorage.Shared.Config.Alters).Enabled ~= false end -- (14 Dec replan: alters off)
			return spurts() >= (section.fromSpurt or 0)
		end
	end
	return false
end

-- one tile = { key, section, name, sub, icon, color, price(), state() }
local function bodyEntry(list, id)
	for _, entry in ipairs(list) do
		if entry.id == id then return entry end
	end
	return nil
end

local entries = { Supplements = {}, Gear = {}, DnaLab = {}, Alters = {}, Style = {}, Plates = {} }

-- (prompt 21) ALTERS: the alters of the tier you're in (the next one picked first), each with its state; nothing is sold
local function alterProgress()
	local d = data()
	return Alters.Progress(d, Muscles.Groups, Machines.TrainableMuscles(d.growthSpurts or 0))
end
local function alterEntries()
	local progress = alterProgress()
	local tier = math.max(1, Alters.TierOf(math.min(progress.next, #Alters.List)))
	local list = {}
	for _, alter in ipairs(Alters.List) do
		if alter.tier == tier then
			table.insert(list, { key = alter.id, section = "Alters", alter = alter, name = alter.name, icon = "flame",
				color = AlterThemes.Get(alter.number).accent, price = function() return nil end })
		end
	end
	return list, progress
end
local function alterStatus(entry, progress): (string, Color3)
	local n = entry.alter.number
	if n < progress.next then return "DONE", Colors.Green end
	if not entry.alter.textures or n > Alters.LastAvailable() then return "SOON", Colors.Muted end
	if n == progress.next then
		if progress.ready then return "READY", Colors.Gold end
		local have, need = 0, 0
		for _, group in ipairs(Muscles.Groups) do
			have += Muscles.Shown(math.min(progress.groups[group.id] or 0, progress.required))
			need += Muscles.Shown(progress.required)
		end
		return math.floor(need > 0 and have / need * 100 or 0) .. "%", Colors.Teal
	end
	return "ALTER " .. n, Colors.Muted
end
-- (prompt 57) a shop picture of Config/UI.ShopIcons
local DNA_ART = UIConfig.ShopIcons.product_dna_token
local function productArt(product): string?
	return product and product.art and UIConfig.ShopIcons[product.art] or nil
end
-- the PUMP SHOP's specials: their Robux products by count ({ [1] = product, [5] = product })
-- (6 Nov: PUMP SHOP UPDATE) the packs come from Config/Monetization.Packs (GAINS / STAMINA x1 / x5, TITAN x1 / x3, MONSTER
-- and BEAST x1); `counts` = their order on the strip
local function robuxPacks(id: string)
	if not PumpShop.RobuxSupplements[id] then return nil end
	local packs, counts = Monetization.Packs(id)
	if packs then return packs, counts end
	return { [1] = Monetization.ProductByKey["Supp_" .. id .. "_1"], [5] = Monetization.ProductByKey["Supp_" .. id .. "_5"] }, { 1, 5 }
end
for _, supplement in ipairs(PumpShop.Supplements) do
	local item = Boosts.ById[supplement.id]
	local packs, counts = robuxPacks(item.id)
	table.insert(entries.Supplements, { key = item.id, section = "Supplements", name = item.name, sub = item.text .. " Lasts " .. item.duration .. ".",
		icon = item.icon, color = Color3.fromHex(item.color), packs = packs, counts = counts,
		price = function() return PumpShop.SupplementPrice(item.id, spurts()) end })
end
-- is a supplement tile on the shelf? (a Robux one: one of its packs is set up, or the Studio placeholder test)
local function packsShown(entry): boolean
	if not entry.packs then return true end
	for _, product in pairs(entry.packs) do
		if Monetization.Shown(product) then return true end
	end
	return false
end
-- (prompt 59) gear: a tile per piece and level Coach Dex sells (BASIC / PRO)
for _, gear in ipairs(PumpShop.Gear) do
	for _, level in ipairs(PumpShop.GearLevels) do
		if not level.offSale then
			local itemId = PumpShop.GearItemId(gear.id, level.id)
			table.insert(entries.Gear, { key = itemId, section = "Gear", gear = gear, level = level, name = level.name .. " " .. gear.short,
				icon = PumpShop.GearIcons[itemId] or "dumbbell", color = Color3.fromHex(level.color),
				sub = PumpShop.GearBoostText(gear, level) .. " EXP." })
		end
	end
end
-- (prompt 61) STYLE: every item for the auras you have and the alters you reached
-- (owner, 23 Oct) 15 on sale (8 NAME TAG + 7 TITLE COLOUR, Config/Style); off sale ones you own are listed after them so
-- you can still wear them (aura / alter colours: only the ones you bought). A tile shows your own name (or your title) in
-- that colour, a gradient sliding slowly; a small label starts each section of the row.
local STYLE_KIND = { Name = "NAME TAG", Title = "TITLE COLOUR", Aura = "AURA COLOUR", Alter = "ALTER TINT" }
local Titles = require(Shared.Config.Titles)
local STYLE_ICON = { Name = "sparkles", Title = "medal", Alter = "biceps-flexed" }
local function styleState()
	local state = data().style
	return type(state) == "table" and state or {}
end
local function styleEntries()
	local d = data()
	local auras = {}
	for _, aura in ipairs(Auras.List) do
		local has = if aura.unlock.type == "pass" then player:GetAttribute("Pass_" .. aura.unlock.pass) == true
			else type(d.auras) == "table" and type(d.auras.owned) == "table" and d.auras.owned[aura.id] ~= nil
		if has then table.insert(auras, aura) end
	end
	local alters = {}
	for n = 1, Alters.State(d).highest or 0 do
		local alter = Alters.Get(n)
		if alter then table.insert(alters, alter) end
	end
	local list = {}
	local owned_ = styleState().owned
	for _, item in ipairs(Style.Items(auras, alters, if type(owned_) == "table" then owned_ else {})) do
		-- (owner, 5 Nov) alter tints are gone for good (Style.Items no longer lists them; refunded in DataMigrations step 3)
		if item.kind == "Alter" then continue end
		-- (7 Dec: titles are gone from the game) no TITLE COLOUR any more
		if item.kind == "Title" then continue end
		table.insert(list, { key = item.id, id = item.id, section = "Style", style = item, name = item.name, color = Color3.fromHex(item.colors[1]),
			icon = if item.aura then (item.aura.Icon or "sparkles") else STYLE_ICON[item.kind], price = function() return item.price end })
	end
	return list
end
-- is it the one worn (its kind / target)?
local function styleWorn(item): boolean
	local state = styleState()
	if item.kind == "Name" then return state.name == item.variant end
	if item.kind == "Title" then return state.title == item.variant end
	if item.kind == "Aura" then return type(state.aura) == "table" and state.aura[item.aura.id] == item.variant end
	if item.kind == "Alter" then return type(state.alter) == "table" and state.alter[item.alter.id] == item.variant end
	return false
end

table.insert(entries.DnaLab, { key = "DnaToken", section = "DnaLab", name = "DNA Token", icon = DNA_ART, color = Colors.Gold,
	sub = DNA.TokenLine or "One genetics reroll.", price = function() return PumpShop.DnaPriceFor(data(), DNA.CoinPrice) end })

-- (prompts 57 / 60) a Robux product as a tile (nil while its product isn't set up: hidden)
-- (7 Nov part 9) PLATES: STANDARD (owned) and the 6 PLATE TIERS (Config/PlateTiers), bought in order once
local PlateTiers = require(Shared.Config.PlateTiers)
local PlateLook = require(Shared.PlateLook)
table.insert(entries.Plates, { key = "Standard", section = "Plates", name = "Standard", plate = PlateTiers.Standard, color = Color3.fromHex("#9AA3AE"), icon = "dumbbell" })
for _, tier in ipairs(PlateTiers.List) do
	table.insert(entries.Plates, { key = tier.id, section = "Plates", name = tier.name, plate = tier, color = Color3.fromHex(tier.color), icon = "dumbbell" })
end
local function platesOwned(): number return PlateTiers.Owned(data()) end
-- a plate drawn in a ViewportFrame (the cards and the strip)
local function plateView(holder: GuiObject, entry, zIndex: number?)
	local view = New("ViewportFrame", { Name = "PlateView", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = zIndex or 3,
		Ambient = Color3.fromHex("#8C8C96"), LightColor = Color3.fromHex("#FFFFFF"), LightDirection = Vector3.new(-1, -1, -0.6), Parent = holder })
	local index = entry.plate.index or 0
	local model = PlateLook.Build(if index == 0 then { lb = 45 } else { tier = index, value = 0 }, true)
	-- a locked tier past the next one: a dark silhouette
	if index > platesOwned() + 1 then
		for _, part in ipairs(model:GetDescendants()) do
			if part:IsA("BasePart") then part.Color, part.Material = Color3.fromHex("#212125"), Enum.Material.SmoothPlastic end
		end
	end
	model.Parent = view
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.CFrame = CFrame.lookAt(Vector3.new(5.6, 0.9, 1.9), Vector3.zero)
	camera.Parent = view
	view.CurrentCamera = camera
	return view
end
-- (5 Nov fix) the Robux tiles' colours. This line was lost when the PLATES block above went in (4 Nov): every Robux tile
-- then errored ("attempt to index nil"), so Coach Dex's shop never opened and the PUMP SHOP's DNA LAB stayed empty.
local ROBUX_COLORS = { ShakePack = "#2F8FE8", DnaToken = "#36C2C2", DnaTokenPack = "#8E5CF0" }
local robuxEntries = {}
local function robuxEntry(key: string, section: string)
	local product = Monetization.ProductByKey[key]
	if not product or not Monetization.Shown(product) then return nil end -- (6 Nov: a placeholder shows only in the Studio test)
	if not Monetization.Allowed(key) then return nil end -- (prompt 108: DNA tokens aren't sold where paid random items are restricted)
	robuxEntries[key] = robuxEntries[key] or { key = "R_" .. key, section = section, product = product, name = product.name,
		sub = if key == "DnaToken" or key == "DnaTokenPack" then (DNA.TokenLine or product.text) else product.text,
		icon = productArt(product) or "sparkles", color = Color3.fromHex(ROBUX_COLORS[key] or "#36C2C2") }
	return robuxEntries[key]
end

-- a product's Robux price: Roblox's (fetched once, ShopPrices), else Config's
local refresh -- (the window's, below)
local fetching = {}
local function robuxPrice(product): number?
	if not product then return nil end
	if product.id and not fetching[product.key] then
		fetching[product.key] = true
		task.spawn(function()
			local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, product.id, Enum.InfoType.Product)
			if ok and info and type(info.PriceInRobux) == "number" then
				ShopPrices.Set(product.key, info.PriceInRobux)
				if refresh then refresh() end
			end
		end)
	end
	return ShopPrices.Get(product)
end

-- (owner, 6 Nov: PUMP SHOP UPDATE) THE BUNDLES (Config/Monetization.Bundles). What they hold, what that costs bought
-- separately (from Roblox's real prices: an exact pack where one exists, e.g. TITAN x3, GAINS x5; else x1 each), so the
-- "SAVE n R$" tag is true; "BEST VALUE" = the bundle with the lowest Robux per minute of boost (worked out, never typed in).
local BUNDLE_COLORS = { Bundle_PowerHour = "#3CC8B4", Bundle_GymRat = "#2F8FE8", Bundle_TitanPack = "#F6C75A" }
local function bundleContents(product): { { id: string, count: number, now: boolean } }
	local list = {}
	for _, id in ipairs(product.start or {}) do table.insert(list, { id = id, count = 1, now = true }) end
	local ids = {}
	for id in pairs(product.items or {}) do table.insert(ids, id) end
	table.sort(ids, function(a, b) -- (TITAN first, then GAINS, STAMINA)
		local order = { TitanSerum = 1, GainsSupp = 2, StaminaSupp = 3 }
		return (order[a] or 9) < (order[b] or 9)
	end)
	for _, id in ipairs(ids) do table.insert(list, { id = id, count = product.items[id] }) end
	return list
end
local SHORT_NAME = { TitanSerum = "TITAN", GainsSupp = "GAINS", StaminaSupp = "RECOVERY", ElitePreWorkout = "PUMP", MonsterMix = "MONSTER", BeastFormula = "BEAST" }
local function bundleText(product): string
	local parts = {}
	for _, c in ipairs(bundleContents(product)) do table.insert(parts, (if c.count > 1 then c.count .. " " else "") .. (SHORT_NAME[c.id] or c.id)) end
	local text = table.concat(parts, " + ")
	-- (too long for the tile's pill: the first item, then how many more boosts; the strip lists them all)
	if #text > 22 then
		local contents = bundleContents(product)
		local more = 0
		for i = 2, #contents do more += contents[i].count end
		text = parts[1] .. " + " .. more .. " MORE"
	end
	return text
end
-- what the contents cost bought separately (nil while a price is missing)
local function separatePrice(product): number?
	local total = 0
	for _, c in ipairs(bundleContents(product)) do
		local packs = select(1, Monetization.Packs(c.id))
		if not packs then return nil end
		local exact = packs[c.count]
		local cost = if exact then robuxPrice(exact) else (robuxPrice(packs[1]) and robuxPrice(packs[1]) * c.count)
		if not cost then return nil end
		total += cost
	end
	return total
end
local function bundleSave(product): number?
	local separate, cost = separatePrice(product), robuxPrice(product)
	if not separate or not cost then return nil end
	return separate - cost
end
-- minutes of boost a bundle gives (each item's time x how many)
local function bundleMinutes(product): number
	local minutes = 0
	for _, c in ipairs(bundleContents(product)) do
		local item = Boosts.ById[c.id]
		minutes += (item and item.seconds or 0) / 60 * c.count
	end
	return minutes
end
-- the shown bundle with the lowest Robux per minute of boost
local function bestBundleKey(): string?
	local best, bestRate = nil, math.huge
	for _, key in ipairs(Monetization.Bundles) do
		local product = Monetization.ProductByKey[key]
		local cost = product and Monetization.Shown(product) and robuxPrice(product)
		local minutes = product and bundleMinutes(product) or 0
		if cost and minutes > 0 and cost / minutes < bestRate then best, bestRate = key, cost / minutes end
	end
	return best
end
local function bundleEntry(key: string)
	local entry = robuxEntry(key, "Supplements")
	if not entry then return nil end
	entry.bundle = true
	entry.color = Color3.fromHex(BUNDLE_COLORS[key] or "#F6C75A")
	entry.icons = {}
	for _, c in ipairs(bundleContents(entry.product)) do table.insert(entry.icons, Boosts.ById[c.id] and Boosts.ById[c.id].icon or "zap") end
	return entry
end

-- gear: the best level of a piece you own (nil = none)
local function gearBest(gear)
	return PumpShop.GearBest(owned(), gear.id)
end

local function isOwned(entry): boolean
	if entry.section == "Style" then
		local owned_ = styleState().owned
		return type(owned_) == "table" and owned_[entry.key] == true
	end
	if entry.section == "Gear" then
		local best = gearBest(entry.gear)
		return best ~= nil and best.index >= entry.level.index
	end
	if entry.section == "Plates" then return (entry.plate.index or 0) <= platesOwned() end
	return false
end

local function priceOf(entry): number?
	if entry.section == "Gear" then return entry.level.price end
	if entry.section == "Plates" then return if (entry.plate.price or 0) > 0 then entry.plate.price else nil end
	if entry.product or entry.packs then return nil end -- (Robux: robuxPrice)
	return entry.price and entry.price()
end

------------------------------------------------------------------------
-- The window
------------------------------------------------------------------------
local tab = "Supplements"
local picked = {} -- [section] = entry key
local openOn -- (below)
local tileColor -- (below)
local tabs = {}
for _, section in ipairs(PumpShop.Sections) do table.insert(tabs, { id = section.id, text = section.name, icon = section.icon }) end
local modal = Kit.Modal({ name = "PumpShop", title = "Pump Shop", icon = "dumbbell", width = W, height = H, displayOrder = 25, tabs = tabs, coins = true,
	onTab = function(id)
		tab = id
		refresh()
	end })
-- (prompt 31) only the shop's own tabs show
local tabRow = modal.panel:FindFirstChild("Tabs", true)
local function showShopTabs()
	for _, section in ipairs(PumpShop.Sections) do
		local button = tabRow and tabRow:FindFirstChild(section.id)
		if button then button.Visible = table.find(shop().tabs, section.id) ~= nil end
	end
	modal.setTitle(shop().title)
end

-- (prompt 47, 22 Oct) A row of item tiles and a detail strip at the bottom for the picked one (its buttons: BUY x1 / x5
-- for supplements, the next gear level, DNA: BUY TOKEN / REROLL). Buying: the coins count down, the item flies to the
-- Inventory button.
-- (owner, 23 Oct) Restyled like the Alters / Auras detail panels (premium, not chunky; Coach Dex's shop is this window):
--   * a tile: a soft background in the item's colour filling it, faint rings behind the icon, a dark gradient at the
--     bottom for the words, a thin outline in its colour (picked: gold, with the soft glow, Shared/UI/ReadyGlow); the icon
--     centred on a glow; the name white and stroked (one line, it shrinks to fit); the effect in a slim dark pill outlined
--     in its colour ("+50% EXP · 15 MIN"; long ones shortened, "2x STAMINA REGEN"); the price on a slim graphite button with
--     a coin ("3,950"; can't afford: the price red and "NEED 1,200 MORE" under it; owned gear: a gold OWNED).
--   * the strip: the picked item's background, its icon on a glow, the name white and stroked, one light gray line, and
--     slim graphite buttons with a thin gold outline, a coin and the price ("x1", "x5"; a small BEST tag on x5 only when
--     it's cheaper per item).
local STRIP_H = 64
local TILE_W, TILE_H = 132, 146
local TILE_GLOW = 8 -- (the picked tile's glow reaches this far: the row leaves room for it)
-- (prompt 61: the premium pieces live in Shared/UI/PremiumKit, shared with the Store)
local PremiumKit = require(Shared.UI.PremiumKit)
local PILL_DARK = PremiumKit.PILL_DARK
local ReadyGlow = require(Shared.UI.ReadyGlow)
local grid = New("ScrollingFrame", { Name = "Grid", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, -(STRIP_H + 4)),
	ScrollBarThickness = 4, ScrollBarImageColor3 = Colors.Muted, AutomaticCanvasSize = Enum.AutomaticSize.X, CanvasSize = UDim2.new(),
	ScrollingDirection = Enum.ScrollingDirection.X, Parent = modal.body }, {
	New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center }),
	New("UIPadding", { PaddingLeft = UDim.new(0, TILE_GLOW), PaddingRight = UDim.new(0, TILE_GLOW), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) }),
})
local lockNote = Kit.Text({ Name = "Locked", Text = "", Font = "Chunky", TextSize = 18, TextWrapped = true, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4),
	Size = UDim2.new(0.8, 0, 0, 60), Visible = false, Parent = modal.body })

local themedBackground = PremiumKit.ThemedBackground
local slimButton = PremiumKit.SlimButton

-- the detail strip: the picked item's background behind it
local strip = New("Frame", { Name = "Detail", BackgroundColor3 = Color3.fromHex("#151518"), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, STRIP_H), Parent = modal.body }, {
	New("UICorner", { CornerRadius = UDim.new(0, 12) }),
	New("UIStroke", { Name = "Edge", Color = Colors.Gold, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
})
local paintStrip = themedBackground(strip, 12, UDim2.fromOffset(34, STRIP_H / 2), { 70, 120 })
local stripGlow = AlterFX.Image(strip, "ember", { Name = "Glow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(34, STRIP_H / 2), Size = UDim2.fromOffset(80, 80),
	ImageTransparency = 0.45, ZIndex = 2 })
local stripIcon = New("Frame", { Name = "Icon", BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(48, 48), ZIndex = 3, Parent = strip })
local stripName = Kit.Text({ Name = "Name", Text = "", Font = "Chunky", TextSize = 18, Position = UDim2.fromOffset(68, 8), Size = UDim2.new(1, -340, 0, 22),
	TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3, Parent = strip })
Kit.Fit(stripName, 18, 11)
local stripLine = Kit.Text({ Name = "Line", Text = "", Font = "Strong", TextSize = 12, TextColor3 = Color3.fromHex("#C9C5CF"), TextWrapped = true, Position = UDim2.fromOffset(68, 30),
	Size = UDim2.new(1, -340, 0, 30), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 3, Parent = strip })
Kit.Fit(stripLine, 12, 9, 2)
local buttonRow = New("Frame", { Name = "Buttons", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
	Size = UDim2.fromOffset(330, 48), ZIndex = 3, Parent = strip }, { Theme.List(Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })

local function clearButtons()
	for _, child in ipairs(buttonRow:GetChildren()) do
		if child:IsA("GuiButton") then child:Destroy() end
	end
end
-- style: "Green" (a buy you can afford: gold outline), "Disabled" (can't afford: the price red), "Gold" (gold outline,
-- gold words), "Quiet" (gray outline); price = coins shown with a coin (nil = words only); best = the small BEST tag
-- (prompt 57) currency = "robux": the Robux icon on the price; best = true ("BEST") or the tag's own words ("SAVE 16%")
local function addButton(style, text, width, onTap, order, price, best, currency)
	local look = if style == "Green" then "buy" elseif style == "Disabled" then (if price then "need" else "off") elseif style == "Gold" then "owned" else "plain"
	local button = slimButton(buttonRow, { Name = "Buy" .. (order or 1), LayoutOrder = order or 1, Size = UDim2.fromOffset(width, 40), ZIndex = 4 }, text, price, look, 15, currency)
	if best then
		local words = if type(best) == "string" then best else "BEST"
		-- (owner, 26 Oct: "the BEST text looks faint") bigger, bright gold with a dark rim, sitting just inside the row (was
		-- half above the button, partly cut off)
		-- (owner, 27 Oct: "the BEST text is still hard to read in pump shop") a solid gold pill (no pale gradient) with near-black
		-- words in the heavy italic display font, a touch bigger, no text stroke at all (the chunky font's stroke smudged them)
		-- (28 Oct: a little higher: the kit button's words sit above its lip, closer to the tag)
		local tag = New("Frame", { Name = "Best", BackgroundColor3 = Color3.fromHex("#F6C75A"), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 4, 0, -10),
			Size = UDim2.fromOffset(if #words > 8 then 92 elseif #words > 4 then 78 else 50, 18), ZIndex = 10, Parent = button }, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			New("UIStroke", { Color = Color3.fromHex("#1A1006"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
		local label = Kit.Text({ Name = "Text", Text = words, Font = "Title", TextSize = 13, TextColor3 = Color3.fromHex("#120B03"), Size = UDim2.fromScale(1, 1), ZIndex = 11, Parent = tag })
		label:SetAttribute("KeepFont", true)
		label.FontFace = Theme.UIFonts.Display
		for _, child in ipairs(label:GetChildren()) do
			if child:IsA("UIStroke") or child.Name == "TextStroke" then child:Destroy() end
		end
	end
	button.Activated:Connect(function()
		if style == "Disabled" then return end
		Audio.PlayUI("Click")
		onTap(button)
	end)
	return button
end

local function iconOf(entry): string
	local item = Boosts.ById[entry.key]
	return if item then item.icon else entry.icon
end
local function setIcon(holder: GuiObject, entry)
	holder:ClearAllChildren()
	if entry.section == "Plates" then
		plateView(holder, entry)
		return
	end
	local icon = iconOf(entry)
	if string.sub(icon, 1, 13) == "rbxassetid://" then
		New("ImageLabel", { BackgroundTransparency = 1, Image = icon, ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromScale(1, 1), Parent = holder })
	else
		-- (owner's bug, 28 Oct: "in styles, when i select something, the icon is large and goes out of the pump shop screen in
		-- real game, not in studio") IconTile sizes the tile in pixels; it was given the holder's ON-SCREEN size, which already
		-- has the window's UIScale in it, so on a big screen it was scaled twice. Now: the holder's own size (no scale), and
		-- the tile always fills the holder.
		local size = if holder.Size.X.Offset > 0 then holder.Size.X.Offset else 52
		local tile = Kit.IconTile(icon, tileColor(entry), size, { Parent = holder })
		tile.Size = UDim2.fromScale(1, 1)
	end
end

-- the effect pill text: "+50% EXP · 15 MIN" (owner, 23 Oct: short enough for the tile: "+100%" -> "2x", and a long effect
-- drops the time, which the strip still says)
local function effectText(entry): string
	if entry.section == "Supplements" and not entry.product then
		local item = Boosts.ById[entry.key]
		local short = string.gsub(item.short or item.text, "^%+100%%", "2x")
		local full = short .. (if item.duration then " · " .. string.upper(item.duration) else "")
		return if #full > 20 then short else full
	elseif entry.section == "Style" then
		return STYLE_KIND[entry.style.kind] or ""
	elseif entry.section == "Gear" then
		return PumpShop.GearBoostText(entry.gear, entry.level)
	elseif entry.product then
		local p = entry.product
		if entry.bundle then return bundleText(p) end -- (6 Nov) "3 TITAN + 5 GAINS + 5 STAMINA"
		if p.key == "ShakePack" then return Monetization.Effects.ShakePackSize .. " SHAKES" end
		if p.dnaTokens then return p.dnaTokens .. " REROLLS" end
		return "1 REROLL"
	elseif entry.section == "DnaLab" then
		return "1 REROLL"
	elseif entry.section == "Plates" then
		return if (entry.plate.index or 0) == 0 then "TODAY'S PLATES" else "+10% WEIGHT"
	end
	return ""
end

-- the item flies from its tile to the Inventory button (after a buy)
local function flyToInventory(entry, from: GuiObject?)
	local target = nil
	local hud = player.PlayerGui:FindFirstChild("MainHud")
	target = hud and hud:FindFirstChild("Inventory", true)
	local gui = Theme.ScreenGui({ Name = "BuyFly", DisplayOrder = 60, Parent = player.PlayerGui })
	gui.IgnoreGuiInset = true
	local start = if from then from.AbsolutePosition + from.AbsoluteSize / 2 else Vector2.new(require(game:GetService("ReplicatedStorage").Shared.UI.Layout).Screen().X / 2, require(game:GetService("ReplicatedStorage").Shared.UI.Layout).Screen().Y / 2)
	local goal = if target and target.AbsoluteSize.X > 0 then target.AbsolutePosition + target.AbsoluteSize / 2 else Vector2.new(60, require(game:GetService("ReplicatedStorage").Shared.UI.Layout).Screen().Y / 2)
	local holder = New("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(start.X, start.Y + 58), Size = UDim2.fromOffset(56, 56),
		Parent = gui })
	setIcon(holder, entry)
	local TweenService = game:GetService("TweenService")
	TweenService:Create(holder, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(goal.X, goal.Y + 58), Size = UDim2.fromOffset(26, 26) }):Play()
	task.delay(0.6, function()
		gui:Destroy()
		if target then
			local scale = target:FindFirstChild("BuyPop") or New("UIScale", { Name = "BuyPop", Parent = target })
			scale.Scale = 1.2
			TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end
	end)
end

-- an item's colour (gear: its next level's, or the one you have)
function tileColor(entry): Color3
	local color = entry.color or Colors.Gold
	if entry.section == "Alters" then
		color = AlterThemes.Get(entry.alter.number).accent
	end
	if color == Color3.fromHex("#303035") then color = Color3.fromHex("#8A8790") end -- (Basic black: readable)
	return color
end

local tilesByKey = {}
local lastBuyTile = nil
local function buy(entry, ...)
	lastBuyTile = tilesByKey[entry.key]
	remote:FireServer("Buy", shopId, ...)
end

-- (prompts 57 / 60) a Robux buy: Roblox's purchase prompt; when Roblox says it went through, the item flies to the
-- Inventory (ProcessReceipt gives it on the server)
local pendingRobux = nil -- { entry, tile, id, placement }
-- (owner, 5 Nov: SUPPLEMENTS SELL MORE) where this window was opened from, for the GAINS / STAMINA sales per placement:
-- "PumpShop" (its counter), "HudSlot" (the HUD's "+" boost slot), "SuppStamina" / "SuppPR" (the "See boost" cards)
local placement = "PumpShop"
local function logShop(event: string, offer: string)
	Remotes.PlayerAction:FireServer("ShopEvent", { event = event, offer = offer })
end
-- (owner, 7 Dec: "GIFT option for every gamepass and product") a Gift button after the Robux buy buttons: the shared kit
-- picker (Shared/UI/GiftPicker), with chips for the pack sizes; the server does the rest (PassSocialService)
local function addGift(choices, order: number?)
	local GiftPicker = require(Shared.UI.GiftPicker)
	local first = nil
	for _, c in ipairs(choices) do if GiftPicker.Can(c.kind, c.key) then first = first or c end end
	if not first then return end
	addButton("Gold", "Gift", 96, function() GiftPicker.Open(first.kind, first.key, { choices = if #choices > 1 then choices else nil, back = function() modal.open() end }) end, order or 9)
end
local function promptRobux(entry, product)
	-- (6 Nov) a placeholder (Studio test only): not set up yet
	if product and not product.id and Monetization.ShowPlaceholders() then
		Notify.Toast("Not set up yet", product.name .. " has no product id yet (Config/Products).", "zap", Colors.Gold, "placeholder")
		return
	end
	if not product or not product.id then return end
	pendingRobux = { entry = entry, tile = tilesByKey[entry.key], id = product.id,
		placement = if product.supplement or product.start or product.items then placement else nil }
	MarketplaceService:PromptProductPurchase(player, product.id)
end
MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, productId, purchased)
	local pending = pendingRobux
	if userId ~= player.UserId or not pending or pending.id ~= productId then return end
	pendingRobux = nil
	if purchased then
		Audio.PlayUI("ShopBuy")
		pcall(flyToInventory, pending.entry, pending.tile)
		if pending.placement then logShop("OfferBought", pending.placement) end
	end
end)

local function showStrip(entry)
	if not entry then
		strip.Visible = false
		return
	end
	strip.Visible = true
	stripLine.RichText = false
	setIcon(stripIcon, entry)
	stripName.Text = string.upper(entry.name)
	local color = tileColor(entry)
	paintStrip(color)
	stripGlow.ImageColor3 = color
	strip.Edge.Color = color
	clearButtons()
	local price = priceOf(entry)
	local afford = price ~= nil and coins() >= price
	if entry.section == "Supplements" and not entry.product then
		local item = Boosts.ById[entry.key]
		local have = (data().items or {})[entry.key] or 0
		stripLine.Text = item.text .. " Lasts " .. item.duration .. ". You have " .. have .. "."
		-- (6 Nov) TITAN x1 starts right away; the bigger packs go to the inventory
		if entry.packs and entry.packs[1] and entry.packs[1].start then
			stripLine.Text = item.text .. " " .. item.duration .. ". x1 starts now; the others go to ITEMS. You have " .. have .. "."
		end
		if entry.packs then
			-- (prompt 57) Robux: x1 and x5 (BEST only when x5 is cheaper per item)
			-- (owner, 5 Nov) the x5's tag says the real saving in Robux: "SAVE 26 R$" (5 x the x1 price minus the x5 price)
			local single = robuxPrice(entry.packs[1])
			for i, count in ipairs(entry.counts or { 1, 5 }) do
				local product = entry.packs[count]
				local cost = robuxPrice(product)
				if not Monetization.Shown(product) then
					addButton("Disabled", "x" .. count .. " soon", 128, function() end, i)
				elseif have + count > Boosts.MaxCount then
					addButton("Disabled", "x" .. count .. " max", 128, function() end, i)
				else
					local save = if count > 1 and cost ~= nil and single ~= nil then single * count - cost else 0
					local best = if save > 0 then "SAVE " .. save .. " R$" else nil
					addButton("Green", "x" .. count, 128, function() promptRobux(entry, product) end, i, cost, best, "robux")
				end
			end
			local choices = {}
			for _, count in ipairs(entry.counts or { 1, 5 }) do
				local product = entry.packs[count]
				if product then table.insert(choices, { kind = "product", key = product.key, label = "x" .. count, width = 72 }) end
			end
			addGift(choices)
			return
		end
		for i, quantity in ipairs(shop().quantities or { 1, 5 }) do
			if quantity <= 5 then
				local cost = (price or 0) * quantity
				-- (BEST only when the bigger pack is cheaper per item; today it's the same price each)
				local best = quantity > 1 and cost / quantity < (price or 0)
				addButton(if coins() >= cost then "Green" else "Disabled", "x" .. quantity, 128, function()
					buy(entry, "Supplements", entry.key, quantity)
				end, i, cost, best)
			end
		end
	elseif entry.section == "Gear" then
		-- (prompt 59) the level's boost on its half of the body; the best level you own is the one that counts
		local best = gearBest(entry.gear)
		local level = entry.level
		local groups = string.lower(table.concat(entry.gear.groups, ", "))
		local parts = { string.format("+%d%% EXP on the %s (%s).", math.floor(level.bonus * 100 + 0.5), string.lower(entry.gear.half), groups) }
		if best then table.insert(parts, "You have " .. best.name .. ".") elseif level.index > 1 then table.insert(parts, "Replaces Basic.") end
		stripLine.Text = table.concat(parts, " ")
		if isOwned(entry) then
			addButton("Gold", "Owned", 150, function() end, 1)
		elseif not table.find(shop().gear, level.id) then
			addButton("Quiet", "Go to Coach Dex", 200, function()
				modal.close()
				UIBus.GoCoach:Fire()
			end)
		elseif (best and best.index or 0) + 1 ~= level.index then
			addButton("Disabled", "Buy " .. PumpShop.GearLevels[(best and best.index or 0) + 1].name .. " first", 210, function() end, 1)
		else
			addButton(if afford then "Green" else "Disabled", "Buy " .. level.name, 210, function()
				buy(entry, "Gear", entry.key)
			end, 1, level.price)
		end
	elseif entry.section == "Style" then
		-- (prompt 61) the preview in its colour, BUY; owned: WEAR / TAKE OFF
		local item = entry.style
		local hex = "#" .. Color3.fromHex(item.colors[1]):ToHex()
		local function painted(text) return '<font color="' .. hex .. '">' .. text .. "</font>" end
		stripLine.RichText = true
		if item.kind == "Name" then
			stripLine.Text = "Your name over your head: " .. painted(player.DisplayName) .. (if #item.colors > 1 then " (a gradient)" else "")
		elseif item.kind == "Title" then
			stripLine.Text = "Your title's words in " .. painted(item.variant) .. (if #item.colors > 1 then " (a gradient)" else "") .. "."
		elseif item.kind == "Aura" then
			stripLine.Text = "Your " .. item.aura.name .. " aura in " .. painted(item.variant) .. ". Same effect, new colour."
		else
			stripLine.Text = "Your " .. item.alter.name .. " skin tinted " .. painted(item.variant) .. " (while you wear that skin)."
		end
		local function wearIt(variant)
			Remotes.PlayerAction:FireServer("WearStyle", { kind = item.kind, target = item.aura and item.aura.id or item.alter and item.alter.id, variant = variant })
		end
		if isOwned(entry) then
			if styleWorn(item) then
				addButton("Quiet", "Take off", 150, function() wearIt(nil) end, 1)
			else
				addButton("Gold", "Wear", 150, function() wearIt(item.variant) end, 1)
			end
		else
			addButton(if afford then "Green" else "Disabled", "Buy", 170, function() buy(entry, "Style", entry.key) end, 2, item.price)
		end
	elseif entry.product then
		-- (prompts 57 / 60) a Robux product: BUY opens Roblox's purchase prompt
		local product = entry.product
		local cost = robuxPrice(product)
		local line = entry.sub
		if entry.bundle then
			-- (6 Nov) a bundle: what it holds, what you have of it, its true saving (+ BEST VALUE)
			local items = data().items or {}
			local have = {}
			for _, c in ipairs(bundleContents(product)) do table.insert(have, (items[c.id] or 0) .. " " .. (SHORT_NAME[c.id] or c.id)) end
			local separate = separatePrice(product)
			stripLine.Text = product.text .. (if separate then " (" .. separate .. " R$ separately.)" else "") .. " You have " .. table.concat(have, ", ") .. "."
			local save = bundleSave(product)
			local best = bestBundleKey() == product.key
			local tagWords = if save and save > 0 then "SAVE " .. save .. " R$" else nil
			addButton("Green", if best then "Buy · best value" else "Buy", if best then 200 else 170, function() promptRobux(entry, product) end, 1, cost, tagWords, "robux")
			addGift({ { kind = "product", key = product.key } })
			return
		end
		if product.key == "DnaToken" or product.dnaTokens then line ..= " You have " .. (data().dnaTokens or 0) .. "." end
		if product.key == "ShakePack" then line ..= " You have " .. ((data().items or {}).Shake or 0) .. " shakes." end
		stripLine.Text = line
		local save = nil
		if product.dnaTokens then
			local single = robuxPrice(Monetization.ProductByKey.DnaToken)
			if single and cost and cost / product.dnaTokens < single then
				save = math.floor((1 - cost / (single * product.dnaTokens)) * 100)
			end
		end
		addButton("Green", "Buy", 170, function() promptRobux(entry, product) end, 1, cost, save and save > 0 and ("SAVE " .. save .. "%") or nil, "robux")
		addGift({ { kind = "product", key = product.key } })
	elseif entry.section == "Alters" then
		local progress = alterProgress()
		local status = alterStatus(entry, progress)
		local n = entry.alter.number
		stripName.Text = "ALTER " .. n .. ": " .. string.upper(entry.alter.name)
		if n < progress.next then
			stripLine.Text = "Done. Wear this skin from ITEMS > ALTERS."
		elseif status == "SOON" then
			stripLine.Text = "Coming soon in an update."
		else
			stripLine.Text = string.format("Goal: %s exp in every group. Gains %s after.", Muscles.FormatSmall(Muscles.Shown(Alters.Goal(n))), Alters.BonusText(n))
		end
		addButton("Quiet", "My skins", 130, function()
			modal.close()
			UIBus.OpenInventory:Fire("Alters")
		end, 1)
		if n == progress.next and progress.ready then
			addButton("Gold", "Alter now", 150, function()
				modal.close()
				UIBus.StartAlter:Fire()
			end, 2)
		end
	elseif entry.section == "Plates" then
		-- (7 Nov part 9) STANDARD: owned; a tier: what it does, BUY (the next one only), OWNED
		local index = entry.plate.index or 0
		local owned = platesOwned()
		if index == 0 then
			stripLine.Text = "Today's plates: 45 lb, with 5-35 lb change plates. Free, on every machine."
			addButton("Gold", "Owned", 150, function() end, 1)
		else
			stripLine.Text = "Heavier weights on EVERY machine: 13 more steps, +10% on its top weight. Each step opens as your total EXP grows."
			if index <= owned then
				addButton("Gold", "Owned", 150, function() end, 1)
			elseif index ~= owned + 1 then
				addButton("Disabled", "Buy " .. PlateTiers.List[owned + 1].name .. " first", 220, function() end, 1)
			else
				-- (9 Dec, live bug "72 BUY taps, 1 plate": BUY was green on coins alone; the server then said no for the EXP and
				-- the toast could sit under the shop) the button itself says what's missing: EXP first, then coins
				-- (9 Dec, plate wall Fix A) the main muscle at the tier's first step (PlateTiers.CanBuy), shown as how far
				local need = PlateTiers.BuyNeedExp(index)
				local have = PlateTiers.BestMainExp(data())
				if not PlateTiers.CanBuy(data(), index) then
					local pct = math.clamp(math.floor(have / math.max(need, 1) * 100), 0, 99)
					stripLine.Text = "Heavier weights on EVERY machine. Needs " .. Muscles.FormatSmall(need, 3) .. " total EXP (you have " .. Muscles.FormatSmall(have, 3) .. "). Keep lifting!"
					addButton("Disabled", pct .. "% THERE", 220, function() end, 1)
				elseif not afford then
					stripLine.Text = "Heavier weights on EVERY machine. Not enough coins yet: lift and collect more."
					addButton("Disabled", "Buy " .. entry.plate.name, 210, function() end, 1, price)
				else
					addButton("Green", "Buy " .. entry.plate.name, 210, function()
						if os.clock() - (entry.lastTap or 0) < 0.8 then return end
						entry.lastTap = os.clock()
						buy(entry, "Plates", entry.key)
					end, 1, price)
				end
			end
		end
	elseif entry.section == "DnaLab" then
		stripLine.Text = string.format("Use tokens in Genetics. You have %d.", data().dnaTokens or 0)
		addButton(if afford then "Green" else "Disabled", "Buy", 150, function()
			lastBuyTile = tilesByKey[entry.key]
			Remotes.PlayerAction:FireServer("BuyDnaToken")
		end, 1, price or 0)
	end
end

-- the Champion gear's border: a gold highlight runs round it
local spinning = {}
local sliding = {} -- (owner, 23 Oct) a STYLE gradient on a tile slides slowly from side to side
task.spawn(function()
	while true do
		task.wait(1 / 30)
		if modal.isOpen() then
			for gradient in pairs(spinning) do
				if gradient.Parent then gradient.Rotation = (os.clock() * 90) % 360 else spinning[gradient] = nil end
			end
			local x = 0.35 * math.sin(os.clock() * 0.9)
			for gradient in pairs(sliding) do
				if gradient.Parent then gradient.Offset = Vector2.new(x, 0) else sliding[gradient] = nil end
			end
		end
	end
end)
-- (owner, 23 Oct) a STYLE tile's art: your name (a title colour: your title) written big in that colour
local function styleArt(tile: GuiObject, item)
	local words = player.DisplayName
	if item.kind == "Title" then
		local titles = data().titles
		local title = type(titles) == "table" and titles.equipped and Titles.ById[titles.equipped]
		words = if title then title.name else "YOUR TITLE"
	end
	local colors = Style.Decode(table.concat(item.colors, ",")) or { Color3.new(1, 1, 1) }
	local text = Kit.Text({ Name = "Art", Text = string.upper(words), Font = "Chunky", TextSize = 24, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 36),
		Size = UDim2.new(1, -14, 0, 40), TextColor3 = if #colors > 1 then Color3.new(1, 1, 1) else colors[1], ZIndex = 4, Parent = tile })
	text.TextWrapped = true
	Kit.Fit(text, 24, 11, 2)
	if #colors > 1 then
		sliding[New("UIGradient", { Color = Style.Sequence(colors), Parent = text })] = true
	end
end
-- (owner, 23 Oct) a small section label in the STYLE row ("NAME TAG", "TITLE COLOUR"), written upwards
local function sectionLabel(text: string, order: number)
	local cell = New("Frame", { Name = "Label_" .. text, LayoutOrder = order, BackgroundTransparency = 1, Size = UDim2.fromOffset(20, TILE_H), Parent = grid })
	local label = Kit.Text({ Name = "Text", Text = text, Font = "Chunky", TextSize = 12, TextColor3 = Colors.Muted, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(TILE_H, 18), Rotation = -90, Parent = cell })
	label.TextWrapped = false
end

-- (prompt 54, 23 Oct) the ALTERS tab works like the Inventory's Looks > Alters (Shared/UI/AltersPanel, shop mode): the
-- tiles on the left (the path, bicep icons, ??? undiscovered), the picked one in a detail panel on the right with ALTER
-- NOW / WHAT TO TRAIN / OWNED + MY SKINS. It opens on the next alter.
-- (owner, 6 Nov: PUMP SHOP UPDATE) the featured card's frame: a warm dark panel round the tile and the preview, a running gold
-- highlight on its edge (the Champion border's), the looping TITAN MODE preview of you, and its exact numbers under it
local FEATURE_W = 118
local function featuredFrame(cell: Frame, entry)
	local frame = New("Frame", { Name = "Featured", BackgroundColor3 = Color3.fromHex("#2A1D08"), Size = UDim2.fromScale(1, 1), ZIndex = 1, Parent = cell }, {
		New("UICorner", { CornerRadius = UDim.new(0, 12) }),
	})
	themedBackground(frame, 12, UDim2.new(1, -FEATURE_W / 2 - 3, 0.45, 0), { 70, 120 })(Colors.Gold)
	local edge = New("UIStroke", { Name = "Edge", Color = Color3.new(1, 1, 1), Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = frame })
	local gradient = New("UIGradient", { Name = "Spin", Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromHex("#C98A12")),
		ColorSequenceKeypoint.new(0.45, Color3.fromHex("#F6C75A")), ColorSequenceKeypoint.new(0.5, Color3.fromHex("#FFF3C4")),
		ColorSequenceKeypoint.new(0.55, Color3.fromHex("#F6C75A")), ColorSequenceKeypoint.new(1, Color3.fromHex("#C98A12")) }), Parent = edge })
	spinning[gradient] = true
	TitanPreview.Attach(frame, { Size = UDim2.fromOffset(FEATURE_W - 6, TILE_H - 34), Position = UDim2.fromOffset(TILE_W + 6, 4), ZIndex = 2 })
	-- the exact numbers the tile's pill can't hold
	local item = Boosts.ById[entry.key]
	local pill = New("Frame", { Name = "More", BackgroundColor3 = PILL_DARK, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0, TILE_W + 3 + FEATURE_W / 2, 1, -8),
		Size = UDim2.fromOffset(FEATURE_W - 14, 20), ZIndex = 5, Parent = frame }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIStroke", { Color = Colors.Gold, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	local words = if item and item.effects and item.effects.endless then "∞ STAMINA · " .. string.upper(item.duration or "") else string.upper(item and item.duration or "")
	local text = Kit.Text({ Name = "Text", Text = words, Font = "Chunky", TextSize = 11, Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -12, 1, 0), ZIndex = 6, Parent = pill })
	text.TextWrapped = false
	text.TextTruncate = Enum.TextTruncate.None
	for _, c in ipairs(text:GetChildren()) do if c:IsA("UITextSizeConstraint") then c:Destroy() end end
	text.TextScaled = true
	New("UITextSizeConstraint", { MaxTextSize = 11, MinTextSize = 6, Parent = text })
	local title = Kit.Text({ Name = "Mode", Text = "TITAN MODE", Font = "Chunky", TextSize = 13, TextColor3 = Colors.Gold, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0, TILE_W + 3 + FEATURE_W / 2, 0, 6), Size = UDim2.fromOffset(FEATURE_W - 10, 16), ZIndex = 6, Parent = frame })
	Kit.Fit(title, 13, 9)
	return frame
end
-- a small tag on a tile's top edge: "x3" (owned, top right), "SAVE 19 R$" (bottom of the top edge, centre), "BEST VALUE" (top left)
local function cornerTag(tile: GuiObject, words: string, kind: string)
	local gold = kind ~= "owned"
	local width = math.max(30, 8 + #words * 6.4)
	local pos = if kind == "owned" then UDim2.new(1, -4, 0, 4) elseif kind == "best" then UDim2.new(0, 4, 0, -8) else UDim2.new(0.5, 0, 0, 4)
	local anchor = if kind == "owned" then Vector2.new(1, 0) elseif kind == "best" then Vector2.new(0, 0) else Vector2.new(0.5, 0)
	if kind == "save" and tile:FindFirstChild("Tag_best") then pos = UDim2.new(1, -4, 0, 12) anchor = Vector2.new(1, 0) end
	local tag = New("Frame", { Name = "Tag_" .. kind, BackgroundColor3 = if gold then Color3.fromHex("#F6C75A") else PILL_DARK, AnchorPoint = anchor, Position = pos,
		Size = UDim2.fromOffset(width, 16), ZIndex = 9, Parent = tile }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIStroke", { Color = if gold then Color3.fromHex("#1A1006") else Colors.Gold, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	local label = Kit.Text({ Name = "Text", Text = words, Font = "Title", TextSize = 11, TextColor3 = if gold then Color3.fromHex("#120B03") else Colors.Gold,
		Size = UDim2.fromScale(1, 1), ZIndex = 10, Parent = tag })
	label:SetAttribute("KeepFont", true)
	label.FontFace = Theme.UIFonts.Display
	if gold then
		for _, child in ipairs(label:GetChildren()) do
			if child:IsA("UIStroke") or child.Name == "TextStroke" then child:Destroy() end
		end
	end
	return tag
end

local AltersPanel = require(Shared.UI.AltersPanel)
local altersPanel = AltersPanel.Build(modal.body, { mode = "shop", columns = 3, onClose = function() modal.close() end })
local altersWasShown = false
-- (owner, 4 Nov: "replace coach dex ALTERS with SKINS tab") Coach Dex's SKINS tab: the same skin cards as the Inventory's
-- LOOKS > SKINS (Shared/UI/SkinsPanel: wear an owned one, tap one you don't own = Roblox's purchase prompt)
local skinsPanel = require(Shared.UI.SkinsPanel).Build(modal.body)
ClientData.Changed:Connect(function(path)
	if (path[1] == "alter" or path[1] == "olympian") and skinsPanel.frame.Visible then skinsPanel.refresh() end
end)

-- (prompt 59) GEAR: two rows, LIFTING BELT and WRIST WRAPS: the piece's name and its half of the body on the left, then its
-- BASIC and PRO tiles side by side (picture, name, the boost in a slim pill, the price or OWNED; picked = the gold glow)
local GEAR_LABEL_W, GEAR_TILE_W = 128, 212
local gearRows = New("Frame", { Name = "GearRows", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -(STRIP_H + 4)), Visible = false, Parent = modal.body }, {
	New("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	New("UIPadding", { PaddingLeft = UDim.new(0, TILE_GLOW), PaddingRight = UDim.new(0, TILE_GLOW), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) }),
})
local function gearTile(row: Instance, entry, order: number)
	local color = tileColor(entry)
	local isPicked = picked.Gear == entry.key
	local cell = New("Frame", { Name = entry.key, LayoutOrder = order, BackgroundTransparency = 1, Size = UDim2.new(0, GEAR_TILE_W, 1, 0), Parent = row })
	local tile = New("TextButton", { Name = "Tile", Text = "", AutoButtonColor = false, BackgroundColor3 = color:Lerp(Color3.new(0, 0, 0), 0.85), Size = UDim2.fromScale(1, 1),
		ZIndex = 2, Parent = cell }, { New("UICorner", { CornerRadius = UDim.new(0, 12) }) })
	local border = New("UIStroke", { Name = "Border", Color = if isPicked then Colors.Gold else color, Thickness = if isPicked then 2 else 1.5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = tile })
	tilesByKey[entry.key] = tile
	themedBackground(tile, 12, UDim2.new(0, 34, 0.5, 0), { 52, 84 })(color)
	AlterFX.Image(tile, "ember", { Name = "Glow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 34, 0.5, 0), Size = UDim2.fromOffset(78, 78),
		ImageColor3 = color, ImageTransparency = 0.45, ZIndex = 2 })
	New("ImageLabel", { Name = "Icon", BackgroundTransparency = 1, Image = entry.icon, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 34, 0.5, 0), Size = UDim2.fromOffset(52, 52), ZIndex = 3, Parent = tile })
	local name = Kit.Text({ Name = "Name", Text = string.upper(entry.name), Font = "Chunky", TextSize = 15, Position = UDim2.fromOffset(70, 6), Size = UDim2.new(1, -78, 0, 17),
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4, Parent = tile })
	name.TextWrapped = false
	Kit.Fit(name, 15, 9)
	local pill = New("Frame", { Name = "Effect", BackgroundColor3 = PILL_DARK, Position = UDim2.fromOffset(70, 25), Size = UDim2.new(1, -78, 0, 16), ZIndex = 4, Parent = tile }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIStroke", { Color = color, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	local effect = Kit.Text({ Name = "Text", Text = effectText(entry), Font = "Chunky", TextSize = 11, Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -12, 1, 0), ZIndex = 5, Parent = pill })
	effect.TextWrapped = false
	Kit.Fit(effect, 11, 7)
	local props = { Name = "Price", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 70, 1, -6), Size = UDim2.new(1, -78, 0, 20), ZIndex = 4 }
	local priceButton
	if isOwned(entry) then
		priceButton = slimButton(tile, props, "Owned", nil, "owned", 12)
	else
		local price = entry.level.price
		priceButton = slimButton(tile, props, nil, price, if coins() >= price then "plain" else "need", 12)
	end
	priceButton.Activated:Connect(function() tile:SetAttribute("Tap", (tile:GetAttribute("Tap") or 0) + 1) end)
	if isPicked then ReadyGlow.New(tile, { stroke = border, pad = TILE_GLOW }):Set(true, Colors.Gold) end
	local scale = New("UIScale", { Name = "PickScale", Scale = if isPicked then 1 else 0.97, Parent = tile })
	local _ = scale
	local function pick()
		picked.Gear = entry.key
		refresh()
		local now = tilesByKey[entry.key]
		if now then Kit.SelectFeedback(now, strip) end
	end
	tile.Activated:Connect(pick)
	tile:GetAttributeChangedSignal("Tap"):Connect(pick)
end
local function renderGear()
	for _, child in ipairs(gearRows:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
	for order, gear in ipairs(PumpShop.Gear) do
		local row = New("Frame", { Name = gear.id, LayoutOrder = order, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0.5, -3), Parent = gearRows }, {
			New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center }),
		})
		local label = New("Frame", { Name = "Label", LayoutOrder = 0, BackgroundTransparency = 1, Size = UDim2.new(0, GEAR_LABEL_W, 1, 0), Parent = row })
		local title = Kit.Text({ Name = "Title", Text = string.upper(gear.name), Font = "Title", KeepItalic = true, TextSize = 16, AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 20), TextXAlignment = Enum.TextXAlignment.Left, Parent = label })
		Kit.Fit(title, 16, 10)
		Kit.Text({ Name = "Half", Text = string.upper(gear.half), Font = "Chunky", TextSize = 11, TextColor3 = Colors.Muted, Position = UDim2.new(0, 0, 0.5, 2),
			Size = UDim2.new(1, 0, 0, 14), TextXAlignment = Enum.TextXAlignment.Left, Parent = label })
		local n = 0
		for _, entry in ipairs(entries.Gear) do
			if entry.gear == gear then
				n += 1
				gearTile(row, entry, n)
			end
		end
	end
end

-- (owner, 26 Oct: "when I buy something it goes back to the start and I have to scroll all the way back") the grid is
-- rebuilt on every change; on the same shop + tab it keeps where you'd scrolled to
local lastScrollKey = nil
function refresh()
	-- (3 Nov) which shop and tab this is, and whether GEAR is open: Coach Dex's gear tour (TourClient) reads them
	local screen = modal.panel:FindFirstAncestorWhichIsA("ScreenGui")
	if screen then
		screen:SetAttribute("ShopId", shopId)
		screen:SetAttribute("Tab", tab)
		screen:SetAttribute("GearOpen", table.find(shop().tabs, "Gear") ~= nil and sectionOpen("Gear"))
	end
	local scrollKey = tostring(shopId) .. "/" .. tostring(tab)
	local keepScroll = if scrollKey == lastScrollKey then grid.CanvasPosition else nil
	lastScrollKey = scrollKey
	TitanPreview.Detach() -- (6 Nov: the one TITAN preview is taken out before its card goes; the new card takes it again)
	for _, child in ipairs(grid:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
	table.clear(tilesByKey)
	table.clear(spinning)
	table.clear(sliding)
	gearRows.Visible = false
	-- (6 Dec, owner: "make the plateshop first tab of coach dex shop") PLATES: the plate shop's own content (PlateForgeUI,
	-- through UIBus.PlateShopPanel), open to everyone
	local platesPanel = UIBus.PlateShopPanel
	if tab == "Plates" and platesPanel then
		lockNote.Visible = false
		skinsPanel.frame.Visible = false
		altersPanel.frame.Visible = false
		altersWasShown = false
		grid.Visible = false
		strip.Visible = false
		platesPanel.show(modal.body)
		return
	end
	if platesPanel then platesPanel.hide() end
	local open = sectionOpen(tab)
	lockNote.Visible = not open
	local skinsShown = open and tab == "Skins"
	skinsPanel.frame.Visible = skinsShown
	if skinsShown then
		altersPanel.frame.Visible = false
		grid.Visible = false
		strip.Visible = false
		skinsPanel.refresh()
		return
	end
	local altersShown = open and tab == "Alters"
	altersPanel.frame.Visible = altersShown
	if altersShown then
		grid.Visible = false
		strip.Visible = false
		if not altersWasShown then altersPanel.selectNext() else altersPanel.refresh() end
		altersWasShown = true
		return
	end
	altersWasShown = false
	grid.Visible = open
	if not open then
		lockNote.Text = if tab == "Alters" then "BODY ALTERS OPEN AT 6'0\". KEEP GROWING!" elseif tab == "Gear" then "GEAR OPENS AT GROWTH SPURT 2. KEEP TRAINING!" else "OPENS SOON. KEEP TRAINING!" -- (6 Dec: Coach Dex's shop opens on PLATES for everyone)
		strip.Visible = false
		return
	end
	local list = entries[tab]
	if tab == "Supplements" then
		local mine = {}
		for _, id in ipairs(shop().supplements) do
			for _, entry in ipairs(entries.Supplements) do
				if entry.key == id and packsShown(entry) then table.insert(mine, entry) end -- (6 Nov: a pack not set up = hidden)
			end
		end
		-- (owner, 6 Nov: PUMP SHOP UPDATE) the BUNDLES row after the supplements
		if shop().bundles then
			for _, key in ipairs(Monetization.Bundles) do
				local entry = bundleEntry(key)
				if entry then table.insert(mine, entry) end
			end
		end
		-- (prompts 57 / 60) the shop's Robux products after its supplements (Coach Dex: Shake Bundle, DNA tokens)
		for _, key in ipairs(shop().robux or {}) do
			local entry = robuxEntry(key, "Supplements")
			if entry then table.insert(mine, entry) end
		end
		-- Coin items first, then Robux products, preserving order within each currency.
		list = {}
		for _, entry in ipairs(mine) do
			if not entry.product and not entry.packs then table.insert(list, entry) end
		end
		for _, entry in ipairs(mine) do
			if entry.product or entry.packs then table.insert(list, entry) end
		end
		if picked.Supplements and not bodyEntry(list, picked.Supplements) then picked.Supplements = nil end
		for _, entry in ipairs(list) do entry.id = entry.key end
	elseif tab == "Style" then
		-- (prompt 61) STYLE: built fresh (your auras and alters can change)
		list = styleEntries()
		entries.Style = list
		if picked.Style and not bodyEntry(list, picked.Style) then picked.Style = nil end
	elseif tab == "DnaLab" then
		-- the coin token and the Robux x1 / x3 side by side (prompt 60)
		list = table.clone(entries.DnaLab)
		for _, key in ipairs(shop().robuxDna or {}) do
			local entry = robuxEntry(key, "DnaLab")
			if entry then table.insert(list, entry) end
		end
		for _, entry in ipairs(list) do entry.id = entry.key end
		if picked.DnaLab and not bodyEntry(list, picked.DnaLab) then picked.DnaLab = nil end
	elseif tab == "Plates" then
		-- (7 Nov part 9) the next tier to buy is picked (highlighted) when nothing is
		list = entries.Plates
		for _, entry in ipairs(list) do entry.id = entry.key end
		if not picked.Plates or not bodyEntry(list, picked.Plates) then
			local nextOne = PlateTiers.List[platesOwned() + 1]
			picked.Plates = if nextOne then nextOne.id else PlateTiers.List[PlateTiers.Count].id
		end
	elseif tab == "Gear" then
		-- (prompt 59) two rows instead of the tile row
		grid.Visible = false
		gearRows.Visible = true
		for _, entry in ipairs(entries.Gear) do entry.id = entry.key end
		if not picked.Gear or not bodyEntry(entries.Gear, picked.Gear) then
			-- the first level you can buy next, else the first tile
			picked.Gear = entries.Gear[1] and entries.Gear[1].key
			for _, entry in ipairs(entries.Gear) do
				if not isOwned(entry) then
					picked.Gear = entry.key
					break
				end
			end
		end
		renderGear()
		showStrip(bodyEntry(entries.Gear, picked.Gear))
		return
	end
	local altersNow = nil
	if tab == "Alters" then
		list, altersNow = alterEntries()
		local nextAlter = Alters.Get(altersNow.next)
		if not picked.Alters or not bodyEntry(list, picked.Alters) then picked.Alters = nextAlter and nextAlter.id or (list[1] and list[1].key) end
		for _, entry in ipairs(list) do entry.id = entry.key end
	end
	if not picked[tab] and list[1] then picked[tab] = list[1].key end
	local lastKind = nil
	for order, entry in ipairs(list) do
		-- (owner, 23 Oct) STYLE: a label where each kind starts; off sale ones you own: "YOURS"
		if entry.section == "Style" then
			local kind = if entry.style.onSale then entry.style.kind else "Yours"
			if kind ~= lastKind then sectionLabel(if kind == "Yours" then "YOURS" else STYLE_KIND[kind] or "", order * 2 - 1) end
			lastKind = kind
		end
		if shopId == "Pump" and (tab == "Supplements" or tab == "DnaLab") and not entry.bundle then
			local paid = entry.product ~= nil or entry.packs ~= nil
			local prev = list[order - 1]
			local prevPaid = prev and (prev.product ~= nil or prev.packs ~= nil)
			if not prev or paid ~= prevPaid then sectionLabel(if paid then "ROBUX" else "COINS", order * 2 - 1) end
		end
		if entry.bundle and not (list[order - 1] and list[order - 1].bundle) then sectionLabel("BUNDLES", order * 2 - 1) end
		local color = tileColor(entry)
		local champion = false -- (prompt 59: no Champion gear on sale; its running gold border is kept for later)
		local isPicked = picked[tab] == entry.key
		-- (6 Nov) the featured card (TITAN SERUM): the tile + its looping TITAN MODE preview beside it, in one gold frame
		local featured = tab == "Supplements" and shop().featured ~= nil and entry.key == shop().featured
		-- (a cell per tile: the picked tile's glow sits beside it, outside the list layout)
		local cell = New("Frame", { Name = entry.key, LayoutOrder = order * 2, BackgroundTransparency = 1,
			Size = UDim2.fromOffset(if featured then TILE_W + FEATURE_W + 6 else TILE_W, TILE_H), Parent = grid })
		if featured then featuredFrame(cell, entry) end
		local tile = New("TextButton", { Name = "Tile", Text = "", AutoButtonColor = false, BackgroundColor3 = color:Lerp(Color3.new(0, 0, 0), 0.85),
			Size = if featured then UDim2.fromOffset(TILE_W, TILE_H) else UDim2.fromScale(1, 1), ZIndex = 2, Parent = cell }, { New("UICorner", { CornerRadius = UDim.new(0, 12) }) })
		local border = New("UIStroke", { Name = "Border", Color = if isPicked then Colors.Gold else color, Thickness = if isPicked then 2 else 1.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = tile })
		tilesByKey[entry.key] = tile
		-- the soft background in its colour, faint rings behind the icon, a dark gradient at the bottom for the words
		themedBackground(tile, 12, UDim2.new(0.5, 0, 0, 36), { 64, 104 })(color)
		New("Frame", { Name = "Shade", BackgroundColor3 = Color3.new(0, 0, 0), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.58),
			ZIndex = 1, Parent = tile }, {
			New("UICorner", { CornerRadius = UDim.new(0, 12) }),
			New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.25) }),
		})
		-- the icon, centred on a glow in its colour (a name / title colour: your name or title written in it)
		AlterFX.Image(tile, "ember", { Name = "Glow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 36), Size = UDim2.fromOffset(96, 96),
			ImageColor3 = color, ImageTransparency = if entry.section == "Style" then 0.7 else 0.4, ZIndex = 2 })
		if entry.section == "Style" and (entry.style.kind == "Name" or entry.style.kind == "Title") then
			styleArt(tile, entry.style)
		elseif entry.section == "Plates" then
			local holder = New("Frame", { Name = "Icon", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 36), Size = UDim2.fromOffset(62, 62),
				ZIndex = 3, Parent = tile })
			plateView(holder, entry, 3)
		else
			local holder = New("Frame", { Name = "Icon", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 36), Size = UDim2.fromOffset(52, 52),
				ZIndex = 3, Parent = tile })
			local icon = iconOf(entry)
			if entry.icons then
				-- (6 Nov) a bundle: its tubs side by side, the middle one in front
				local n = #entry.icons
				for i, id in ipairs(entry.icons) do
					local x = if n == 1 then 0.5 else (i - 1) / (n - 1)
					local spread = if n == 2 then 0.9 else 1.5 -- (two tubs sit closer together)
					New("ImageLabel", { Name = "Tub" .. i, BackgroundTransparency = 1, Image = id, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5 - spread / 2 + x * spread, 0.5), Size = UDim2.fromScale(if i == math.ceil(n / 2) then 1.05 else 0.85, if i == math.ceil(n / 2) then 1.05 else 0.85),
						ZIndex = if i == math.ceil(n / 2) then 4 else 3, Parent = holder })
				end
			elseif string.sub(icon, 1, 13) == "rbxassetid://" then
				New("ImageLabel", { BackgroundTransparency = 1, Image = icon, ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = holder })
			else
				Kit.IconTile(icon, color, 52, { Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = holder })
			end
		end
		-- the name: white, stroked; (5 Nov fonts pass: 13 px minimum) one line, or two when it can't fit ("STAMINA SUPPLEMENT")
		local name = Kit.Text({ Name = "Name", Text = string.upper(entry.name), Font = "Chunky", TextSize = 16, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, 84),
			Size = UDim2.new(1, -12, 0, 26), TextYAlignment = Enum.TextYAlignment.Bottom, ZIndex = 4, Parent = tile })
		Kit.Fit(name, 16, Theme.FitMinTextSize, 2)
		-- the effect: a slim dark pill outlined in its colour
		local effect = effectText(entry)
		if effect ~= "" then
			local pill = New("Frame", { Name = "Effect", BackgroundColor3 = PILL_DARK, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 85), Size = UDim2.new(1, -14, 0, 17),
				ZIndex = 4, Parent = tile }, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
				New("UIStroke", { Color = color, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
			})
			local text = Kit.Text({ Name = "Text", Text = effect, Font = "Chunky", TextSize = 11, Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -12, 1, 0), ZIndex = 5, Parent = pill })
			text.TextWrapped = false
			-- (6 Nov) the whole effect always fits (it was cut to "x2 AUTO REP..."): it scales down to 7 px
			text.TextTruncate = Enum.TextTruncate.None
			for _, c in ipairs(text:GetChildren()) do if c:IsA("UITextSizeConstraint") then c:Destroy() end end -- (the kit's own min)
			text.TextScaled = true
			New("UITextSizeConstraint", { MaxTextSize = 11, MinTextSize = 6, Parent = text })
		end
		-- the price: a slim graphite button with a coin (can't afford: red + NEED x MORE; owned gear: gold OWNED)
		local price = priceOf(entry)
		local priceProps = { Name = "Price", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 107), Size = UDim2.new(1, -16, 0, 22), ZIndex = 4 }
		local priceButton = nil
		if entry.section == "Alters" then
			local status = alterStatus(entry, altersNow)
			priceButton = slimButton(tile, priceProps, status, nil, if entry.alter.number < altersNow.next then "owned" else "plain", 12)
		elseif isOwned(entry) then
			local worn = entry.section == "Style" and styleWorn(entry.style)
			priceButton = slimButton(tile, priceProps, if worn then "Worn" else "Owned", nil, "owned", 13)
		elseif entry.product or entry.packs then
			-- (prompts 57 / 60) Robux: the Robux icon and the price (a special: its x1 price; not set up yet: SOON)
			local product = entry.product or entry.packs[1]
			if Monetization.Shown(product) then
				priceButton = slimButton(tile, priceProps, nil, robuxPrice(product), "plain", 13, "robux")
			else
				priceButton = slimButton(tile, priceProps, "Soon", nil, "off", 12)
			end
		elseif price then
			local afford = coins() >= price
			priceButton = slimButton(tile, priceProps, nil, price, if afford then "plain" else "need", 13)
			if not afford then
				local need = Kit.Text({ Name = "Need", Text = "NEED " .. Kit.Format(price - coins()) .. " MORE", Font = "Chunky", TextSize = 9, TextColor3 = Color3.fromHex("#D0D0D0"),
					AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 130), Size = UDim2.new(1, -12, 0, 11), ZIndex = 4, Parent = tile })
				Kit.Fit(need, 9, 7)
			end
		end
		-- (the price button picks the tile too: buying is in the strip)
		if priceButton then priceButton.Activated:Connect(function() tile:SetAttribute("Tap", (tile:GetAttribute("Tap") or 0) + 1) end) end
		-- (6 Nov) how many you own (a Robux supplement), and a bundle's true saving + BEST VALUE
		if entry.packs then
			local have = (data().items or {})[entry.key] or 0
			if have > 0 then cornerTag(tile, "x" .. have, "owned") end
		elseif entry.bundle then
			local save = bundleSave(entry.product)
			if bestBundleKey() == entry.product.key then cornerTag(tile, "BEST VALUE", "best") end
			if save and save > 0 then cornerTag(tile, "SAVE " .. save .. " R$", "save") end
		end
		if champion then
			-- the Champion gear's border: a gold highlight runs round it
			border.Color = Color3.new(1, 1, 1)
			local gradient = New("UIGradient", { Name = "Spin", Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromHex("#C98A12")),
				ColorSequenceKeypoint.new(0.45, Color3.fromHex("#F6C75A")), ColorSequenceKeypoint.new(0.5, Color3.fromHex("#FFF3C4")),
				ColorSequenceKeypoint.new(0.55, Color3.fromHex("#F6C75A")), ColorSequenceKeypoint.new(1, Color3.fromHex("#C98A12")) }), Parent = border })
			spinning[gradient] = true
		end
		-- picked: the gold outline with the soft glow (the champion keeps its own running highlight)
		if isPicked then
			ReadyGlow.New(tile, { stroke = if champion then nil else border, pad = TILE_GLOW }):Set(true, Colors.Gold)
		end
		local scale = tile:FindFirstChild("PickScale") or New("UIScale", { Name = "PickScale", Parent = tile })
		scale.Scale = if isPicked then 1 else 0.96
		tile:SetAttribute("Picked", isPicked)
		local function pick()
			-- (prompt 54) the grid is rebuilt: the new tile does the bounce and the select sound
			picked[tab] = entry.key
			refresh()
			local now = tilesByKey[entry.key]
			if now then Kit.SelectFeedback(now, strip) end
		end
		tile.Activated:Connect(pick)
		tile:GetAttributeChangedSignal("Tap"):Connect(pick)
	end
	local current = nil
	for _, entry in ipairs(list) do
		if entry.key == picked[tab] then current = entry end
	end
	showStrip(current)
	if keepScroll then
		grid.CanvasPosition = keepScroll
		task.spawn(function() -- (the automatic canvas size settles a frame later)
			game:GetService("RunService").Heartbeat:Wait()
			if lastScrollKey == scrollKey then grid.CanvasPosition = keepScroll end
		end)
	end
end

modal.prewarm = function() refresh() end -- (loading screen warm-up, Kit.PrewarmAll)

function openOn(section: string?, newShop: string?, from: string?)
	placement = from or "PumpShop"
	-- (6 Dec, owner: "make the plateshop first tab of coach dex shop") the PLATE SHOP is Coach Dex's PLATES tab now (its
	-- content is PlateForgeUI's): anything that opened the plate shop opens his shop on that tab
	if newShop == "Forge" then newShop, section = "Coach", "Plates" end
	if newShop and PumpShop.Shops[newShop] then
		shopId = newShop
		if newShop == "Pump" and section == "Supplements" then
			picked.Supplements = nil
			grid.CanvasPosition = Vector2.zero
		end
	end
	-- (the PLATES content is 280 px tall: a shop with that tab gets a 50 px taller window)
	modal.group.Size = UDim2.fromOffset(W, (if table.find(shop().tabs, "Plates") then H_PLATES else H) + Kit.HeaderExtra)
	showShopTabs()
	if section and not table.find(shop().tabs, section) then section = "Supplements" end
	if section then
		tab = section
		modal.selectTab(section)
	end
	refresh()
	if not modal.isOpen() then
		UIBus.PanelOpened("PumpShop")
		modal.open()
		Audio.PlayUI("Whoosh")
	end
end
UIBus.RegisterPanel("PumpShop", function() modal.close() end)
-- (owner, 5 Nov) GAINS / STAMINA from anywhere (Robux only): the HUD's "+" slot and the "See boost" cards open this window
-- as the "Boosts" shop (one SUPPLEMENTS tab), on the supplement they're about (focus = its id)
UIBus.OpenBoostShop.Event:Connect(function(from: string?, focus: string?)
	if focus then picked.Supplements = focus end
	openOn("Supplements", "Boosts", from or "HudSlot")
end)

ClientData.Changed:Connect(function(path)
	local key = path[1]
	if modal.isOpen() and (key == "coins" or key == "items" or key == "cosmetics" or key == "dnaWeek" or key == "dnaTokens" or key == "growthSpurts"
		or key == "style" or key == "auras" or key == "alter" or key == "plateTiers") then refresh() end
	if key == "trainers" and modal.isOpen() then pcall(updateCollected) end
end)

-- (prompt 59) once, after the gear migration: what changed, and the coins given back for straps / sleeves
local playerEvent = Remotes:WaitForChild("PlayerEvent") :: RemoteEvent
playerEvent.OnClientEvent:Connect(function(kind, info)
	if kind ~= "GearSimpler" then return end
	local refund = type(info) == "table" and tonumber(info.refund) or 0
	Notify.Reward("GEAR GOT SIMPLER!", "Belt = lower body, Wraps = upper body." .. (if refund > 0 then " +" .. Kit.Format(refund) .. " COINS refunded." else ""),
		"dumbbell", Colors.Gold, "QuestClaim", "gear59")
end)

remote.OnClientEvent:Connect(function(kind, info)
	info = type(info) == "table" and info or {}
	if kind == "Open" then
		openOn(info.section, info.shop)
	elseif kind == "Failed" then
		Notify.Toast("Can't buy that", tostring(info.text or ""), "coin", Colors.Red, "pumpfail")
	elseif kind == "Bought" then
		Audio.PlayUI("ShopBuy")
		-- (prompt 47) the item flies into the Inventory button
		local entry = nil
		for _, list in pairs(entries) do
			for _, e in ipairs(list) do
				if e.key == info.id or (e.gear and info.id and string.sub(info.id, 1, #e.gear.id + 1) == e.gear.id .. "_") then entry = e end
			end
		end
		if entry then pcall(flyToInventory, entry, lastBuyTile) end
		if info.section == "Style" then
			local found = bodyEntry(entries.Style, info.id)
			Notify.Reward("NEW STYLE", (found and found.name or "Style") .. " · wearing it now", "sparkles", Colors.Gold)
		end
		if info.section == "Plates" then
			local tier = PlateTiers.ById[info.id]
			picked.Plates = info.id -- (stays on the bought card: a second tap lands on OWNED, never on the next tier's BUY)
			-- (owner, 5 Nov) the forge window's FORGE MOMENT ends with its own toast (PlateForgeUI)
			local _ = tier
		end
		if info.section == "Gear" then
			local item = Cosmetics.ById[info.id]
			Notify.Reward("NEW GEAR", (item and item.name or "Gear") .. " · wearing it now", "dumbbell", Colors.Gold)
		end
		if modal.isOpen() then refresh() end
	elseif kind == "Teleported" then
		Notify.Hint("Welcome to the PUMP SHOP! Walk up to the counter.")
	elseif kind == "TeleportedCoach" then
		-- the camera behind you, looking at him (it kept its old angle and could end up inside the gym's front wall)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local camera = workspace.CurrentCamera
		if root and camera then
			local look = root.CFrame.LookVector
			camera.CFrame = CFrame.lookAt(root.Position - look * 10 + Vector3.new(0, 4, 0), root.Position + look * 6)
		end
		-- (9 Dec: the shop opens with the teleport now; no "Talk to Coach Dex to shop." hint)
	end
end)

------------------------------------------------------------------------
-- Go to the shop (10 s cooldown): the Shop window's link (prompt 28; was a left menu tile)
------------------------------------------------------------------------
local lastGo = -math.huge
local function goToShop()
	if os.clock() - lastGo < PumpShop.TeleportCooldown then
		Notify.Show(string.format("Wait %d s to go to the PUMP SHOP again.", math.ceil(PumpShop.TeleportCooldown - (os.clock() - lastGo))), nil, "pumpwait")
		return
	end
	lastGo = os.clock()
	remote:FireServer("Teleport")
end
UIBus.GoPumpShop.Event:Connect(goToShop)
-- (prompt 31) the Shop window's "Coach Dex" link: to his counter in the Starter Gym (10 s cooldown, checked on the server)
local lastCoach = -math.huge
UIBus.GoCoach.Event:Connect(function()
	if os.clock() - lastCoach < PumpShop.CoachTeleportCooldown then
		Notify.Show(string.format("Wait %d s to go to Coach Dex again.", math.ceil(PumpShop.CoachTeleportCooldown - (os.clock() - lastCoach))), nil, "coachwait")
		return
	end
	lastCoach = os.clock()
	remote:FireServer("TeleportCoach")
end)

------------------------------------------------------------------------
-- "You can afford: ..." (a newly affordable gear level or apparel item; at most every AffordEvery seconds)
------------------------------------------------------------------------
local affordGui = Theme.ScreenGui({ Name = "PumpShopAfford", DisplayOrder = 47, Enabled = false, Parent = player:WaitForChild("PlayerGui") })
affordGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
local affordRoot = Kit.Root(affordGui)
local affordButton = if require(Shared.Config.GlowUI).On("Hud") then require(Shared.UI.GlowHud).Note({ Name = "Afford", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 96), Parent = affordRoot }) else Kit.Button("Gold", "", { Name = "Afford", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 96), Parent = affordRoot },
	{ height = 44, textSize = 14, icon = "coin" })
Kit.OnTopbar(function() affordButton.Position = UDim2.new(0.5, 0, 0, Kit.UnderTopbar(affordRoot) + 40) end)
local announced = {} -- [key] = true (this session)
local lastAfford = -math.huge
local affordToken = 0
local affordAtCoach = false -- (prompt 31) the newly affordable level is sold by Coach Dex (Basic / Pro), not the PUMP SHOP
affordButton.Activated:Connect(function()
	affordGui.Enabled = false
	if affordAtCoach then UIBus.GoCoach:Fire() else goToShop() end
end)

local function checkAfford()
	if not player:GetAttribute("PumpShop") or os.clock() - lastAfford < PumpShop.AffordEvery or UIBus.MenuOpen or UIBus.TopBusy() then return end
	local best = nil
	for _, section in ipairs({ "Gear" }) do
		if sectionOpen(section) then
			for _, entry in ipairs(entries[section]) do
				local price = priceOf(entry)
				local key = entry.key .. "@" .. tostring(price)
				local mine = gearBest(entry.gear)
				local nextUp = (mine and mine.index or 0) + 1 == entry.level.index -- (prompt 59: only the next level)
				if price and nextUp and not isOwned(entry) and not announced[key] and coins() >= price and (not best or price > best.price) then
					best = { entry = entry, price = price, key = key }
				end
			end
		end
	end
	if not best then return end
	announced[best.key] = true
	lastAfford = os.clock()
	local name = best.entry.level.name .. " " .. best.entry.gear.name
	affordAtCoach = table.find(PumpShop.Shops.Coach.gear, best.entry.level.id) ~= nil
	Kit.SetButton(affordButton, nil, "You can afford: " .. name .. "!")
	affordGui.Enabled = true
	Audio.PlayUI("QuestClaim")
	affordToken += 1
	local mine = affordToken
	-- (23 Dec: it covered the NEW PERSONAL RECORD banner) it steps aside while a banner, card or story line holds the top
	task.spawn(function()
		local untilT = os.clock() + 6
		while affordToken == mine and affordGui.Enabled and os.clock() < untilT do
			affordButton.Visible = not UIBus.TopBusy()
			task.wait(0.05)
		end
		if affordToken == mine then affordGui.Enabled = false end
	end)
end
task.spawn(function()
	ClientData.Get()
	-- (things already affordable when you join don't all pop up at once: only what becomes affordable later)
	task.wait(20)
	for _, section in ipairs({ "Gear" }) do
		for _, entry in ipairs(entries[section]) do
			local price = priceOf(entry)
			if price and coins() >= price then announced[entry.key .. "@" .. tostring(price)] = true end
		end
	end
	while true do
		task.wait(5)
		pcall(checkAfford)
	end
end)