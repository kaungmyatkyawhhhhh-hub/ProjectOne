-- IconArt (after Christmas 2026): every picture of the icon menus, one name = one asset id. Config/IconArt.
-- PACK: icons from the 3D UI pack the owner bought (24 Dec). Loaded by id, never the pack's files or scripts.
-- OWN: drawn by us in the same style (Art/UIKit/icons_24dec/own). "" = not uploaded yet: the game's older picture stands in.
local IconArt = {}
IconArt.Pack = {
	starwings = 100407563910767, bag = 100502433134221, clock = 109263089239848, dumbbell = 121134385003943, gear = 124331924736766,
	sound = 124496008605478, screen = 131389088670356, scroll = 132069584048529, gifts = 132412812403924, star_fire = 137928719725866,
	calendar = 76107714179216, coins = 78190095108772, chest_open = 79466628555036, bolt = 82448039577598, star_blue = 87525393024431,
	book = 88251876852077, wing = 124057758130514, chest_shut = 81851082928770, treadmill = 88613768130850, trophy = 94922324878489, star_purple = 90713783341736,
}
IconArt.Own = {
	basket = "rbxassetid://88678567800678", dumbbell_red = "rbxassetid://118330562502493", -- (25 Dec, owner "Use A": Shop and Body; Art/UIKit/hud_icons_25dec)
	fire = "rbxassetid://100026375807091", shield = "rbxassetid://104063002882105", heart = "rbxassetid://130616747285895", -- (25 Dec, with the three presents and the tick: plain pack objects; Art/UIKit/rework_25dec)
	flame = "rbxassetid://138753147129835", crown = "rbxassetid://106475518441645", whistle = "rbxassetid://79679174655903", gymbag = "rbxassetid://91344395472689", more = "rbxassetid://134464285953310", shaker = "rbxassetid://72630746139893", meal = "rbxassetid://120350631254071", serum = "rbxassetid://139278851957970", beast = "rbxassetid://123949741223280", mix = "rbxassetid://95014890992444", tub = "rbxassetid://109276063687982", pump = "rbxassetid://136886640116018", gains = "rbxassetid://105693003059343",
	gift_red = "rbxassetid://99974029251542", gift_green = "rbxassetid://132910470814027", gift_purple = "rbxassetid://94119058773433", check = "rbxassetid://139900005232766", cane = "rbxassetid://80170013914774", auto = "rbxassetid://135485636846721", skate = "rbxassetid://137445780553201", barbell = "rbxassetid://121403343115264", dna = "rbxassetid://137008641118642", flag = "rbxassetid://121084070089569", trash = "rbxassetid://138511590147155",
}
-- SHAPE: plain patterns of ours for the steel look (Art/UIKit/icons_24dec/own/shape_*.png): two plates, brushed steel (Art/UIKit/calm_steel_25dec), rubber grain, a weight plate pressed in, a line of light
IconArt.Shape = { plate = "rbxassetid://71849075510664", slab = "rbxassetid://136774272377782", brushed = "rbxassetid://105731980167091", rubber = "rbxassetid://98644574422674", relief = "rbxassetid://71779343487157", rim = "rbxassetid://104946949279924" }
-- the older pictures (Config/UI Icon3D, Glyphs) that stand in for an own icon without an id
IconArt.Old = { lock = "lock", basket = "shopping-bag", dumbbell_red = "dumbbell", flame = "flame", crown = "medal", whistle = "clipboard-list", gymbag = "backpack", more = "sparkles", shaker = "cup-soda", meal = "cup-soda", serum = "zap", beast = "flame",
	mix = "zap", tub = "heart-pulse", pump = "zap", gains = "zap", fire = "flame", shield = "medal", heart = "heart-pulse", gift_red = "gift", gift_green = "gift", gift_purple = "gift", check = "check", cane = "gift",
	auto = "timer", skate = "timer", barbell = "dumbbell", dna = "sparkles", flag = "users", trash = "list-checks" }
-- what a thing in the game looks like: item (Config/Boosts id), Store item (key), daily task (type)
IconArt.Item = { Shake = "shaker", GymMeal = "meal", TitanSerum = "serum", MonsterMix = "mix", BeastFormula = "beast", StaminaSupp = "tub",
	ElitePreWorkout = "pump", GainsSupp = "gains", Creatine = "tub", BcaaRecovery = "tub", WheyIsolate = "gains", MassGainer = "gains" }
IconArt.Store = { VIP = "crown", DoubleGains = "star_blue", DoubleCoins = "coins", AutoLift = "dumbbell", Pumped = "flame", AutoGainsPack = "star_blue", VipCoinsPack = "crown",
	CoinsSmall = "coins", CoinsMedium = "coins", CoinsLarge = "coins", CoinsHuge = "coins", StarterPack = "gifts", PremiumPack = "coins", ShakePack = "shaker", ServerBoost = "sound", EndlessStamina = "bolt", LiftBoost2x = "star_blue", Supp_ElitePreWorkout_1 = "pump",
	DnaToken = "dna", DnaTokenPack = "dna", DnaTokenPack10 = "dna", ExtraTrainer = "whistle", ExtraTrainer2 = "whistle", AuraPack = "star_fire", AuraRollsLink = "star_fire",
	SuppLink = "gymbag", XPass_Premium = "starwings", HolidayPass = "cane" }
IconArt.Task = { reps = "dumbbell", groupReps = "dumbbell", groups = "barbell", cardio = "treadmill", spots = "whistle", posing = "screen", armWins = "trophy", chores = "trash",
	prs = "star_blue", liftLb = "barbell" }
-- the walking screen's buttons; the window a button opens has the same picture in its title bar (Walk, More, Items, GlowStore and Dress all read this)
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
function IconArt.Get(name: string): string?
	if A then
		local real = IconArt.Real[IconArt.As[name] or name]
		if real and real ~= "" then return real end
	end
	local id = IconArt.Pack[name]
	if id then return "rbxassetid://" .. id end
	local own = IconArt.Own[name]
	if own and own ~= "" then return own end
	local UI = require(script.Parent.UI)
	local old = IconArt.Old[name]
	return old and (UI.Icon3D[old] or UI.Glyphs[old]) or nil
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
	pcall(function() -- (the lifting screen's own icons)
		local Art = require(script.Parent.GlowUI).Art
		for name, new in pairs({ i_flame = "pulse", i_zap = "bolt", i_timer = "clock", i_coin = "coin", i_gift = "gifts", i_items = "bag", i_shop = "shop", i_more = "more", i_body = "dumbred" }) do add(Art[name], new) end
	end)
	-- (the Lifts list, and the first ten rank badges)
	for id, new in pairs({ ["126157947517117"] = "belt", ["139769332184137"] = "dumb1", ["110847343712085"] = "rank_Tiny", ["87349525199353"] = "rank_Rookie", ["102262532029968"] = "rank_GymRat",
		["140701586151967"] = "rank_HeavyHitter", ["134310025179179"] = "rank_Powerhouse", ["128021755012369"] = "rank_Juggernaut", ["73841841498072"] = "rank_BarBender",
		["105276784911379"] = "rank_Goliath", ["136809919080111"] = "rank_WorldBreaker", ["123559362343194"] = "rank_GymGod" }) do add(id, new) end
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
