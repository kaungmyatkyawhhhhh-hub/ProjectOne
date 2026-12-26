-- LOOK A (owner 26 Dec 2026, "Use A"). Run in Studio (Edit) through MCP execute_luau. Made by mkpatch.py: exact pieces, each must stand once in the live script, else NOTHING is written.
-- The switch GlowUI.Switch.IconLookA is written OFF: off = exactly the look before. Safe to run twice (it stops and says so).
local S = game:GetService("ReplicatedStorage").Shared
local SES = game:GetService("ScriptEditorService")
local PIECES = {
	{ function() return S.Config.IconArt end, [=[
IconArt.Button = { Shop = "basket", Body = "dumbbell_red", Items = "chest_open", More = "book" }
]=], [=[
IconArt.Button = { Shop = "basket", Body = "dumbbell_red", Items = "chest_open", More = "book" }
-- LOOK A (owner 26 Dec "Use A", switch IconLookA): every thing its own real picture, rendered from the game's own models (GYM ARC/Art/UIKit/look_a_26dec). "" = not uploaded: the picture above stands in.
IconArt.Real = {
	armtable = "", arrow = "", aura = "", bag = "", bar1 = "", bar2 = "", bar3 = "",
	bar4 = "", bar5 = "", bar6 = "", bell = "", belt = "", bench = "", bolt = "", cane = "",
	clock = "", coin = "", coins = "", coins1 = "", coins2 = "", coins3 = "", coins4 = "", crew2 = "",
	crewstar = "", crown = "", daily = "", dna = "", dna10 = "", dna3 = "", dumb1 = "",
	dumbred = "", exp = "", exp2 = "", expclock = "", f_BcaaRecovery = "", f_BeastFormula = "", f_CoconutWater = "", f_Creatine = "",
	f_ElitePreWorkout = "", f_GainsSupp = "", f_MassGainer = "", f_MonsterMix = "", f_PreWorkout = "", f_ProteinPowder = "", f_Shake = "", f_StaminaSupp = "",
	f_StarterBoost = "", f_Supplements = "", f_TitanSerum = "", f_WheyIsolate = "", fire = "", gear = "", giftgreen = "", giftpurple = "",
	gifts = "", luck = "", medal = "", more = "", premium = "", pulse = "", rank_BarBender = "",
	rank_Bloodiron = "", rank_Godslayer = "", rank_Goliath = "", rank_Graveborn = "", rank_GymGod = "", rank_GymRat = "", rank_HeavyHitter = "", rank_HollowKing = "",
	rank_IronBeast = "", rank_Juggernaut = "", rank_Leviathan = "", rank_Lifter = "", rank_Nameless = "", rank_Powerhouse = "", rank_Regular = "", rank_Rookie = "",
	rank_Tiny = "", rank_Unkillable = "", rank_WorldBreaker = "", shakes = "", shop = "", sleigh = "", starter = "", stats = "", stamina = "", rush = "",
	 supps = "", tick = "", tire = "", top = "", trash = "", f_GymMeal = "", weight = "",
	whistle = "", whistle2 = "", xmas = "", roll = "",
	s_exp = "", s_bolt = "", s_pulse = "", s_time = "", s_weight = "", s_dna = "", s_crew = "", s_top = "", s_glow = "", s_rep = "", s_luck = "",
}
-- a picture's older name -> the real object that takes its place
IconArt.As = { basket = "shop", book = "more", more = "more", chest_open = "bag", chest_shut = "bag", dumbbell_red = "dumbred", dumbbell = "dumb1", barbell = "weight", star_blue = "exp", star_fire = "aura", star_purple = "aura",
	flame = "fire", treadmill = "pulse", heart = "crew2", trophy = "top", shield = "medal", starwings = "sleigh", flag = "crew2", screen = "medal", scroll = "giftpurple", sound = "bell", calendar = "xmas", gymbag = "bag", shaker = "f_Shake",
	meal = "f_GymMeal", serum = "f_TitanSerum", mix = "f_MonsterMix", beast = "f_BeastFormula", tub = "f_StaminaSupp", pump = "f_ElitePreWorkout", gains = "f_GainsSupp", gift_red = "daily", gift_green = "giftgreen", gift_purple = "giftpurple",
	check = "tick", auto = "clock", wing = "weight" }
-- one thing -> its own picture, where the older set gave several things the same one: item id, Store key, "bar:" .. tier, "rank:" .. id, "pose:" .. id
IconArt.Thing = { Shake = "f_Shake", GymMeal = "f_GymMeal", CoconutWater = "f_CoconutWater", Creatine = "f_Creatine", ProteinPowder = "f_ProteinPowder", Supplements = "f_Supplements", PreWorkout = "f_PreWorkout", MassGainer = "f_MassGainer",
	ElitePreWorkout = "f_ElitePreWorkout", WheyIsolate = "f_WheyIsolate", BcaaRecovery = "f_BcaaRecovery", GainsSupp = "f_GainsSupp", StaminaSupp = "f_StaminaSupp", TitanSerum = "f_TitanSerum", MonsterMix = "f_MonsterMix",
	BeastFormula = "f_BeastFormula", StarterBoost = "f_StarterBoost", LiftBoost = "expclock",
	VIP = "crown", DoubleGains = "exp2", DoubleCoins = "coins", AutoLift = "dumb1", Pumped = "fire", CoinsSmall = "coins1", CoinsMedium = "coins2", CoinsLarge = "coins3", CoinsHuge = "coins4", StarterPack = "starter", PremiumPack = "premium",
	ShakePack = "shakes", ServerBoost = "crewstar", EndlessStamina = "stamina", LiftBoost2x = "expclock", Supp_ElitePreWorkout_1 = "f_ElitePreWorkout", DnaToken = "dna", DnaTokenPack = "dna3", DnaTokenPack10 = "dna10", ExtraTrainer = "whistle",
	ExtraTrainer2 = "whistle2", AuraPack = "aura", AuraRollsLink = "roll", SuppLink = "supps", XPass_Premium = "sleigh", HolidayPass = "cane",
	["bar:0"] = "bar1", ["bar:1"] = "bar2", ["bar:2"] = "bar3", ["bar:3"] = "bar4", ["bar:4"] = "bar5", ["bar:legend"] = "bar6",
	["pose:FrontDoubleBiceps"] = "dumbred", ["pose:FrontLatSpread"] = "weight", ["pose:SideChest"] = "bench", ["pose:AbsAndThigh"] = "belt", ["pose:MostMuscular"] = "armtable", ["pose:BackDoubleBiceps"] = "bar4",
	["pose:HighFive"] = "crew2", ["pose:VictoryWave"] = "tire", ["more:Stats"] = "stats", ["stat:Luck"] = "luck", ["perk:auto"] = "dumb1", ["pack:exp"] = "f_StarterBoost", ["pack:rush"] = "rush" }
local A = require(script.Parent.GlowUI).On("IconLookA")
function IconArt.For(thing: string, old: string?): string? return if A then IconArt.Thing[thing] or old else old end
if A then
	for _, map in ipairs({ IconArt.Item, IconArt.Store }) do for thing, art in pairs(IconArt.Thing) do if map[thing] then map[thing] = art end end end
	for _, id in ipairs({ "CoconutWater", "ProteinPowder", "Supplements", "PreWorkout", "StarterBoost", "LiftBoost" }) do IconArt.Item[id] = IconArt.Thing[id] end
	IconArt.Task.prs, IconArt.Task.groups = "arrow", "bench"
end
-- a small fact beside a number: the same object in one calm colour (coins stay gold: they are money)
local SMALL = { exp = "s_exp", exp2 = "s_exp", bolt = "s_bolt", pulse = "s_pulse", clock = "s_time", weight = "s_weight", dna = "s_dna", crew2 = "s_crew", top = "s_top", aura = "s_glow", dumb1 = "s_rep", luck = "s_luck" }
function IconArt.Small(name: string): string return if A then SMALL[IconArt.As[name] or name] or name else name end
]=] },
	{ function() return S.Config.IconArt end, [=[
function IconArt.Get(name: string): string?
]=], [=[
function IconArt.Get(name: string): string?
	if A then
		local real = IconArt.Real[IconArt.As[name] or name]
		if real and real ~= "" then return real end
	end
]=] },
	{ function() return S.Config.IconArt end, [=[
end
return IconArt
]=], [=[
end
-- the windows older than the kit fetch their pictures from Config/UI, Config/HudIcons and Config/Boosts: old picture id -> the real object
local NAMES = {
	["arrow-big-up"] = "arrow", backpack = "bag", bell = "bell", ["biceps-flexed"] = "dumbred", ["calendar-days"] = "daily", ["clipboard-list"] = "stats", ["list-checks"] = "stats", coin = "coin", ["cup-soda"] = "f_Shake", dumbbell = "dumb1",
	flame = "fire", gift = "daily", ["heart-pulse"] = "pulse", footprints = "pulse", medal = "medal", settings = "gear", ["shopping-cart"] = "shop", sparkles = "luck", star = "exp", timer = "clock", trophy = "top", users = "crew2", zap = "bolt",
	handshake = "crew2", exp = "exp", DNA = "dna", defeat = "armtable",
	energy_smoothie = "f_Shake", chicken_rice = "f_GymMeal", server_boost = "crewstar", top_rank = "top", rush_hour = "rush", max_boost = "arrow", playtime_gift = "daily", gift_rush = "gifts", arm_wrestle = "armtable", spot = "whistle", cardio = "pulse",
	posing = "medal", live_event = "exp", server_update = "bell", plus_crown = "crown", launch_day = "giftpurple",
	supp_shelf = "f_GainsSupp", xpass_premium = "crown", pass_2x_coins = "coins", pass_2x_exp = "exp2", pass_aura_pack = "aura", pass_auto_rep = "dumb1", pass_extra_pet_slot = "whistle", pass_extra_trainer = "whistle", pass_fourth_trainer = "whistle2",
	pass_holiday_pass = "sleigh", pass_pumped = "fire", pass_bundle_auto_2x = "exp2", pass_bundle_vip_2x_coins = "crown", pass_vip = "crown", product_canes_150 = "cane", product_canes_500 = "cane", product_canes_1600 = "cane",
	product_coins_small = "coins1", product_coins_medium = "coins2", product_coins_large = "coins3", product_dna_token = "dna", product_dna_token_x3 = "dna3", product_quest_reroll = "stats", product_shake_bundle = "shakes",
	product_endless_stamina = "stamina", product_starter_pack = "starter", product_premium_pack = "premium",
	Store = "shop", Trainers = "whistle", Inventory = "bag", Stats = "stats", Muscles = "dumbred", Genetics = "dna", Emotes = "medal", Crew = "crew2", PumpShop = "supps", Menu = "more",
}
local swap: { [string]: string }? = nil
function IconArt.Old2New(): { [string]: string } -- { [digits of the old id] = name of the real object }
	if swap then return swap end
	local out = {}
	local function add(id: any, name: string?) local n = string.match(tostring(id), "%d%d%d%d%d+") if n and name and IconArt.Real[name] ~= nil then out[n] = name end end
	local UI = require(script.Parent.UI)
	for _, set in ipairs({ UI.Icon3D, UI.IconArt, UI.BoostIcons, UI.ShopIcons }) do for name, id in pairs(set) do add(id, NAMES[name]) end end
	pcall(function()
		local Hud = require(script.Parent.HudIcons)
		for name, tile in pairs(Hud.Tiles) do add(tile.image, NAMES[name]) end
		add(Hud.Menu.image, "more")
	end)
	for _, set in ipairs({ IconArt.Pack, IconArt.Own }) do for name, id in pairs(set) do add(id, IconArt.As[name] or name) end end
	pcall(function()
		for _, item in pairs(require(script.Parent.Boosts).ById) do for _, value in pairs(item) do if type(value) == "string" and string.find(value, "rbxassetid://", 1, true) then add(value, IconArt.Thing[item.id]) end end end
	end)
	for _, id in pairs(IconArt.Real) do out[string.match(id, "%d+") or ""] = nil end -- (never a new picture)
	swap = out
	return out
end
function IconArt.Fresh(image: string, width: number): string? -- the new picture for an old one, nil = leave it
	if not A then return nil end
	local name = IconArt.Old2New()[string.match(image, "%d%d%d%d%d+") or ""]
	if not name then return nil end
	local real = IconArt.Real[if width > 0 and width < 34 then IconArt.Small(name) else name]
	return if real ~= "" then real else nil
end
return IconArt
]=] },
	{ function() return S.UI.IconMenus end, [=[
		Glow.Piece(face, "halo", 0.8 * k, { ImageColor3 = M.Color.White, ImageTransparency = 0.35 })
		plate(face, "Ring", 7 * k, -4 * k, -4 * k, -4 * k, -(4 + down) * k, M.Color.White)
]=], [=[
		if not Paint.A then Glow.Piece(face, "halo", 0.8 * k, { ImageColor3 = M.Color.White, ImageTransparency = 0.35 }) end
		plate(face, "Ring", 7 * k, -4 * k, -4 * k, -4 * k, -(4 + down) * k, if Paint.A then Color3.fromHex(Paint.Look.Colors.Gold[1]) else M.Color.White)
]=] },
	{ function() return S.UI.IconMenus end, [=[
	if look.ready and not look.picked then Glow.Piece(face, "halo", 0.8 * k, { ImageColor3 = Color3.fromHex(Paint.Look.Ready), ImageTransparency = 0.4 }) end
]=], [=[
	if look.ready and not look.picked and not Paint.A then Glow.Piece(face, "halo", 0.8 * k, { ImageColor3 = Color3.fromHex(Paint.Look.Ready), ImageTransparency = 0.4 }) end
]=] },
	{ function() return S.UI.IconMenus end, [=[
	Paint.Card(face, color, w, h, { k = k, r = look.r, dim = look.calm, ready = look.ready, at = at or nil, foot = not look.bare, down = down, button = look.walk })
]=], [=[
	Paint.Card(face, color, w, h, { k = k, r = look.r, dim = look.calm, ready = look.ready, picked = look.picked, at = at or nil, foot = not look.bare, down = down, button = look.walk })
]=] },
	{ function() return S.UI.IconMenus end, [=[
function M.Under(parent: Instance, z: number?): Frame return New("Frame", { Name = "Skin", Size = UDim2.fromScale(1, 1), ZIndex = z or 0 }, parent) end
]=], [=[
function M.Under(parent: Instance, z: number?): Frame return New("Frame", { Name = "Skin", Size = UDim2.fromScale(1, 1), ZIndex = z or 0 }, parent) end
M.A, M.Caps, M.OnBar = Paint.A, Paint.Caps, Paint.OnBar -- (look A: LookA.luau)
]=] },
	{ function() return S.UI.IconMenus end, [=[
-- a line beside the tabs (Daily): two rows where the bright look has less room
]=], [=[
-- a line beside the tabs (Daily): two rows where the bright look has less room
-- (look A: a tab and a picked card have their own sound, Config/Sounds; every other tap clicks. The shop hands in its own api)
function M.Sound(api, name: string) if M.A then require(Shared.Audio).PlayUI(name) else api.click() end end
]=] },
	{ function() return S.UI.IconMenus end, [=[
	return M.Text(stage, text, 14, x, 10, 780 - x, M.Color.White, nil, { TextWrapped = true, Size = UDim2.fromOffset(780 - x, 38) })
]=], [=[
	if M.A then -- (big enough for a phone: one line, or two short ones)
		local one = #text < 16
		return M.Text(stage, text, if one then 20 else 16, x, if one then 18 else 5, 780 - x, M.OnBar, nil, if one then nil else { TextWrapped = true, Size = UDim2.fromOffset(780 - x, 48) })
	end
	return M.Text(stage, text, 14, x, 10, 780 - x, M.OnBar, nil, { TextWrapped = true, Size = UDim2.fromOffset(780 - x, 38) })
]=] },
	{ function() return S.UI.IconMenus end, [=[
	local p: { [string]: any } = { Name = "Icon", Image = "", ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(s, s) }
]=], [=[
	local p: { [string]: any } = { Name = "Icon", Image = "", ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(s, s) }
	if M.A and art == "coins" and s < 60 then art = "coin" end -- (small: one coin reads better than two piles)
]=] },
	{ function() return S.UI.IconMenus end, [=[
local SKINWORD = { ffd84a = Color3.fromHex("#FFE14F"), ffb35c = Color3.fromHex("#FFD35C"), ["8fd0ff"] = Color3.new(1, 1, 1), ["7dffb0"] = Color3.new(1, 1, 1), c3c8d2 = Color3.fromHex("#DFE4EE") }
]=], [=[
local SKINWORD = { ffd84a = Color3.fromHex("#FFE14F"), ffb35c = Color3.fromHex("#FFD35C"), ["8fd0ff"] = Color3.new(1, 1, 1), ["7dffb0"] = Color3.new(1, 1, 1), c3c8d2 = Color3.fromHex("#DFE4EE") }
if Paint.A then for key, hexa in pairs((Paint.Look :: any).Words) do SKINWORD[key] = Color3.fromHex(hexa) end end
]=] },
	{ function() return S.UI.IconMenus end, [=[
	local edge = p.TextStrokeTransparency < 1
]=], [=[
	local edge = p.TextStrokeTransparency < 1 and p.TextColor3 ~= Paint.TabWord
	if Paint.A and p.Size and not p.TextWrapped then -- (this font's line is higher than its letters: a low box would shrink the word)
		local more = math.max(math.ceil(size * LETTERS.Line) + 1 - p.Size.Y.Offset, 0)
		if p.Size.Y.Scale == 0 and more > 0 then
			p.Size += UDim2.fromOffset(0, more)
			if p.AnchorPoint == nil or p.AnchorPoint.Y == 0 then p.Position = (p.Position or UDim2.fromOffset(x, y - size * 0.085)) - UDim2.fromOffset(0, more / 2) end
		end
	end
]=] },
	{ function() return S.UI.IconMenus end, [=[
	local label = Glow.Text(parent, text, size * LETTERS.Line / 1.219, x, y, w, p)
]=], [=[
	local label = Glow.Text(parent, M.Caps(text), size * LETTERS.Line / 1.219, x, y, w, p)
	if Paint.A then label:GetPropertyChangedSignal("Text"):Connect(function() local caps = M.Caps(label.Text) if caps ~= label.Text then label.Text = caps end end) end
	if Paint.A and p.TextColor3 == Paint.TabWord then return label end
]=] },
	{ function() return S.UI.IconMenus end, [=[
		if size >= 26 then M.Deep(label, size) end
]=], [=[
		if size >= 26 and not Paint.A then M.Deep(label, size) end
]=] },
	{ function() return S.UI.IconMenus end, [=[
	paint(tile, color, size, size, { k = size / 72, r = 7 * size / 72 })
]=], [=[
	paint(tile, if M.A then M.Of("Skate") else color, size, size, { k = size / 72, r = 7 * size / 72 })
]=] },
	{ function() return S.UI.IconMenus end, [=[
		if not label:FindFirstChild("Lower") then New("UIPadding", { Name = "Lower", PaddingTop = UDim.new(0, 4) }, label) end -- (this font has its empty room below)
]=], [=[
		if not label:FindFirstChild("Lower") then New("UIPadding", { Name = "Lower", PaddingTop = UDim.new(0, if Paint.A then 0 else 4) }, label) end -- (this font has its empty room below)
]=] },
	{ function() return S.UI.IconMenus end, [=[
local function wordOf(text: string): number return WORD[text] or #text * 0.6 end
]=], [=[
if Paint.A then WORD = (Paint.Look :: any).Wide end
local function wordOf(text: string): number return WORD[text] or #text * (WORD.Other or 0.6) end
]=] },
	{ function() return S.UI.IconMenus end, [=[
local function tabWidth(text: string, small: boolean?): number return if small then math.max(68, wordOf(text) * 14 + 19) else 53 + wordOf(text) * 15.5 end
]=], [=[
local function tabWidth(text: string, small: boolean?): number return if Paint.A then wordOf(text) * 20 + 22 elseif small then math.max(68, wordOf(text) * 14 + 19) else 53 + wordOf(text) * 15.5 end
]=] },
	{ function() return S.UI.IconMenus end, [=[
	local wide, first = -3, x + 196
]=], [=[
	local wide, first = -3, x + (if Paint.A then 150 else 196)
]=] },
	{ function() return S.UI.IconMenus end, [=[
		first = math.max(x + 70, math.min(first, last - wide))
]=], [=[
		first = if Paint.A then math.max(x + 14, last - wide) else math.max(x + 70, math.min(first, last - wide)) -- (look A: the tabs stand at the right, words only)
]=] },
	{ function() return S.UI.IconMenus end, [=[
	end
	local room = first - x - 74
	Paint.Band(New("Frame", { Name = "Band", Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(836 - x, 56) }, stage), Paint.Of(spec.color or "title"))
	M.Icon(stage, spec.art, x + 4, -2, 58, { Name = "TitleIcon", Rotation = -6 }):SetAttribute("Lean", -6)
	if room >= 56 then M.Text(stage, spec.title, 36, x + 65, 9, room, nil, LEFT, { Name = "Title" }) end
]=], [=[
	elseif Paint.A then first = last end -- (no tabs: the word has the whole bar)
	local room = if Paint.A then first - x - 28 else first - x - 74
	Paint.Band(New("Frame", { Name = "Band", Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(836 - x, 56) }, stage), Paint.Of(if Paint.A then "title" else spec.color or "title"))
	if Paint.A then
		if room >= 56 then M.Text(stage, spec.title, 42, x + 16, 6, room, M.OnBar, LEFT, { Name = "Title" }) end
	else M.Icon(stage, spec.art, x + 4, -2, 58, { Name = "TitleIcon", Rotation = -6 }):SetAttribute("Lean", -6) end
	if room >= 56 and not Paint.A then M.Text(stage, spec.title, 36, x + 65, 9, room, if M.A then M.OnBar else nil, LEFT, { Name = "Title" }) end
]=] },
	{ function() return S.UI.IconMenus end, [=[
		local y, th = if spec.small then 3 else 7, if spec.small then 49 else 41
		local _, face = M.Tap(stage, spec.tabName and id or "Tab" .. id, tx, y, tw, th, function() api.click() spec.pick(id) end)
]=], [=[
		local y, th = if spec.small and not Paint.A then 3 else 7, if spec.small and not Paint.A then 49 else 41
		local _, face = M.Tap(stage, spec.tabName and id or "Tab" .. id, tx, y, tw, th, function() M.Sound(api, "TabTick") spec.pick(id) end)
]=] },
	{ function() return S.UI.IconMenus end, [=[
		local color1, clear = if on == id then Paint.TabWord else nil, { TextStrokeTransparency = if on == id then 1 else 0.35 }
		if spec.small then
]=], [=[
		local color1, clear = if on == id then Paint.TabWord else nil, { TextStrokeTransparency = if on == id then 1 else 0.35 }
		if Paint.A then
			M.Text(face, tab.text, math.min(20, (tw - 10) / wordOf(tab.text)), 2, 18 - y, tw - 4, color1, nil, clear)
		elseif spec.small then
]=] },
	{ function() return S.UI.IconMenus end, [=[
		M.Icon(stage, "coins", tx + 1, 12, 32)
		api.have = M.Text(stage, spec.have(), 18, tx + 32, 20, 778 - tx - 32, if M.Skin() then M.Color.White else M.Color.Coin, LEFT, { Name = "Amount" })
]=], [=[
		if M.A then M.Icon(stage, "coins", tx + 3, 14, 27) else M.Icon(stage, "coins", tx + 1, 12, 32) end
		api.have = M.Text(stage, spec.have(), if M.A then 20 else 18, tx + 32, if M.A then 19 else 20, 778 - tx - 32, if M.A then nil elseif M.Skin() then M.OnBar else M.Color.Coin, LEFT, { Name = "Amount" })
]=] },
	{ function() return S.UI.IconMenus end, [=[
			if not clear then Glow.Image(root, "vignette", { Size = UDim2.fromScale(1, 1) }) end
]=], [=[
			if not clear and not Paint.A then Glow.Image(root, "vignette", { Size = UDim2.fromScale(1, 1) }) end
]=] },
	{ function() return S.UI.IconMenus.Calm end, [=[
local GlowUI = require(Shared.Config.GlowUI)
]=], [=[
local GlowUI = require(Shared.Config.GlowUI)
local IconArt = require(Shared.Config.IconArt)
]=] },
	{ function() return S.UI.IconMenus.Calm end, [=[
M.Icon(boost, "bolt", 3, 1, 27)
]=], [=[
M.Icon(boost, IconArt.Small("bolt"), 3, 1, 27)
]=] },
	{ function() return S.UI.IconMenus.Daily end, [=[
local M = require(script.Parent)
]=], [=[
local M = require(script.Parent)
local IconArt = require(game:GetService("ReplicatedStorage").Shared.Config.IconArt)
]=] },
	{ function() return S.UI.IconMenus.Daily end, [=[
		{ " different muscle groups", " muscles" }, { " on the treadmill", "" }, { " total$", "" }, { "^Set a new PR$", "Lift a new best" } }) do text = string.gsub(text, p[1], p[2]) end
]=], [=[
		{ " different muscle groups", " muscles" }, { " on the treadmill", "" }, { " total$", "" }, { "^Set a new PR$", "Lift a new best" } }) do text = string.gsub(text, p[1], p[2]) end
	if M.A then for _, p in ipairs({ { "shoulders reps", "shoulder reps" }, { "legs reps", "leg reps" }, { "arms reps", "arm reps" } }) do text = string.gsub(text, p[1], p[2]) end end -- (60 shoulder reps)
]=] },
	{ function() return S.UI.IconMenus.Daily end, [=[
		M.Hint(stage, "Miss 2 days: back to day 1!", api.tabsEnd)
]=], [=[
		M.Hint(stage, if M.A then "Miss 2 days:\nback to day 1!" else "Miss 2 days: back to day 1!", api.tabsEnd)
]=] },
	{ function() return S.UI.IconMenus.Daily end, [=[
		M.Text(last, ctx.short(days[7].coins), 34, 102, 240, 92, C.Coin, LEFT)
]=], [=[
		M.Text(last, ctx.short(days[7].coins), 34, 102, 240, 92, if M.A then nil else C.Coin, LEFT)
]=] },
	{ function() return S.UI.IconMenus.Daily end, [=[
			M.Text(card, "x" .. bonus.dna, 28, 118, 130, 100, Color3.fromHex("#FF9AC0"))
]=], [=[
			M.Text(card, "x" .. bonus.dna, 28, 118, 130, 100, if M.A then nil else Color3.fromHex("#FF9AC0"))
]=] },
	{ function() return S.UI.IconMenus.Daily end, [=[
		M.Text(card, ctx.short(bonus.coins), 28, 8, 130, 100, C.Coin)
]=], [=[
		M.Text(card, ctx.short(bonus.coins), 28, 8, 130, 100, if M.A then nil else C.Coin) -- (look A: never gold words on a gold card)
]=] },
	{ function() return S.UI.IconMenus.Daily end, [=[
			M.Icon(face, "trophy", 6, 2, 40)
]=], [=[
			M.Icon(face, IconArt.Small("trophy"), 6, 2, 40)
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
local PLAIN = Paint.Tones(Paint.Of("plain")) -- (cards of older windows)
]=], [=[
local PLAIN = Paint.Tones(Paint.Of("plain")) -- (cards of older windows)
local A = Paint.A -- (look A, switch IconLookA: LookA.luau)
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
local CARD, WELL, WINDOW = ColorSequence.new(PLAIN[2], PLAIN[3]), hex(LOOK.Well[1], LOOK.Well[2]), hex(LOOK.Window[1], LOOK.Window[2])
]=], [=[
local CARD, WELL, WINDOW = ColorSequence.new(PLAIN[2], PLAIN[3]), hex(LOOK.Well[1], LOOK.Well[2]), hex(LOOK.Window[1], LOOK.Window[2])
local RIM = if A then 1 - (LOOK :: any).Calm.rim else 0.35 -- (look A: the gold line of a plain card is dim, as in IconMenus)
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
		nice = string.gsub(nice, "^Not [Ll]ifted [Yy]et$", "None yet") -- (Ranks: it ran into the lift's name)
]=], [=[
		if A then nice = Paint.Caps(string.gsub(label.Text, "#8E8B92", "#DFE4EE")) end
		nice = string.gsub(nice, "^N[Oo][Tt] [Ll]ifted [Yy]et$", if A then "NONE YET" else "None yet") -- (Ranks: it ran into the lift's name)
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
	if not (stroke and stroke:IsA("UIStroke")) then stroke = New("UIStroke", { Name = "TextStroke" }, label) end
]=], [=[
	if not (stroke and stroke:IsA("UIStroke")) then stroke = New("UIStroke", { Name = "TextStroke" }, label) end
	if A then size *= 0.62 end -- (a thin edge: this font is strong by itself)
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
	ember = { art = "gold", text = WHITE, stroke = INK }, tabOn = { art = "tabOn", text = Paint.TabWord }, tab = { art = "tab", text = WHITE, stroke = INK },
]=], [=[
	ember = { art = "gold", text = Paint.OnBar, stroke = if A then nil else INK }, tabOn = { art = "tabOn", text = Paint.TabWord }, tab = { art = "tab", text = WHITE, stroke = INK },
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
		EmberLight = "#FFB35C", EmberDeep = "#B4551A", EmberText = "#14161A" }) do LC[key] = Color3.fromHex(h) end
]=], [=[
		EmberLight = "#FFB35C", EmberDeep = "#B4551A", EmberText = "#14161A" }) do LC[key] = Color3.fromHex(h) end
	if A then for key, h in pairs({ Ember = "#FFD257", EmberLight = "#FFD257", EmberDeep = "#8A6A22", Brass = "#FFD257" }) do LC[key] = Color3.fromHex(h) end end
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
		if seam then seam.Color, seam.Transparency, seam.Thickness = if on then WHITE else INK, 0, if on then 4 else 3 end
]=], [=[
		if seam then seam.Color, seam.Transparency, seam.Thickness = if on then (if A then Color3.fromHex(LOOK.Colors.Gold[1]) else WHITE) else INK, 0, if on then 4 else 3 end
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
		New("ImageLabel", { Name = "PlateRing", Image = require(Shared.Config.GlowUI).Art.soft, ImageColor3 = color or LC.Ash, ImageTransparency = if color then 0.45 else 0.85,
]=], [=[
		if A then color = nil end -- (look A: a soft white light, so a dark thing stands out on dark steel; never a coloured glow)
		New("ImageLabel", { Name = "PlateRing", Image = require(Shared.Config.GlowUI).Art.soft, ImageColor3 = color or LC.Ash, ImageTransparency = if color then 0.45 elseif A then 1 - (LOOK :: any).Calm.pool else 0.85,
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
	New("ImageLabel", { Name = "Rim", Image = IconArt.Shape.rim, ImageColor3 = PLAIN.rim or PLAIN[1], ImageTransparency = 0.35, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(80, 80, 96, 96), SliceScale = 0.18, Position = UDim2.fromOffset(-3, -3), Size = UDim2.new(1, 6, 1, 6) }, face)
]=], [=[
	New("ImageLabel", { Name = "Rim", Image = IconArt.Shape.rim, ImageColor3 = PLAIN.rim or PLAIN[1], ImageTransparency = RIM, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(80, 80, 96, 96), SliceScale = 0.18, Position = UDim2.fromOffset(-3, -3), Size = UDim2.new(1, 6, 1, 6) }, face)
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
	if rim then rim.ImageTransparency = if locked then 0.8 else 0.35 end
]=], [=[
	if rim then rim.ImageTransparency = if locked then 0.8 else RIM end
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
	if look[1] then
]=], [=[
	if A then -- (look A: the bar holds its word alone, big, in every window)
		if art then art.Visible = false end
		if not row:FindFirstChild("BandStart") then New("Frame", { Name = "BandStart", LayoutOrder = -1, Size = UDim2.fromOffset(2, 1), BackgroundTransparency = 1 }, row) end
	elseif look[1] then
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
	title.TextColor3 = WHITE
]=], [=[
	title.TextColor3 = Paint.OnBar
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
	title.TextSize = 33
]=], [=[
	title.TextSize = if A then 37 else 33
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
	Theme.Motion.HoverScale, Theme.Motion.PressScale = 1.05, 0.92
]=], [=[
	Theme.Motion.HoverScale, Theme.Motion.PressScale = 1.05, 0.92
	if A then for _, set in ipairs({ Theme.Fonts, Theme.Font }) do for key in pairs(set) do set[key] = LETTERS end end end -- (look A: prompts, name plates and every older text: the same letters, as high as before)
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
				child.Color, child.Transparency, child.Thickness = if picked then WHITE else INK, 0, if picked then 3.5 elseif name == "well" then 2 else 3
]=], [=[
				child.Color, child.Transparency, child.Thickness = if picked then (if A then Color3.fromHex(LOOK.Colors.Gold[1]) else WHITE) else INK, 0, if picked then 3.5 elseif name == "well" then 2 else 3
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
	if item:IsA("ImageLabel") and item.Image == "rbxassetid://94964296498308" then item.Image = IconArt.Get("coins") or item.Image end -- (one coin picture in every window)
]=], [=[
	if item:IsA("ImageLabel") and item.Image == "rbxassetid://94964296498308" then item.Image = IconArt.Get(if A then "coin" else "coins") or item.Image end -- (one coin picture in every window)
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
		item.Text, item.TextSize, item.TextColor3, item.TextWrapped = "Squat + Bench + Deadlift", 19, WHITE, false
]=], [=[
		item.Text, item.TextSize, item.TextColor3, item.TextWrapped = "Squat + Bench + Deadlift", 19, Paint.OnBar, false
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
			if item.Text == "First win bonus" then item.Text = "Bonus" end
]=], [=[
			if string.lower(item.Text) == "first win bonus" then item.Text = "Bonus" end
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
				local nice = string.gsub(string.gsub(item.Text, "^Next: Growth Spurt", "Next: Spurt"), "^Train next: ([^+]-)%s*%+%d+ more$", "Train: %1")
]=], [=[
				local nice = string.gsub(string.gsub(item.Text, "^Next: Growth Spurt", "Next: Spurt"), "^Train next: ([^+]-)%s*%+%d+ more$", "Train: %1")
				if A then nice = string.gsub(string.gsub(string.upper(item.Text), "^NEXT: GROWTH SPURT", "NEXT: SPURT"), "^TRAIN NEXT: ([^+]-)%s*%+%d+ MORE$", "TRAIN: %1") end
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
				if string.find(item.Text, "^Reach Growth Spurt %d+$") then item.Text = "Locked" return end
				Dress.Lock(tile, not (OPEN[item.Text] or string.find(item.Text, "%%$")))
]=], [=[
				if string.find(string.lower(item.Text), "^reach growth spurt %d+$") then item.Text = "Locked" return end
				Dress.Lock(tile, not (OPEN[item.Text] or OPEN[string.sub(item.Text, 1, 1) .. string.lower(string.sub(item.Text, 2))] or string.find(item.Text, "%%$")))
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
		if mine(item) then return end
		if item:IsA("GuiButton") then task.delay(0.05, function() if item.Parent then plates(item) end end) end
]=], [=[
		if mine(item) then return end
		if A and item:IsA("ImageLabel") and (item.Name == "Light" or item.Name == "Shine") and item:FindFirstAncestor("LiftSoul") then item.ImageTransparency = 1 return end -- (the lifting screen: no glow behind a button or a face)
		if item:IsA("GuiButton") then task.delay(0.05, function() if item.Parent then plates(item) end end) end
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
			boxed(item, 38, Paint.Of(if title and string.find(title.Text, "lose") then "Lose" elseif title and title.Text == "Draw" then "Draw" else "Win"))
]=], [=[
			boxed(item, 38, Paint.Of(if title and string.find(string.lower(title.Text), "lose") then "Lose" elseif title and string.lower(title.Text) == "draw" then "Draw" else "Win"))
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
				title.Position, title.TextColor3 = UDim2.fromOffset(14, 5), WHITE
]=], [=[
				title.Position, title.TextColor3 = UDim2.fromOffset(14, 5), Paint.OnBar
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
			if rolls then rolls.Position = UDim2.new(1, -12, 0, 7) end
]=], [=[
			if rolls then
				rolls.Position = UDim2.new(1, -12, 0, 7)
				if A then for _, d in ipairs({ rolls, table.unpack(rolls:GetDescendants()) }) do if d:IsA("TextLabel") then d.TextColor3 = Paint.OnBar edge(d, d.TextSize) end end end
			end
]=] },
	{ function() return S.UI.IconMenus.Dress end, [=[
		local fix = if SCREENS[item.Name] then screen else words
]=], [=[
		local fix = if SCREENS[item.Name] then screen else words
		if A then
			local old = fix
			fix = function(d: Instance)
				if d:IsA("ImageLabel") or d:IsA("ImageButton") then -- (no picture of the old look in any window)
					local function fresh()
						local new = IconArt.Fresh(d.Image, d.AbsoluteSize.X)
						if new and new ~= d.Image then d.Image, d.ImageColor3 = new, Color3.new(1, 1, 1) end
					end
					fresh()
					d:GetPropertyChangedSignal("Image"):Connect(fresh)
				end
				old(d)
			end
		end
]=] },
	{ function() return S.UI.IconMenus.Items end, [=[
local STAT = { ["EXP"] = "star_blue", ["Coins"] = "coins", ["Rep speed"] = "bolt", ["Stamina regen"] = "treadmill", ["Max stamina"] = "treadmill", ["Luck"] = "gifts", ["Lasts"] = "clock", ["Time"] = "clock",
]=], [=[
local STAT = { ["EXP"] = "star_blue", ["Coins"] = "coins", ["Rep speed"] = "bolt", ["Stamina regen"] = "treadmill", ["Max stamina"] = "treadmill", ["Luck"] = IconArt.For("stat:Luck", "gifts"), ["Lasts"] = "clock", ["Time"] = "clock",
]=] },
	{ function() return S.UI.IconMenus.Items end, [=[
local SHORT = { TitanSerum = "Titan", MonsterMix = "Monster", BeastFormula = "Beast", StaminaSupp = "Recover", ElitePreWorkout = "Pump", GainsSupp = "EXP mix", GymMeal = "Meal", Shake = "Shake" }
]=], [=[
local SHORT = { TitanSerum = "Titan", MonsterMix = if M.A then "Auto Mix" else "Monster", BeastFormula = "Beast", StaminaSupp = "Recover", ElitePreWorkout = "Pump", GainsSupp = "EXP mix", GymMeal = "Meal", Shake = "Shake" }
]=] },
	{ function() return S.UI.IconMenus.Items end, [=[
	local function picture(parent, entry, x, y, s)
]=], [=[
	local function picture(parent, entry, x, y, s)
		if M.A then -- (look A: a real product is slimmer than the old round icons, so it is drawn bigger; the meal is wide: its number stays free)
			if s == 104 then x, y, s = if boostOf(entry) == "GymMeal" then 13 else 22, if boostOf(entry) == "GymMeal" then 3 else -5, if boostOf(entry) == "GymMeal" then 116 else 120
			elseif s == 124 then x, y, s = 71, -22, 134 end
		end
]=] },
	{ function() return S.UI.IconMenus.Items end, [=[
		if entry.key == "roll" then return M.Icon(parent, "star_fire", x, y, s, props) end
]=], [=[
		if entry.key == "roll" then return M.Icon(parent, "star_fire", x, y, s, props) end
		local own = IconArt.For(entry.key, if M.A and string.sub(entry.key, 1, 5) == "rank:" then (if entry.rank then "rank_" .. tostring(entry.rank.id) else "lock") else nil) -- (look A: every bar and every rank its own)
		if own then return M.Icon(parent, own, x, y, s, props) end
]=] },
	{ function() return S.UI.IconMenus.Items end, [=[
			for _, e in ipairs(list()) do table.insert(out, table.concat({ e.key, tostring(e.count), e.main and e.main.text or "", e.chip and e.chip.text or "", tostring(e.equipped), tostring(e.dim), e.sub or "" }, "~")) end
]=], [=[
			for _, e in ipairs(list()) do table.insert(out, table.concat({ e.key, tostring(e.count), e.main and e.main.text or "", e.chip and e.chip.text or "", e.chip2 and e.chip2.text or "", tostring(e.equipped), tostring(e.dim), e.sub or "" }, "~")) end
]=] },
	{ function() return S.UI.IconMenus.Items end, [=[
				local face = M.Card(grid, entry.key, 10 + (i - 1) % cols * 174, 10 + (i - 1) // cols * 157, 164, 150, colorOf(entry), entry == now, function()
					api.click()
]=], [=[
				local face = M.Card(grid, entry.key, 10 + (i - 1) % cols * 174, 10 + (i - 1) // cols * 157, 164, 150, colorOf(entry), entry == now, function()
					M.Sound(api, "Select")
]=] },
	{ function() return S.UI.IconMenus.Items end, [=[
				M.Text(face, Items.Name(entry), 23, 11, 116, 142, if entry.dim then C.Quiet elseif entry.glow then M.Tell(entry.glow) else nil)
]=], [=[
				M.Text(face, Items.Name(entry), 23, 11, 116, 142, if entry.dim then C.Quiet elseif entry.glow and not M.A then M.Tell(entry.glow) else nil)
]=] },
	{ function() return S.UI.IconMenus.Items end, [=[
			M.Text(face, Items.Name(now), 30, 16, 110, 244, if now.glow then M.Tell(now.glow) else nil)
]=], [=[
			M.Text(face, Items.Name(now), 30, 16, 110, 244, if now.glow and not M.A then M.Tell(now.glow) else nil) -- (look A: the rim tells how rare, the name stays white)
]=] },
	{ function() return S.UI.IconMenus.Items end, [=[
				M.Icon(face, fact[1], x0 + (i - 1) * 84 + 21, 146, 42)
]=], [=[
				M.Icon(face, IconArt.Small(fact[1]), x0 + (i - 1) * 84 + 21, 146, 42)
]=] },
	{ function() return S.UI.IconMenus.Items end, [=[
			elseif line ~= "" then M.Text(face, line, 17, 16, 218, 244, C.Coin) end
]=], [=[
			elseif line ~= "" and not now.chip2 then M.Text(face, line, 17, 16, 218, 244, C.Coin) end
]=] },
	{ function() return S.UI.IconMenus.Items end, [=[
				M.Text(face, nextWords, 14, 16, 282, 244, C.Quiet)
]=], [=[
				M.Text(face, nextWords, if M.A then 16 else 14, 16, if M.A then 281 else 282, 244, C.Quiet)
]=] },
	{ function() return S.UI.IconMenus.Items end, [=[
					main.fn()
]=], [=[
					main.fn()
				end)
			end
			if now.chip2 then -- (North Star: the dragon and the star, shown or hidden)
				M.Button(face, "Chip2", "glass", now.chip2.text, 18, 14, 210, 248, 33, function()
					api.click()
					now.chip2.fn()
]=] },
	{ function() return S.UI.IconMenus.Limited end, [=[
local M = require(script.Parent)
]=], [=[
local M = require(script.Parent)
local IconArt = require(game:GetService("ReplicatedStorage").Shared.Config.IconArt)
]=] },
	{ function() return S.UI.IconMenus.Limited end, [=[
		if p.autoRep then add("auto", pct(p.autoRep), "faster Auto Rep", pct(p.autoRep) .. " Auto Rep") end
]=], [=[
		if p.autoRep then add(IconArt.For("perk:auto", "auto"), pct(p.autoRep), "faster Auto Rep", pct(p.autoRep) .. " Auto Rep") end
]=] },
	{ function() return S.UI.IconMenus.Limited end, [=[
		Glow.New("ImageLabel", { Name = "Light", Image = Glow.Art.soft, ImageColor3 = Color3.fromHex("#FFC27A"), ImageTransparency = 0.45, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(161, 130), Size = UDim2.fromOffset(330, 330), ZIndex = 1 }, page.you)
]=], [=[
		if not M.A then Glow.New("ImageLabel", { Name = "Light", Image = Glow.Art.soft, ImageColor3 = Color3.fromHex("#FFC27A"), ImageTransparency = 0.45, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(161, 130), Size = UDim2.fromOffset(330, 330), ZIndex = 1 }, page.you) end
]=] },
	{ function() return S.UI.IconMenus.Limited end, [=[
			M.Icon(face, perk[1], if #list > 5 then 9 else 7, (h - s) / 2, s)
]=], [=[
			M.Icon(face, IconArt.Small(perk[1]), if #list > 5 then 9 else 7, (h - s) / 2, s)
]=] },
	{ function() return S.UI.IconMenus.Limited end, [=[
			M.Text(face, nameOf(item), 24, x, 7 + extra, w, nil, nil, { Name = "Name" })
]=], [=[
			M.Text(face, nameOf(item), if M.A and h < 120 then 22 else 24, x, (if M.A and h < 120 then 3 else 7) + extra, w, nil, nil, { Name = "Name" })
]=] },
	{ function() return S.UI.IconMenus.Limited end, [=[
				local tag = Glow.New("Frame", { Name = "Save", Position = UDim2.fromOffset(x + w / 2 - 48, 31 + extra), Size = UDim2.fromOffset(96, 19) }, face)
]=], [=[
				local tag = Glow.New("Frame", { Name = "Save", Position = UDim2.fromOffset(x + w / 2 - 48, (if M.A and h < 120 then 28 else 31) + extra), Size = UDim2.fromOffset(96, 19) }, face)
]=] },
	{ function() return S.UI.IconMenus.Limited end, [=[
		page.time.Text = if sec > 0 then "Gone in " .. Limited.Clock(sec) else "Over"
		page.count.Text = if left and sec > 0 then Kit.Format(left) .. " left" else ""
]=], [=[
		page.time.Text = M.Caps(if sec > 0 then "Gone in " .. Limited.Clock(sec) else "Over")
		page.count.Text = if left and sec > 0 then M.Caps(Kit.Format(left) .. " left") else ""
]=] },
	{ function() return S.UI.IconMenus.Limited end, [=[
		M.Text(stage, first.dropName or first.name, if small then 28 else 36, x + 68, if small then 13 else 9, from - x - 78, nil, LEFT, { Name = "Title" })
]=], [=[
		M.Text(stage, first.dropName or first.name, if M.A then (if small then 34 else 42) elseif small then 28 else 36, if M.A then x + 16 else x + 68, if M.A then (if small then 10 else 6) elseif small then 13 else 9, from - x - (if M.A then 26 else 78), if M.A then M.OnBar else nil, LEFT, { Name = "Title" })
]=] },
	{ function() return S.UI.IconMenus.More end, [=[
local M = require(script.Parent)
]=], [=[
local M = require(script.Parent)
local IconArt = require(game:GetService("ReplicatedStorage").Shared.Config.IconArt)
]=] },
	{ function() return S.UI.IconMenus.More end, [=[
	{ word = "Stats", art = "star_blue", color = M.Of("Stats"), tile = "Stats" },
]=], [=[
	{ word = "Stats", art = IconArt.For("more:Stats", "star_blue"), color = M.Of("Stats"), tile = "Stats" },
]=] },
	{ function() return S.UI.IconMenus.Motion end, [=[
	local word = New("TextLabel", { Name = "Word", Text = text, FontFace = Paint.Font, TextSize = 48 * s, TextColor3 = WHITE, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.44, 5 * s), Size = UDim2.new(1, 0, 0, 60 * s), ZIndex = 3 }, gui)
]=], [=[
	local word = New("TextLabel", { Name = "Word", Text = Paint.Caps(text), FontFace = Paint.Font, TextSize = 48 * s, TextColor3 = WHITE, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.44, 5 * s), Size = UDim2.new(1, 0, 0, 60 * s), ZIndex = 3 }, gui)
]=] },
	{ function() return S.UI.IconMenus.Motion end, [=[
			local root = if Motion.Rich() then Motion.Open() else nil
]=], [=[
			local root = if Motion.Rich() and not Paint.A then Motion.Open() else nil
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
}
M.Look = LOOK
]=], [=[
}
-- (26 Dec, switch IconLookA: the calm look on the same metal; its table is in LookA. Off = the file is not even read)
local A = if GlowUI.On("IconLookA") then require(script.Parent:WaitForChild("LookA")) else nil
M.A = A ~= nil
if A then LOOK = A.Look(LOOK :: any) end
M.Look = LOOK
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
M.Font = Font.new(LOOK.Letters.Family)
]=], [=[
M.Font = if A then Font.new(LOOK.Letters.Family, (LOOK.Letters :: any).Weight) else Font.new(LOOK.Letters.Family)
M.Caps = if A then A.Caps else function(text: string): string return text end
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
	local t = PLATE[color:ToHex()] or { STEEL[1], STEEL[2], STEEL[3], rim = M.Tell(color), wide = 1.7 }
]=], [=[
	local t = PLATE[color:ToHex()] or { STEEL[1], STEEL[2], STEEL[3], rim = M.Tell(color), wide = if A then 1.1 else 1.7 }
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
	local t = tones(M.Of(if go then "go" else "bar"))
]=], [=[
	local t = tones(M.Of(if go then "go" else "bar"))
	if A and not go then return ColorSequence.new(t[1], t[2]:Lerp(t[3], 0.55)) end -- (look A: deep gold, so a white number on the bar reads)
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
		if not look.dim then New("ImageLabel", { Name = "Light", Image = GlowUI.Art.soft, ImageTransparency = 1 - LOOK.Light, AnchorPoint = mid.AnchorPoint, Position = mid.Position, Size = UDim2.fromOffset(R * 2.9, R * 2.9) }, inside) end
		New("ImageLabel", { Name = "Relief", Image = IconArt.Shape.relief, AnchorPoint = mid.AnchorPoint, Position = mid.Position, Size = UDim2.fromOffset(R * 2, R * 2) }, inside)
]=], [=[
		local calm = (LOOK :: any).Calm -- (look A: a soft pool of light behind the picture, no weight plate)
		if calm then
			New("ImageLabel", { Name = "Light", Image = GlowUI.Art.soft, ImageTransparency = 1 - calm.pool * (if look.dim then 0.4 else 1), AnchorPoint = mid.AnchorPoint, Position = mid.Position, Size = UDim2.fromOffset(R * 2 * calm.size, R * 2 * calm.size) }, inside)
		elseif not look.dim then New("ImageLabel", { Name = "Light", Image = GlowUI.Art.soft, ImageTransparency = 1 - LOOK.Light, AnchorPoint = mid.AnchorPoint, Position = mid.Position, Size = UDim2.fromOffset(R * 2.9, R * 2.9) }, inside) end
		if not calm then New("ImageLabel", { Name = "Relief", Image = IconArt.Shape.relief, AnchorPoint = mid.AnchorPoint, Position = mid.Position, Size = UDim2.fromOffset(R * 2, R * 2) }, inside) end
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
	rim.ImageColor3, rim.ImageTransparency = if look.ready then Color3.fromHex(LOOK.Ready) else t.rim or t[1]:Lerp(WHITE, 0.25), 1 - (if look.dim then LOOK.Edge.dim else look.rim or LOOK.Edge.card)
]=], [=[
	local quiet = (LOOK :: any).Calm and not look.ready and not look.picked and t.rim and not t.wide and LOOK.Calm.rim or nil -- (look A: a plain card's gold line is dim)
	rim.ImageColor3, rim.ImageTransparency = if look.ready then Color3.fromHex(LOOK.Ready) else t.rim or t[1]:Lerp(WHITE, 0.25), 1 - (if look.dim then LOOK.Edge.dim else look.rim or quiet or LOOK.Edge.card)
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
	steel(face, tones(color, look.dim), w, h, { k = look.k, r = look.r, dim = look.dim, at = look.at, foot = look.foot ~= false, button = look.button, ready = look.ready, down = look.down or (if math.min(w, h) > 90 then LOOK.Down.big else LOOK.Down.small) })
]=], [=[
	steel(face, tones(color, look.dim), w, h, { k = look.k, r = look.r, dim = look.dim, at = look.at, foot = look.foot ~= false, button = look.button, ready = look.ready, picked = look.picked, down = look.down or (if math.min(w, h) > 90 then LOOK.Down.big else LOOK.Down.small) })
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
	local rubber = tile(parent, "Rubber", IconArt.Shape.rubber, LOOK.Rubber, 0)
]=], [=[
	local rubber = tile(parent, "Rubber", IconArt.Shape.rubber, LOOK.Rubber, if A then (LOOK :: any).Calm.rubber else 0)
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
	local L = LOOK.Letters
]=], [=[
	local L = LOOK.Letters :: any
	local PAD = L.Pad or 0.27 -- (LuckiestGuy has its empty room under the letters, Oswald sits in the middle of its line)
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
		if pad then pad.PaddingTop = UDim.new(0, top + math.floor(size * 0.27 + 0.5)) end
]=], [=[
		if pad then pad.PaddingTop = UDim.new(0, top + math.floor(size * PAD + 0.5)) end
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
				base = math.min(limit.MaxTextSize, high) / 1.219
]=], [=[
				base = math.min(limit.MaxTextSize, high) / 1.219 * L.Line
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
					pad.PaddingTop = UDim.new(0.18, top)
]=], [=[
					pad.PaddingTop = UDim.new(PAD * 2 / 3, top)
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
					if label.TextFits == false or label.TextBounds.Y > label.AbsoluteSize.Y * 0.8 then pad.PaddingTop = UDim.new(0.04, top) end
]=], [=[
					if label.TextFits == false or label.TextBounds.Y > label.AbsoluteSize.Y * 0.8 then pad.PaddingTop = UDim.new(PAD * 4 / 27, top) end
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
			size = math.floor(math.min(size, mine * (button.AbsoluteSize.X - other - 8 * k) / label.TextBounds.X, button.AbsoluteSize.Y / k * 0.74) * 2) / 2
]=], [=[
			size = math.floor(math.min(size, mine * (button.AbsoluteSize.X - other - 8 * k) / label.TextBounds.X, button.AbsoluteSize.Y / k * (L.ButtonHigh or 0.74)) * 2) / 2
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
				size = math.max(math.min(size, math.max(base, high / 0.72)), math.min(base, 9))
]=], [=[
				size = math.max(math.min(size, math.max(base, high / (L.High or 0.72))), math.min(base, 9 * L.Line))
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
				if size < 9 and base > 9 then
					size = 9
]=], [=[
				if size < 9 * L.Line and base > 9 * L.Line then
					size = 9 * L.Line
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
					set(math.max(math.floor(try * 2) / 2, math.min(base, 8.5)))
]=], [=[
					set(math.max(math.floor(try * 2) / 2, math.min(base, 8.5 * L.Line)))
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
			if pad and label.AutomaticSize == Enum.AutomaticSize.None then pad.PaddingTop = UDim.new(0.18, top) end
]=], [=[
			if pad and label.AutomaticSize == Enum.AutomaticSize.None then pad.PaddingTop = UDim.new(PAD * 2 / 3, top) end
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
			base = math.max(math.floor(size / 1.219 + 0.5), math.min(size, L.Least))
]=], [=[
			base = math.max(math.floor(size / 1.219 * L.Line + 0.5), math.min(math.floor(size * L.Line), L.Least))
]=] },
	{ function() return S.UI.IconMenus.Paint end, [=[
M.TabWord = Color3.fromHex(LOOK.Tab.word) -- the word on the picked tab
]=], [=[
M.TabWord = Color3.fromHex(LOOK.Tab.word) -- the word on the picked tab
M.OnBar = if A then M.TabWord else WHITE -- a word on the title bar
if A then A.Hands(M, { plate = plate, New = New, WHITE = WHITE }) end
]=] },
	{ function() return S.UI.IconMenus.Poses end, [=[
local M = require(script.Parent)
]=], [=[
local M = require(script.Parent)
local IconArt = require(game:GetService("ReplicatedStorage").Shared.Config.IconArt)
]=] },
	{ function() return S.UI.IconMenus.Poses end, [=[
				local look = Poses.Look[emote.id] or "star_blue"
]=], [=[
				local look = IconArt.For("pose:" .. emote.id, Poses.Look[emote.id] or "star_blue")
]=] },
	{ function() return S.UI.IconMenus.Road end, [=[
				Glow.New("Frame", { Name = "On", BackgroundColor3 = if i < at then C.Gold else Color3.fromHex("#3A4152"), BackgroundTransparency = 0, Position = UDim2.fromOffset(0, 3), Size = UDim2.new(1, 0, 0, 6) }, link)
]=], [=[
				Glow.New("Frame", { Name = "On", BackgroundColor3 = if i < at then (if M.A then Color3.fromHex("#4BE07F") else C.Gold) else Color3.fromHex("#3A4152"), BackgroundTransparency = 0, Position = UDim2.fromOffset(0, 3), Size = UDim2.new(1, 0, 0, 6) }, link)
]=] },
	{ function() return S.UI.IconMenus.ShopPages end, [=[
local M = require(script.Parent)
]=], [=[
local M = require(script.Parent)
local IconArt = require(game:GetService("ReplicatedStorage").Shared.Config.IconArt)
]=] },
	{ function() return S.UI.IconMenus.ShopPages end, [=[
	DoubleGains = function() return { { icon("star_blue") }, "2x EXP", "+10 > +" .. 10 * FX.DoubleGains, FOREVER } end,
]=], [=[
	DoubleGains = function() return { { icon(IconArt.For("DoubleGains", "star_blue")) }, "2x EXP", "+10 > +" .. 10 * FX.DoubleGains, FOREVER } end,
]=] },
	{ function() return S.UI.IconMenus.ShopPages end, [=[
	EndlessStamina = function() return { { icon("bolt", 98, 2, 2) }, "Stamina", "Never runs out", FX.EndlessStaminaMinutes .. " min" } end,
	LiftBoost2x = function() local b = Boosts.ById.LiftBoost return { { icon("star_blue") }, times(b.effects.gains) .. " EXP", "+10 > +" .. 10 * b.effects.gains, minutes("LiftBoost") } end,
]=], [=[
	EndlessStamina = function() return { { icon(IconArt.For("EndlessStamina", "bolt"), 98, 2, 2) }, "Stamina", "Never runs out", FX.EndlessStaminaMinutes .. " min" } end,
	LiftBoost2x = function() local b = Boosts.ById.LiftBoost return { { icon(IconArt.For("LiftBoost2x", "star_blue")) }, times(b.effects.gains) .. " EXP", "+10 > +" .. 10 * b.effects.gains, minutes("LiftBoost") } end,
]=] },
	{ function() return S.UI.IconMenus.ShopPages end, [=[
	ServerBoost = function() return { { icon("sound", 100, 0, 2) }, "Party", times(FX.ServerBoostGains) .. " for all", FX.ServerBoostMinutes .. " min" } end,
]=], [=[
	ServerBoost = function() return { { icon(IconArt.For("ServerBoost", "sound"), 100, 0, 2) }, "Party", times(FX.ServerBoostGains) .. " for all", FX.ServerBoostMinutes .. " min" } end,
]=] },
	{ function() return S.UI.IconMenus.ShopPages end, [=[
	DnaTokenPack = function(entry) return { { icon("dna", 98, 2, 0) }, "DNA x" .. entry.item.dnaTokens, entry.item.dnaTokens .. " gene rolls", "Chances" } end,
]=], [=[
	DnaTokenPack = function(entry) return { { icon(IconArt.For(entry.item.key, "dna"), 98, 2, 0) }, "DNA x" .. entry.item.dnaTokens, entry.item.dnaTokens .. " gene rolls", "Chances" } end,
]=] },
	{ function() return S.UI.IconMenus.ShopPages end, [=[
	SuppLink = function() return { { icon("gymbag") }, "More boosts", "Speed, stamina" } end,
]=], [=[
	SuppLink = function() return { { icon(IconArt.For("SuppLink", "gymbag")) }, "More boosts", "Speed, stamina" } end,
]=] },
	{ function() return S.UI.IconMenus.ShopPages end, [=[
	if item.coins then return { pile(PILE[item.key] or 1), short(ctx.coinsOf(item)), "Coins" } end
]=], [=[
	if item.coins then return { if M.A then { icon(IconArt.For(item.key, "coins")) } else pile(PILE[item.key] or 1), short(ctx.coinsOf(item)), "Coins" } end
]=] },
	{ function() return S.UI.IconMenus.ShopPages end, [=[
	draw(face, words[1], 0, -8, 1, owned)
]=], [=[
	draw(face, words[1], if M.A then 5 else 0, -8, if M.A then 0.96 else 1, owned)
]=] },
	{ function() return S.UI.IconMenus.ShopPages end, [=[
	M.Icon(face, "crown", 2, -15, 50, { Name = "Crown", Rotation = -16 })
]=], [=[
	M.Icon(face, "crown", 2, -15, 50, { Name = "Crown", Rotation = -16 })
	-- (look A: the three perks stand on one dark strip, never on your arm)
	if M.A then M.Tile(Glow.New("Frame", { Name = "Perks", Position = UDim2.fromOffset(202, 12), Size = UDim2.fromOffset(92, 202) }, face), M.Of("DoubleGains"), 92, 202, { at = false, k = 0.7 }) end
]=] },
	{ function() return S.UI.IconMenus.ShopPages end, [=[
		local y = 8 + (i - 1) * 66
		M.Icon(face, perk[1], 220, y, 54, { Name = "Perk" .. i })
		M.Text(face, perk[2], if i == 3 then 19 else 24, 196, y + 38, 102, LINE, nil, { Name = "PerkWord" .. i })
]=], [=[
		local y = 8 + (i - 1) * 66 + (if M.A then 6 else 0)
		M.Icon(face, IconArt.Small(perk[1]), if M.A then 225 else 220, y, if M.A then 44 else 54, { Name = "Perk" .. i })
		M.Text(face, perk[2], if i == 3 then 19 else 24, 196, y + (if M.A then 39 else 38), 102, if M.A then nil else LINE, nil, { Name = "PerkWord" .. i })
]=] },
	{ function() return S.UI.IconMenus.ShopPages end, [=[
	if b then add(1, "star_blue", if mins % 60 == 0 then mins // 60 .. (if mins == 60 then " hour" else " hours") else mins .. " min", times(b.effects.gains) .. " EXP") end
	if (p.RushHours or 0) > 0 and p.Rush.gains > 1 then add(1, "flame", pct(p.Rush.gains), p.RushHours .. " hours") end
]=], [=[
	if b then add(1, IconArt.For("pack:exp", "star_blue"), if mins % 60 == 0 then mins // 60 .. (if mins == 60 then " hour" else " hours") else mins .. " min", times(b.effects.gains) .. " EXP") end
	if (p.RushHours or 0) > 0 and p.Rush.gains > 1 then add(1, IconArt.For("pack:rush", "flame"), pct(p.Rush.gains), p.RushHours .. " hours") end
]=] },
	{ function() return S.UI.IconMenus.ShopPages end, [=[
local PART = { AutoLift = { "Auto Rep", "dumbbell" }, DoubleGains = { "2x EXP", "star_blue" }, VIP = { "VIP", "crown" }, DoubleCoins = { "2x Coins", "coins" } }
]=], [=[
local PART = { AutoLift = { "Auto Rep", "dumbbell" }, DoubleGains = { "2x EXP", IconArt.For("DoubleGains", "star_blue") }, VIP = { "VIP", "crown" }, DoubleCoins = { "2x Coins", "coins" } }
]=] },
	{ function() return S.UI.IconMenus.Tilt end, [=[
function Tilt.Wanted(): boolean return GlowUI.On("Tilt3D") and not Glow.Still() and not Kit.UsingGamepad() end
]=], [=[
function Tilt.Wanted(): boolean return GlowUI.On("Tilt3D") and not Glow.Still() and not Kit.UsingGamepad() and not (GlowUI.On("IconLookA") and Glow.Screen().phone) end -- (look A: a phone gets the flat window, nothing to turn)
]=] },
	{ function() return S.UI.IconMenus.Walk end, [=[
	label:GetPropertyChangedSignal("Text"):Connect(function() if label.Text ~= look[2] and string.upper(look[2]) == label.Text then label.Text = look[2] end end)
]=], [=[
	if not M.A then label:GetPropertyChangedSignal("Text"):Connect(function() if label.Text ~= look[2] and string.upper(look[2]) == label.Text then label.Text = look[2] end end) end
]=] },
	{ function() return S.UI.IconMenus.Walk end, [=[
			elseif string.sub(text, 1, 6) == "NEXT: " then string.sub(text, 7, 7) .. string.lower(string.sub(text, 8)) else "Grow!"
]=], [=[
			elseif string.sub(text, 1, 6) == "NEXT: " then string.sub(text, 7, 7) .. string.lower(string.sub(text, 8)) else "Grow!"
		word.Text = M.Caps(word.Text)
]=] },
	{ function() return S.UI.IconMenus.Walk end, [=[
		todo.Text = string.upper(string.sub(say, 1, 1)) .. (if string.upper(say) == say then string.lower(string.sub(say, 2)) else string.sub(say, 2))
]=], [=[
		todo.Text = string.upper(string.sub(say, 1, 1)) .. (if string.upper(say) == say then string.lower(string.sub(say, 2)) else string.sub(say, 2))
		todo.Text = M.Caps(todo.Text)
]=] },
	{ function() return S.UI.IconMenus.Walk end, [=[
	if M.Skin() then count.TextSize, count.Position = 15, UDim2.new(1, -2, 1, 2) end
]=], [=[
	if M.Skin() then count.TextSize, count.Position = if M.A then 20 else 15, UDim2.new(1, -2, 1, if M.A then -1 else 2) end
	if M.A then count.Size = UDim2.fromOffset(40, 21) end
]=] },
	{ function() return S.UI.IconMenus.Xmas end, [=[
		M.Icon(f, r.art, 8, 11, 66)
]=], [=[
		M.Icon(f, if M.A and r.art == "tub" and string.find(r.text, "^Pump") then "pump" else r.art, 8, 11, 66)
]=] },
	{ function() return S.UI.IconMenus.Xmas end, [=[
			M.Text(stage, tostring(ctx.canes()), 22, 722, 19, 54, nil, LEFT)
]=], [=[
			M.Text(stage, if M.A then ctx.format(ctx.canes()) else tostring(ctx.canes()), 22, 722, 19, 54, nil, LEFT)
]=] },
	{ function() return S.Config.GlowUI end, [=[
	MyBody = false,
]=], [=[
	IconLookA = false, -- (26 Dec, owner "Use A") look A of all of them: flat blue-grey cards, one gold bar, condensed letters, real pictures (Shared/UI/IconMenus/LookA). Needs IconSkin + IconRest. Off = the look before. Studio: TestIconLookA
	MyBody = false,
]=] },
	{ function() return S.Config.UI end, [=[

return UI
]=], [=[

if require(script.Parent:WaitForChild("GlowUI")).On("IconLookA") then -- (look A: one coin picture, on the top bar and in every chip)
	local coin = require(script.Parent:WaitForChild("IconArt")).Real.coin
	if coin ~= "" then UI.IconArt.coin = coin end
end
return UI
]=] },
	{ function() return S.Config.Boosts end, [=[
name = "Monster Mix",]=], [=[
name = if require(script.Parent.GlowUI).On("IconLookA") then "Auto Mix" else "Monster Mix",]=] },
	{ function() return S.Config.Monetization end, [=[
name = "Monster Mix",]=], [=[
name = if require(script.Parent.GlowUI).On("IconLookA") then "Auto Mix" else "Monster Mix",]=] },
	{ function() return game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("PumpShopClient", true) end, [=[
MonsterMix = "MONSTER",]=], [=[
MonsterMix = if require(game:GetService("ReplicatedStorage").Shared.Config.GlowUI).On("IconLookA") then "AUTO MIX" else "MONSTER",]=] },
	{ function() return game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("InventoryClient", true) end, [=[
name = "Aura Roll", image = ROLL_ART,]=], [=[
name = "Aura Roll", image = require(game:GetService("ReplicatedStorage").Shared.Config.IconArt).Get("roll") or ROLL_ART,]=] },
}
local NEW = {
	{ "LookA", [=[
-- IconMenus.LookA (27 Dec 2026): the calm look on our own metal. Switch: Config/GlowUI IconLookA; off = nobody reads this file and everything is as before.
-- The owner, 26 Dec: "Use A", then about its flat colours: "These colourings are bad. The 2nd pic's colouring and gradients & textures are better" (2nd = the live game).
-- So the brushed gold, the dark steel, the gold rims and the green metal are Paint's own, untouched. New here: real pictures, strong condensed capitals (Oswald, built into
-- Roblox), a soft light behind a picture instead of a weight plate, and only the picked card and the best thing have a bright rim.
-- It changes Paint's table (Look) and gives it a few hands (Hands). It asks for nothing itself: Paint, IconMenus and Dress all read it through Paint.
local A = {}
local OUT = "#12151C"
function A.Look(L)
	L.Things.TopAdvent, L.Things.Me = "reward", "best"
	L.Tab.word = OUT
	L.Window = { "#262A35", "#14161D" }
	L.Calm = { rim = 0.42, pool = 0.34, size = 1.5, rubber = 0.45 } -- rim of a plain card, the soft light behind a picture (how strong, how big), how clear the rubber of the window is
	L.Edge = { card = 1, dim = 0.22, button = 0.45 }
	L.Line = { card = 3, window = 4, button = 2.6, tab = 2.6 }
	-- Em: how big a letter is drawn against the old ones (Oswald's capitals are taller, its words 13 % narrower); Line: one line of it is 1.482 high
	L.Letters = { Family = "rbxasset://fonts/families/Oswald.json", Weight = Enum.FontWeight.Bold, Line = 1.482 * 0.92, Top = -0.084, Middle = -0.035, Edge = 0.05, Least = 15, Pad = 0, High = 0.86, ButtonHigh = 0.98 }
	L.Wide = { Best = 1.83, Auras = 2.58, Boosts = 2.97, Packs = 2.55, Bag = 1.58, Bars = 2.07, Ranks = 2.57, Gifts = 2.1, Workout = 3.74, Days = 1.97, Prizes = 2.64, Climb = 2.39, Present = 3.29, Other = 0.52 }
	-- colours that words ask for -> what they get: numbers of money stay yellow, everything else is white or a quiet grey
	L.Words = { ffd84a = "#FFD257", ffb35c = "#DFE4EC", ["8fd0ff"] = "#FFFFFF", c3c8d2 = "#BFC7D4", ["9fd8ff"] = "#FFFFFF" }
	L.Deep = false
	return L
end

-- the short texts are capitals; a sentence stays a sentence. Marks (<b>, &amp;) stay as they are
function A.Caps(text: string): string
	if #text > 40 or not string.find(text, "%l") then return text end
	return (string.gsub("<>" .. text, "(<[^>]*>)([^<]*)", function(tag, rest)
		return (if tag == "<>" then "" else tag) .. string.gsub(rest, "(&?)(%a+)(;?)", function(a, word, b) return a .. (if a ~= "" and b ~= "" then word else string.upper(word)) .. b end)
	end))
end

-- the hands that draw. t = { plate, New, WHITE }
function A.Hands(M, t)
	function M.Cross(face) -- (a clean white cross, no black one behind it)
		for _, turn in ipairs({ 45, -45 }) do
			local bar = t.New("Frame", { Name = "Cross", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(28, 6.5), Rotation = turn }, face)
			t.plate(bar, "Bar", 1, 0, 0, 0, 0, t.WHITE)
		end
	end
end
return A
]=] },
}
local src, bad = {}, {}
if S.UI.IconMenus:FindFirstChild("LookA") then return "look A is already in: nothing written" end
for i, p in ipairs(PIECES) do
	local ok, at = pcall(p[1])
	if not ok then table.insert(bad, i .. ": script not found") continue end
	local text = src[at] or at.Source
	local a, b = string.find(text, p[2], 1, true)
	if not a then table.insert(bad, i .. " " .. at.Name .. ": piece not found: " .. string.sub(p[2], 1, 70))
	elseif string.find(text, p[2], b + 1, true) then table.insert(bad, i .. " " .. at.Name .. ": piece found twice")
	else src[at] = string.sub(text, 1, a - 1) .. p[3] .. string.sub(text, b + 1) end
end
if #bad > 0 then return "NOTHING WRITTEN\n" .. table.concat(bad, "\n") end
for at, text in pairs(src) do
	local f, e = loadstring(text)
	if not f and e then return "NOTHING WRITTEN: " .. at.Name .. " would not compile: " .. tostring(e) end
end
for _, n in ipairs(NEW) do
	local m = Instance.new("ModuleScript")
	m.Name, m.Source, m.Parent = n[1], n[2], S.UI.IconMenus
end
local names = {}
for at, text in pairs(src) do SES:UpdateSourceAsync(at, function() return text end) table.insert(names, at.Name) end
return "written: " .. #PIECES .. " pieces in " .. table.concat(names, ", ") .. ", " .. #NEW .. " new"
