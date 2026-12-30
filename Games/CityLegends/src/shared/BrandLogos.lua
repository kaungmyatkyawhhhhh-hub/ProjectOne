-- Our own made-up car brand badges, all in one picture (owner, 29 Dec 2026). Drawn by build/brand31/make; none is a real
-- maker's logo. Brand = Cars.makeOf(car name). Where they go on a car: shared/BadgeSpots.
--   local image, offset, size = BrandLogos.get("Apex")   -- ImageLabel.Image, ImageRectOffset, ImageRectSize; nil = no badge
-- The label must be square (ScaleType Fit); the badge touches the cell's edge on its longer side only (shape says how much it fills).
local BrandLogos = {}

BrandLogos.IMAGE = "rbxassetid://132111720848035" -- build/brand31 (31 Dec, owner: "the mercedes logo is looking more like porsche": right kind of badge, own symbol)
BrandLogos.CELL = 170 -- pixels, a cell's side in the 1024 sheet (with atlas_2048.png: 340, SHEET 2048)
BrandLogos.SHEET = 1024 -- pixels, the whole picture

-- brand = { column, row, width, height }: the cell from 0, and the badge's own shape (1 = the longer side)
BrandLogos.CELLS = {
	["Bavarica Werkz"] = { 0, 0, 1.000, 1.000 },
	["Tri-Star Silber"] = { 1, 0, 1.000, 1.000 },
	["Rocket"] = { 2, 0, 1.000, 1.000 },
	["Apex"] = { 3, 0, 1.000, 0.679 },
	["Stealth-Apex"] = { 4, 0, 1.000, 0.698 },
	["Horizon"] = { 5, 0, 1.000, 1.000 },
	["Ahura"] = { 0, 1, 1.000, 0.817 },
	["Sompact"] = { 1, 1, 1.000, 0.694 },
	["Orient"] = { 2, 1, 1.000, 0.306 },
	["Dream-Build Volt"] = { 3, 1, 1.000, 0.599 },
	["HyperSpeed Tech"] = { 4, 1, 1.000, 1.000 },
	["Golden"] = { 5, 1, 1.000, 0.381 },
	["Ironclad"] = { 0, 2, 1.000, 0.576 },
	["Stuttgart"] = { 1, 2, 0.834, 1.000 },
	["Precision"] = { 2, 2, 1.000, 0.322 },
	["British Vanguard"] = { 3, 2, 1.000, 0.411 },
	["Rosso Rampante"] = { 4, 2, 0.680, 1.000 },
	["Enfurecido"] = { 5, 2, 0.826, 1.000 },
	["Trident Motors"] = { 0, 3, 0.739, 1.000 },
	["Speedmark"] = { 1, 3, 1.000, 0.551 },
	["Sovereign"] = { 2, 3, 1.000, 0.399 },
	["Ecstasy"] = { 3, 3, 0.601, 1.000 },
	["Velocité Noir"] = { 4, 3, 1.000, 0.599 },
	["Dearborn"] = { 5, 3, 1.000, 0.540 },
	["Ronin"] = { 0, 4, 1.000, 0.589 },
	["Pleiad"] = { 1, 4, 1.000, 0.639 },
	["Wolfsburg"] = { 2, 4, 1.000, 1.000 },
	["Atelier Vento"] = { 3, 4, 1.000, 0.560 },
	["Nordkrona"] = { 4, 4, 0.696, 1.000 },
} :: { [string]: { number } }

function BrandLogos.get(brand: string): (string?, Vector2?, Vector2?)
	local c = BrandLogos.CELLS[brand]
	if not c or BrandLogos.IMAGE == "rbxassetid://0" then
		return nil, nil, nil
	end
	local s = BrandLogos.CELL
	return BrandLogos.IMAGE, Vector2.new(c[1] * s, c[2] * s), Vector2.new(s, s)
end

return BrandLogos
