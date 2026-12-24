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
	lightning = "", potion = "", trainer_add = "", party = "", house = "", -- (the new Shop pages: five pack pictures, not uploaded yet: IconArt.Until stands in)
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
IconArt.Until = { lightning = "bolt", potion = "pump", trainer_add = "whistle", party = "flag", house = "barbell" } -- (what an own icon without an id shows until it has one)
-- what a thing in the game looks like: item (Config/Boosts id), Store item (key), daily task (type)
IconArt.Item = { Shake = "shaker", GymMeal = "meal", TitanSerum = "serum", MonsterMix = "mix", BeastFormula = "beast", StaminaSupp = "tub",
	ElitePreWorkout = "pump", GainsSupp = "gains", Creatine = "tub", BcaaRecovery = "tub", WheyIsolate = "gains", MassGainer = "gains" }
IconArt.Store = { VIP = "crown", DoubleGains = "star_blue", DoubleCoins = "coins", AutoLift = "dumbbell", Pumped = "flame", AutoGainsPack = "star_blue", VipCoinsPack = "crown",
	CoinsSmall = "coins", CoinsMedium = "coins", CoinsLarge = "coins", CoinsHuge = "coins", StarterPack = "gifts", PremiumPack = "coins", ShakePack = "shaker", ServerBoost = "party", EndlessStamina = "lightning", LiftBoost2x = "star_blue", Supp_ElitePreWorkout_1 = "potion",
	DnaToken = "dna", DnaTokenPack = "dna", DnaTokenPack10 = "dna", ExtraTrainer = "trainer_add", ExtraTrainer2 = "trainer_add", AuraPack = "star_fire", AuraRollsLink = "star_fire",
	SuppLink = "gymbag", XPass_Premium = "starwings", HolidayPass = "cane" }
IconArt.Task = { reps = "dumbbell", groupReps = "dumbbell", groups = "barbell", cardio = "treadmill", spots = "whistle", posing = "screen", armWins = "trophy", chores = "trash",
	prs = "star_blue", liftLb = "barbell" }
-- the walking screen's buttons; the window a button opens has the same picture in its title bar (Walk, More, Items, GlowStore and Dress all read this)
IconArt.Button = { Shop = "basket", Body = "dumbbell_red", Items = "chest_open", More = "book" }
function IconArt.Get(name: string): string?
	local id = IconArt.Pack[name]
	if id then return "rbxassetid://" .. id end
	local own = IconArt.Own[name]
	if own and own ~= "" then return own end
	if IconArt.Until[name] then return IconArt.Get(IconArt.Until[name]) end
	local UI = require(script.Parent.UI)
	local old = IconArt.Old[name]
	return old and (UI.Icon3D[old] or UI.Glyphs[old]) or nil
end
return IconArt
