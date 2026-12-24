-- IconArt (after Christmas 2026): every picture of the icon menus, one name = one asset id. Config/IconArt.
-- PACK: icons from the 3D UI pack the owner bought (24 Dec). Loaded by id, never the pack's files or scripts.
-- OWN: drawn by us in the same style (Art/UIKit/icons_24dec/own). "" = not uploaded yet: the game's older picture stands in.
local IconArt = {}
IconArt.Pack = {
	starwings = 100407563910767, bag = 100502433134221, clock = 109263089239848, dumbbell = 121134385003943, gear = 124331924736766,
	sound = 124496008605478, screen = 131389088670356, scroll = 132069584048529, gifts = 132412812403924, star_fire = 137928719725866,
	calendar = 76107714179216, coins = 78190095108772, chest_open = 79466628555036, bolt = 82448039577598, star_blue = 87525393024431,
	book = 88251876852077, treadmill = 88613768130850, trophy = 94922324878489,
}
IconArt.Own = {
	flame = "", crown = "", whistle = "", gymbag = "", more = "", shaker = "", meal = "", serum = "", beast = "", mix = "", tub = "", pump = "", gains = "",
	gift_red = "", gift_blue = "", gift_green = "", gift_purple = "", check = "", cane = "", auto = "", skate = "", barbell = "", dna = "", flag = "", trash = "",
}
-- the older pictures (Config/UI Icon3D, Glyphs) that stand in for an own icon without an id
IconArt.Old = { flame = "flame", crown = "medal", whistle = "clipboard-list", gymbag = "backpack", more = "sparkles", shaker = "cup-soda", meal = "cup-soda", serum = "zap", beast = "flame",
	mix = "zap", tub = "heart-pulse", pump = "zap", gains = "zap", gift_red = "gift", gift_blue = "gift", gift_green = "gift", gift_purple = "gift", check = "check", cane = "gift",
	auto = "timer", skate = "timer", barbell = "dumbbell", dna = "sparkles", flag = "users", trash = "list-checks" }
-- what a thing in the game looks like: item (Config/Boosts id), Store item (key), daily task (type)
IconArt.Item = { Shake = "shaker", GymMeal = "meal", TitanSerum = "serum", MonsterMix = "mix", BeastFormula = "beast", StaminaSupp = "tub",
	ElitePreWorkout = "pump", GainsSupp = "gains", Creatine = "tub", BcaaRecovery = "tub", WheyIsolate = "gains", MassGainer = "gains" }
IconArt.Store = { VIP = "crown", DoubleGains = "star_blue", DoubleCoins = "coins", AutoLift = "dumbbell", Pumped = "flame", AutoGainsPack = "star_blue", VipCoinsPack = "crown",
	CoinsSmall = "coins", CoinsMedium = "coins", CoinsLarge = "coins", CoinsHuge = "coins", StarterPack = "chest_open", PremiumPack = "chest_open", ShakePack = "shaker", ServerBoost = "bolt",
	DnaToken = "dna", DnaTokenPack = "dna", DnaTokenPack10 = "dna", ExtraTrainer = "whistle", ExtraTrainer2 = "whistle", AuraPack = "star_fire", AuraRollsLink = "star_fire",
	SuppLink = "gymbag", XPass_Premium = "starwings", HolidayPass = "cane" }
IconArt.Task = { reps = "dumbbell", groupReps = "dumbbell", groups = "barbell", cardio = "treadmill", spots = "whistle", posing = "screen", armWins = "trophy", chores = "trash",
	prs = "star_blue", liftLb = "barbell" }
function IconArt.Get(name: string): string?
	local id = IconArt.Pack[name]
	if id then return "rbxassetid://" .. id end
	local own = IconArt.Own[name]
	if own and own ~= "" then return own end
	local UI = require(script.Parent.UI)
	local old = IconArt.Old[name]
	return old and (UI.Icon3D[old] or UI.Glyphs[old]) or nil
end
return IconArt
