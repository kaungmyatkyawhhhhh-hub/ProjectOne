-- IconMenus.ShopPages (first update after the Christmas publish; switch IconShopPages): the Shop's BEST, BOOSTS and PACKS pages. Drawing: Monetization/2026-12-25 money swarm/NEW SHOP three pages.jpg.
-- It only DRAWS. What is sold, owned and restricted, and the one buy path stay in StoreClient; every number comes from the configs, every price from Roblox (ctx.live).
local Shared = script.Parent.Parent.Parent
local M = require(script.Parent)
local IconArt = require(game:GetService("ReplicatedStorage").Shared.Config.IconArt)
local Shop = require(script.Parent.Shop)
local Glow = require(script.Parent.Parent.Glow)
local Config = Shared.Config
local Money = require(Config.Monetization)
local Boosts = require(Config.Boosts)
local Trainers = require(Config.Trainers)
local C = M.Color
local LEFT, TOP = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
local LINE = C.Coin -- (the one result line of a card)
local GREEN = Color3.fromHex("#7DFF9A")
local FOREVER = "Yours forever"
local Pages = {}

------------------------------------------------------------------ numbers from the configs
local function short(n: number): string -- 10000 -> 10K
	if n >= 1e6 then return (string.format("%.1f", n / 1e6):gsub("%.0$", "")) .. "M" end
	return if n >= 1e4 then (string.format("%.1f", n / 1e3):gsub("%.0$", "")) .. "K" else tostring(math.floor(n))
end
local function pct(x: number): string return "+" .. math.floor((x - 1) * 100 + 0.5) .. "%" end
local function minutes(id: string): string return math.floor(Boosts.ById[id].seconds / 60 + 0.5) .. " min" end
local function times(x: number): string return (string.format("%.1f", x):gsub("%.0$", "")) .. "x" end
local FX = Money.Effects
-- the next Growth Spurt that gives a trainer slot for free
local function freeSlotAt(spurts: number): number?
	local best = nil
	for _, at in ipairs({ Trainers.SpurtSlotAt, table.unpack(Trainers.EarnedSlotsAt or {}) }) do
		if at > spurts and (not best or at < best) then best = at end
	end
	return best
