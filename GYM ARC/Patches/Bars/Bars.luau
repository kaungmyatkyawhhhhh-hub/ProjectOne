-- Bars (10 Dec 2026, plates-vip; owner: "buy better bars that train faster"; vault GYM ARC/2026-12-10 Upgradeable bars - design.md)
-- The bar you lift with. The best one you own counts. A bar ONLY makes reps faster (BoostService source "Bar", repSpeed:
-- multiplies with Pre-Workout like every rep speed source, no ceiling, so nothing paid ever shrinks). It never gates a
-- plate (founder 10 Dec: no third limit next to the plate gate and TOO HEAVY). Coins only, one at a time, in order.
-- openAt = plates owned (PlateTiers.Owned) before the shop sells it (Calc/bars_economy_nogate.py: plates arrive at most
-- 2.8% earlier and up to 5.5% later than without bars). Looks: the barbell's shaft / sleeves / collars on every bar the
-- owner lifts on (PlateClient); the LEGEND BAR (Hall of Fame star 1) wins over any of these.
local Bars = {}
Bars.List = {
	{ index = 1, id = "Iron", name = "IRON BAR", price = 15000, speed = 0.05, openAt = 0,
		shaft = "#2E3034", shaftMaterial = "Metal", sleeve = "#A7ADB5", collar = "#3A3D43", cap = "#1F2124", ui = "#B9BEC6" },
	{ index = 2, id = "Titanium", name = "TITANIUM BAR", price = 60000, speed = 0.10, openAt = 3,
		shaft = "#6F8296", shaftMaterial = "Metal", sleeve = "#C4CDD8", collar = "#3F7BD6", cap = "#2C5BA6", ui = "#8FB4E3" },
	{ index = 3, id = "Ember", name = "EMBER BAR", price = 150000, speed = 0.15, openAt = 5,
		shaft = "#FF6A1F", shaftMaterial = "Neon", sleeve = "#2A2522", collar = "#1C1A19", cap = "#FF8A3D", ui = "#FF8A3D" },
	{ index = 4, id = "Frost", name = "FROST PRISM BAR", price = 350000, speed = 0.20, openAt = 7,
		shaft = "#BFE8FA", shaftMaterial = "Glass", sleeve = "#F2FAFF", collar = "#7FD3F5", cap = "#E6F7FF", ui = "#9FE3FF" },
}
Bars.Count = #Bars.List
Bars.ById = {}
for _, b in ipairs(Bars.List) do Bars.ById[b.id] = b end
Bars.Steel = { index = 0, id = "Steel", name = "STEEL BAR", price = 0, speed = 0, ui = "#DADDE3" }

function Bars.Owned(data): number
	local k = type(data) == "table" and tonumber(data.bar) or 0
	return math.clamp(math.floor(k or 0), 0, Bars.Count)
end
function Bars.Get(k: number)
	return if k <= 0 then Bars.Steel else Bars.List[k]
end
-- the rep speed multiplier of bar k (1 = the free Steel bar)
function Bars.Speed(k: number): number
	local b = Bars.List[k]
	return 1 + (b and b.speed or 0)
end
-- the next bar the shop sells (nil when all are owned) and whether it's open yet (plates owned)
function Bars.Next(data)
	local b = Bars.List[Bars.Owned(data) + 1]
	if not b then return nil, false end
	local ok, PlateTiers = pcall(require, script.Parent.PlateTiers)
	local plates = if ok then PlateTiers.Owned(data) else 0
	return b, plates >= b.openAt
end
return Bars