end
function Pages.AutoNote(): string? -- (the honest line on Auto Rep's own page; nil when auto reps pay in full)
	local share = require(Config.SetPay).AutoShare
	return if share >= 1 then nil elseif share == 0.5 then "Auto reps earn half the set pay" else "Auto reps earn " .. math.floor(share * 100 + 0.5) .. "% of the set pay"
end

------------------------------------------------------------------ what each card says: icons, name, yellow result line, small line
local function icon(art: string, size: number?, dx: number?, dy: number?) return { art, size or 104, dx or 0, dy or 0 } end
-- a card's words for `key`; nil = this page has no card for it
local WORDS: { [string]: (entry: any, ctx: any) -> any } = {
	DoubleGains = function() return { { icon(IconArt.For("DoubleGains", "star_blue")) }, "2x EXP", "+10 > +" .. 10 * FX.DoubleGains, FOREVER } end,
	AutoLift = function() return { { icon("dumbbell", 100), icon("auto", 48, 56, 48) }, "Auto Rep", "Lifts for you", FOREVER } end,
	DoubleCoins = function() return { { icon("coins") }, "2x Coins", "100 > " .. 100 * FX.DoubleCoins, FOREVER } end,
	Pumped = function() return { { icon("flame") }, "Pumped", pct(FX.PumpedGains) .. " EXP", FOREVER } end,
	EndlessStamina = function() return { { icon(IconArt.For("EndlessStamina", "bolt"), 98, 2, 2) }, "Stamina", "Never runs out", FX.EndlessStaminaMinutes .. " min" } end,
	LiftBoost2x = function() local b = Boosts.ById.LiftBoost return { { icon(IconArt.For("LiftBoost2x", "star_blue")) }, times(b.effects.gains) .. " EXP", "+10 > +" .. 10 * b.effects.gains, minutes("LiftBoost") } end,
	Supp_ElitePreWorkout_1 = function() return { { icon("pump", 100, 2, 2) }, "Pump", pct(Boosts.ById.ElitePreWorkout.effects.repSpeed) .. " speed", minutes("ElitePreWorkout") } end,
	ServerBoost = function() return { { icon(IconArt.For("ServerBoost", "sound"), 100, 0, 2) }, "Party", times(FX.ServerBoostGains) .. " for all", FX.ServerBoostMinutes .. " min" } end,
	DnaToken = function() return { { icon("dna", 98, 2, 0) }, "DNA", "1 gene roll", "Chances" } end,
	DnaTokenPack = function(entry) return { { icon(IconArt.For(entry.item.key, "dna"), 98, 2, 0) }, "DNA x" .. entry.item.dnaTokens, entry.item.dnaTokens .. " gene rolls", "Chances" } end,
	AuraRollsLink = function() return { { icon("star_fire") }, "Aura Rolls", "10 auras" } end,
	SuppLink = function() return { { icon(IconArt.For("SuppLink", "gymbag")) }, "More boosts", "Speed, stamina" } end,
}
WORDS.DnaTokenPack10 = WORDS.DnaTokenPack
local PILE = { CoinsSmall = 1, CoinsMedium = 1, CoinsLarge = 2, CoinsHuge = 3 } -- (the pile grows with the pack, so no two look the same)
local function pile(n: number)
	if n == 1 then return { icon("coins", 84, 10, 12) } end
	if n == 2 then return { icon("coins", 74, -6, 4), icon("coins", 74, 36, 26) } end
	return { icon("coins", 68, 18, -8), icon("coins", 68, -10, 34), icon("coins", 68, 44, 34) }
end
local function wordsOf(entry, ctx)
	local item = entry.item
	if item.coins then return { if M.A then { icon(IconArt.For(item.key, "coins")) } else pile(PILE[item.key] or 1), short(ctx.coinsOf(item)), "Coins" } end
	local make = WORDS[item.key]
	return make and make(entry, ctx) or nil
end

------------------------------------------------------------------ pieces
local function draw(parent: Instance, list, x: number, y: number, k: number, gone: boolean?)
	for i, p in ipairs(list) do
		M.Icon(parent, p[1], x + p[3] * k, y + p[4] * k, p[2] * k, { Name = if i == 1 then "Picture" else "Picture" .. i, ImageTransparency = if gone then 0.35 else 0 })
	end
end
local function ownedWord(face: Instance, x: number, y: number, w: number, size: number) M.Text(face, "Owned", size, x, y, w, GREEN, nil, { Name = "Owned" }) end
-- one small card (238 x 151, 262 x 146): picture left, three lines, the button
local function small(parent: Instance, api, entry, words, x: number, y: number, w: number, h: number, owned: boolean)
	local face = M.Card(parent, entry and entry.item.key or "TrainerOwned", x, y, w, h, M.Of("DoubleGains"), false, if entry then function() api.pick(entry) end else nil, { calm = owned, at = { 52, 50 } })
	draw(face, words[1], if M.A then 5 else 0, -8, if M.A then 0.96 else 1, owned)
	local name, line, sub = words[2], words[3], words[4]
	local big = #name < 9
	local tx, tw = 100, w - 106
	M.Text(face, name, if big then 27 else 21, tx, if big then 11 else 14, tw, nil, nil, { Name = "Name" })
	M.Text(face, line, if #line < 12 then 18 else 16, tx, 43, tw, LINE, nil, { Name = "Line" })
	if sub and sub ~= "Chances" then M.Text(face, sub, 15.3, tx, if h < 145 then 65 else 67, tw, nil, nil, { Name = "Sub" }) end
	local by, bw, bx = h - (if h < 145 then 47 else 49), w - 27, 13
	if owned then ownedWord(face, 13, by + 9, bw, 24) return end
	local text, robux, kind = api.button(entry)
	if sub == "Chances" then -- (a random item: its chances are one tap away, before the price)
		-- (beside it, never above it: their finger rooms must not touch, or a tap on Chances could buy)
		api.press(face, "Chances", "Chances", false, "glass", bx, by, 102, 41, 17, function() api.chances(entry) end)
		bx, bw = bx + 110, bw - 110
	end
	if text then api.press(face, "Buy", text, robux, kind, bx, by, bw, 41, 23, function() api.buy(entry) end) end
end

------------------------------------------------------------------ BEST
local function vip(parent: Instance, api, entry, owned: boolean)
	local face = M.Card(parent, "VIP", 0, 0, 306, 308, M.Of("VIP"), false, function() api.pick(entry) end, { at = { 153, 140 } })
	-- you, on the left; the card's rim cuts the arms, never an edge in the middle of the card
	local room = Glow.New("Frame", { Name = "You", ClipsDescendants = true, Position = UDim2.fromOffset(4, 26), Size = UDim2.fromOffset(298, 278) }, face)
	local head = api.picture(room, entry, 117, 134, 190)
	if M.On("Live") and head then Shop.Live(room, head, -76, 0, 374, 278) end
	M.Text(face, "VIP", 50, 12, 24, 110, nil, LEFT, { Rotation = -6 })
	M.Icon(face, "crown", 2, -15, 50, { Name = "Crown", Rotation = -16 })
	-- (look A: the three perks stand on one dark strip, never on your arm)
	if M.A then M.Tile(Glow.New("Frame", { Name = "Perks", Position = UDim2.fromOffset(202, 12), Size = UDim2.fromOffset(92, 202) }, face), M.Of("DoubleGains"), 92, 202, { at = false, k = 0.7 }) end
	for i, perk in ipairs({ { "coins", pct(FX.VIPCoins) }, { "star_blue", pct(FX.VIPGains) }, { "barbell", "VIP Gym" } }) do
		local y = 8 + (i - 1) * 66 + (if M.A then 6 else 0)
		M.Icon(face, IconArt.Small(perk[1]), if M.A then 225 else 220, y, if M.A then 44 else 54, { Name = "Perk" .. i })
		M.Text(face, perk[2], if i == 3 then 19 else 24, 196, y + (if M.A then 39 else 38), 102, if M.A then nil else LINE, nil, { Name = "PerkWord" .. i })
	end
	if owned then ownedWord(face, 14, 258, 278, 32) return end
	local text, robux, kind = api.button(entry)
	if text then api.press(face, "Buy", text, robux, kind, 14, 252, 278, 46, 28, function() api.buy(entry) end) end
end
local BEST = { "DoubleGains", "AutoLift", "DoubleCoins", "Pumped" }
local function best(body: Instance, api)
	local ctx = api.ctx
	local star = ctx.entry("VIP")
	if star and ctx.soldOut(star) then star = nil end
	local left = if star then 318 else 0
	if star then
		vip(body, api, star, ctx.owned(star))
		api.shown(star)
	end
	local n, w = 0, if star then 238 else 397
	for _, key in ipairs(BEST) do
		local entry = ctx.entry(key)
		if entry and not ctx.soldOut(entry) then
			small(body, api, entry, wordsOf(entry, ctx), left + n % 2 * (w + 8), n // 2 * 157, w, 151, ctx.owned(entry))
			api.shown(entry)
			n += 1
		end
	end
end

------------------------------------------------------------------ BOOSTS
-- the six of the first screen, then coins and the bigger packs under them
local FIRST = { "EndlessStamina", "LiftBoost2x", "Supp_ElitePreWorkout_1", "Trainer", "ServerBoost", "DnaToken" }
local COINS = { "CoinsSmall", "CoinsMedium", "CoinsLarge", "CoinsHuge" }
local MORE = { "DnaTokenPack", "AuraRollsLink", "DnaTokenPack10", "SuppLink" }
-- the trainer card: the next slot you can buy, or "Owned" with every slot open
local function trainer(ctx)
	local spurts, slots = ctx.spurts(), ctx.slots()
	local picture = { icon("whistle", 98, 2, 2) }
	if slots >= Trainers.MaxSlots then return nil, { picture, "Trainer", "All " .. Trainers.MaxSlots .. " slots" }, true end
	for _, key in ipairs(Trainers.SlotPasses) do
		local entry = ctx.entry(key)
		if not entry or ctx.soldOut(entry) and not ctx.owned(entry) then return nil, nil, false end
		if not ctx.owned(entry) then
			local at = freeSlotAt(spurts)
			return entry, { picture, "Trainer", "One more now", if at then "Free at Spurt " .. at else nil }, false
		end
	end
	return nil, { picture, "Trainer", "Both slots" }, true
end
local function boostList(ctx)
	local list, coinsAt = {}, nil
	local function add(key: string)
		local entry = ctx.entry(key)
		if entry and not ctx.soldOut(entry) then table.insert(list, { entry, wordsOf(entry, ctx), false }) return true end
		return false
	end
	for _, key in ipairs(FIRST) do
		if key == "Trainer" then
			local entry, words, owned = trainer(ctx)
			if words then table.insert(list, { entry or false, words, owned }) end
		else add(key) end
	end
	for _, key in ipairs(COINS) do
		local at = #list + 1
		if add(key) then coinsAt = coinsAt or at end
	end
	for _, key in ipairs(MORE) do add(key) end
	return list, coinsAt
end
local function scroller(body: Instance, x: number, w: number, rows: number, step: number): ScrollingFrame -- (12 px of room round the cards: icons and shadows stick out)
	return Glow.New("ScrollingFrame", { Name = "Grid", Position = UDim2.fromOffset(x - 12, -12), Size = UDim2.fromOffset(w + 22, 327), ScrollBarThickness = 5, ScrollBarImageColor3 = C.Quiet, ScrollBarImageTransparency = 0.2,
		ScrollingDirection = Enum.ScrollingDirection.Y, ClipsDescendants = true, CanvasSize = UDim2.fromOffset(0, rows * step + 20) }, body)
end
local STEP = 143 -- (the third row looks out from under the second: there is more below)
local function boosts(body: Instance, api)
	local list, coinsAt = boostList(api.ctx)
	local grid = scroller(body, 0, 802, math.ceil(#list / 3), STEP)
	for i, one in ipairs(list) do
		small(grid, api, one[1] or nil, one[2], 12 + (i - 1) % 3 * 268, 12 + (i - 1) // 3 * STEP, 262, 138, one[3])
	end
	local function seen(from: number, to: number) for i = from, math.min(to, #list) do if list[i][1] then api.shown(list[i][1]) end end end
	seen(1, 6)
	grid:GetPropertyChangedSignal("CanvasPosition"):Connect(function() -- (a row counts as seen when half of it is up)
		seen(7, 3 * math.floor((grid.CanvasPosition.Y + 327 - 12 + STEP / 2) / STEP))
	end)
	if api.ctx.focus() == "Coins" and coinsAt then return grid, Vector2.new(0, (coinsAt - 1) // 3 * STEP) end -- (the coins "+" on the screen opens the Shop here)
	return grid, nil
end

------------------------------------------------------------------ PACKS
-- what is inside: { icon, amount, word }
local function inside(key: string, ctx)
	local out = {}
	local function add(n: number?, art: string, text: string, word: string) if (n or 0) > 0 then table.insert(out, { art, text, word }) end end
	local p = if key == "StarterPack" then Money.StarterPack else Money.PremiumPack
	add(1, "coins", short(ctx.packCoins(key)), "Coins")
	add(p.TrainerRolls, "whistle", "x" .. (p.TrainerRolls or 0), "Rolls")
	add(p.DnaTokens, "dna", "x" .. (p.DnaTokens or 0), "DNA")
	add(p.Shakes, "shaker", "x" .. (p.Shakes or 0), "Shakes")
	local b = p.BoostItem and Boosts.ById[p.BoostItem]
	local mins = if b then math.floor(b.seconds / 60 * (p.BoostItems or 1) + 0.5) else 0
	if b then add(1, IconArt.For("pack:exp", "star_blue"), if mins % 60 == 0 then mins // 60 .. (if mins == 60 then " hour" else " hours") else mins .. " min", times(b.effects.gains) .. " EXP") end
	if (p.RushHours or 0) > 0 and p.Rush.gains > 1 then add(1, IconArt.For("pack:rush", "flame"), pct(p.Rush.gains), p.RushHours .. " hours") end
	return out
end
local function slab(body: Instance, api, entry, w: number)
	local key = entry.item.key
	local face = M.Card(body, key, 0, 0, w, 308, M.Of("VIP"), false, function() api.pick(entry) end, { at = { w / 2, 120 } })
	M.Text(face, entry.item.name, 36, 10, 12, w - 20, nil, nil, { Name = "Name" })
	local list = inside(key, api.ctx)
	local cols = if #list > 3 then 3 else math.max(#list, 1)
	local rows = math.ceil(#list / cols)
	local tw, th = 106, if rows > 1 then 84 else 142
	local gap = 15
	local x0 = (w - cols * tw - (cols - 1) * gap) / 2
	for i, one in ipairs(list) do
		local x, y = x0 + (i - 1) % cols * (tw + gap), 60 + (i - 1) // cols * (th + 6)
		local tile = Glow.New("Frame", { Name = "Inside" .. i, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(tw, th) }, face)
		M.Tile(tile, M.Of("DoubleGains"), tw, th, { at = { tw / 2, th * 0.42 }, k = 0.8 })
		if rows > 1 then
			M.Icon(tile, one[1], 0, 10, 50)
			M.Text(tile, one[2], if #one[2] > 4 then 15.3 else 21, 51, if #one[2] > 4 then 26 else 22, 50)
			M.Text(tile, one[3], 16, 4, 62, tw - 8, LINE)
		else
			M.Icon(tile, one[1], 9, 4, 88)
			M.Text(tile, one[2], 26, 3, 84, tw - 6)
			M.Text(tile, one[3], 18, 3, 114, tw - 6, LINE)
		end
	end
	if rows == 1 then for i = 2, #list do M.Text(face, "+", 40, x0 + (i - 1) * (tw + gap) - gap / 2 - 19, 104, 38, GREEN, nil, { Name = "Plus" }) end end -- (last: over the tiles)
	if rows == 1 then M.Text(face, "One time only", 18, 10, 216, w - 20, nil, nil, { Name = "Sub" }) end
	local text, robux, kind = api.button(entry)
	if text then api.press(face, "Buy", text, robux, kind, 14, if rows == 1 then 246 else 252, w - 28, if rows == 1 then 50 else 46, 29, function() api.buy(entry) end) end
end
local PART = { AutoLift = { "Auto Rep", "dumbbell" }, DoubleGains = { "2x EXP", IconArt.For("DoubleGains", "star_blue") }, VIP = { "VIP", "crown" }, DoubleCoins = { "2x Coins", "coins" } }
-- the real sum of a bundle's parts, live from Roblox: nil when a part has no live price or is not for sale, or when it saves nothing
function Pages.Apart(ctx, entry): number?
	local sum, own = 0, ctx.live(entry)
	for _, key in ipairs(Money.BundleParts(entry.item) or {}) do
		local part = ctx.entry(key)
		local price = part and ctx.live(part)
		if not price or ctx.soldOut(part) then return nil end
		sum += price
	end
	return if own and sum > own then sum else nil
end
local function wide(parent: Instance, api, entry, x: number, y: number, w: number, h: number)
	local ctx = api.ctx
	local parts = Money.BundleParts(entry.item)
	local face = M.Card(parent, entry.item.key, x, y, w, h, M.Of("DoubleGains"), false, function() api.pick(entry) end, { at = if h > 200 then { w / 2, 100 } else { 100, 52 } })
	local name, line, sub, art = entry.item.name, nil, nil, {}
	if parts then
		local names = {}
		for _, key in ipairs(parts) do table.insert(names, PART[key][1]) table.insert(art, PART[key][2]) end
		name, line = table.concat(names, " + "), FOREVER
		local apart = Pages.Apart(ctx, entry)
		sub = if apart then "Apart: " .. apart else nil
	elseif entry.item.key == "PremiumPack" then
		local list = inside("PremiumPack", ctx)
		art, line, sub = { list[1][1], list[2][1] }, "One time only", list[1][2] .. " Coins + more"
	elseif entry.isXPass then
		art, name, line, sub = { "starwings", "gift_red" }, "Christmas Pass", "Until 7 January", "All premium gifts"
	end
	if h > 200 then -- (one row only: the card takes the whole height, big pictures on top)
		local text, robux, kind = api.button(entry)
		M.Icon(face, art[1], w / 2 - 160, 14, 132, { Name = "Picture" })
		if art[2] then
			M.Text(face, "+", 60, w / 2 - 25, 48, 50, GREEN, nil, { Name = "Plus" })
			M.Icon(face, art[2], w / 2 + 28, 14, 132, { Name = "Picture2" })
		end
		M.Text(face, name, 29, 8, 152, w - 16, nil, nil, { Name = "Name" })
		if sub then M.Text(face, sub, 23, 8, 188, w - 16, LINE, nil, { Name = "Line" }) end
		if line then M.Text(face, line, 18, 8, 217, w - 16, nil, nil, { Name = "Sub" }) end
		if text then api.press(face, "Buy", text, robux, kind, 14, 246, w - 28, 50, 29, function() api.buy(entry) end) end
		return
	end
	M.Icon(face, art[1], 12, 10, 82, { Name = "Picture" })
	if art[2] then
		M.Text(face, "+", 40, 84, 32, 38, GREEN, nil, { Name = "Plus" })
		M.Icon(face, art[2], 112, 10, 82, { Name = "Picture2" })
	end
	local tx, tw = 198, w - 204
	M.Text(face, name, if #name > 13 then 20 else 24, tx, 16, tw, nil, nil, { Name = "Name" })
	if sub then M.Text(face, sub, 19, tx, 43, tw, LINE, nil, { Name = "Line" }) end
	if line then M.Text(face, line, 15.3, tx, if sub then 71 else 48, tw, nil, nil, { Name = "Sub" }) end
	local text, robux, kind = api.button(entry)
	if text then api.press(face, "Buy", text, robux, kind, 14, 101, w - 28, 42, 24, function() api.buy(entry) end) end
end
local function packList(ctx)
	local list = {}
	for _, key in ipairs({ "StarterPack", "PremiumPack", "AutoGainsPack", "VipCoinsPack", "XPass_Premium" }) do
		local entry = ctx.entry(key)
		if entry and not ctx.soldOut(entry) and not ctx.owned(entry) then table.insert(list, entry) end
	end
	-- the gold place is for the first pack you can still get; a second one waits under the bundles
	local first = list[1] and (list[1].item.key == "StarterPack" or list[1].item.key == "PremiumPack") and table.remove(list, 1) or nil
	if list[1] and list[1].item.key == "PremiumPack" then table.insert(list, table.remove(list, 1)) end
	return first, list
end
local function packs(body: Instance, api)
	local first, list = packList(api.ctx)
	if first then
		slab(body, api, first, if #list > 0 then 378 else 802)
		api.shown(first)
	end
	if #list == 0 then return nil end
	local left = if first then 390 else 0
	local cols = if first then 1 else 2
	local w = if first then 412 elseif #list == 1 then 802 else 397
	local h = if #list <= cols then 308 else 151
	local grid = scroller(body, left, 802 - left, math.ceil(#list / cols) * (if h > 200 then 2 else 1), 157)
	for i, entry in ipairs(list) do wide(grid, api, entry, 12 + (i - 1) % cols * (w + 8), 12 + (i - 1) // cols * 157, w, h) api.shown(entry) end
	return grid
end

------------------------------------------------------------------ the chances of one DNA roll, before you buy
local function chance(x: number): string
	local text = string.format(if x >= 1 then "%.1f" elseif x >= 0.01 then "%.2f" else "%.3f", x)
	return (string.gsub(string.gsub(text, "0+$", ""), "%.$", "")) .. "%"
end
function Pages.Chances(body: Instance, api, entry)
	local Genetics = require(Config.Genetics)
	local Rarity = api.ctx.rarity
	local face = M.Card(body, "ChancesCard", 0, 0, 802, 308, M.Of("Row"), false, nil, { calm = true, at = false })
	M.Icon(face, "dna", 8, -10, 60)
	M.Text(face, "What can I get?", 27, 74, 14, 400, nil, LEFT, { Name = "Name" })
	M.Text(face, "1 DNA = 1 roll. You pick which:", 16, 330, 21, 330, LINE, nil, { Name = "Line" })
	api.press(face, "Back", "Back", false, "glass", 696, 8, 92, 42, 19, function() api.back() end)
	local genes = table.clone(Genetics.Genes)
	table.sort(genes, function(a, b) return if a.chance ~= b.chance then a.chance > b.chance else a.name < b.name end)
	local function column(title: string, list, x: number, w: number, scroll: boolean)
		M.Text(face, title, 21, x, 62, w, nil, LEFT)
		local row, room = 26, 158
		local well = Glow.New(if scroll then "ScrollingFrame" else "Frame", { Name = title, Position = UDim2.fromOffset(x, 88), Size = UDim2.fromOffset(w, room), ClipsDescendants = true }, face)
		if scroll then well.CanvasSize, well.ScrollBarThickness, well.ScrollBarImageColor3 = UDim2.fromOffset(0, #list * row), 6, C.Quiet end
		for i, one in ipairs(list) do
			M.Text(well, one.name, 17, 2, 4 + (i - 1) * row, w - 92, Rarity(one.rarity), LEFT, { Name = "Row" .. i })
			M.Text(well, chance(one.chance), 17, w - 90, 4 + (i - 1) * row, 74, nil, Enum.TextXAlignment.Right, { Name = "Chance" .. i })
		end
	end
	column("Trait", genes, 20, 318, true)
	column("Height", Genetics.Heights, 368, 194, false)
	column("Body", Genetics.Bodies, 592, 200, false)
	M.Text(face, "Trait: Epic or better by roll " .. Genetics.Pity.Epic, 15.3, 20, 266, 330, nil, LEFT, { Name = "Sub" })
	local text, robux, kind = api.button(entry)
	if text then api.press(face, "Buy", text, robux, kind, 368, 254, 420, 44, 25, function() api.buy(entry) end) end
end

------------------------------------------------------------------ the pages
-- does this page have anything of its own to say about `tab`? (Auras keeps the grid of cards)
function Pages.Has(tab: string): boolean return tab == "Passes" or tab == "Boosts" or tab == "Bundles" end
-- draws the page; gives back its list (it keeps its place when the page is drawn again) and where it should start
function Pages.Draw(body: Instance, tab: string, api): (ScrollingFrame?, Vector2?)
	if tab == "Passes" then best(body, api) return nil, nil end
	if tab == "Boosts" then return boosts(body, api) end
	return packs(body, api), nil
end
-- everything a page shows, in one text: the page is drawn again only when this changes
function Pages.Signature(tab: string, ctx): string
	local out = { tostring(ctx.focus()), tostring(ctx.spurts()), tostring(ctx.slots()) }
	for _, entry in ipairs(ctx.items) do
		if entry.tab == tab then table.insert(out, entry.item.key .. tostring(ctx.soldOut(entry)) .. tostring(ctx.owned(entry)) .. tostring(ctx.live(entry)) .. tostring(ctx.full(entry)) .. (if entry.item.coins then tostring(ctx.coinsOf(entry.item)) else "")) end
	end
	if tab == "Bundles" then for _, key in ipairs(BEST) do local e = ctx.entry(key) table.insert(out, tostring(e and ctx.live(e)) .. tostring(e and ctx.soldOut(e))) end end
	return table.concat(out, "~")
end
return Pages
