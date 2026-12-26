--[[
	LandmarkMaterials27.luau (Studio, Edit): the famous places get real materials (colour, bump, roughness maps).
	Only materials that already lie in the place and are in use somewhere: no new texture, part or material.
	What each part is and where that is known: City Legends/2026-12-26 Real materials on the famous places.md and
	build/swarm27/materials.json. Made from the Edit dump of 26 Dec (10,732 plain parts).

	Run one landmark at a time: set PLACE and MODE, paste the whole text into Studio's Edit, look, then the next.
	  look   counts only, changes nothing
	  do     sets Material, MaterialVariant and (eight rows only) Color; plain parts only, so a second run does nothing
	  undo   back to plain. It needs no saved file and no attributes: every part in ROWS was SmoothPlastic without a
	         variant, its old colour is in the row, and on 26 Dec no part of these names wore the new look already.
	         So this text is the memory, also in a later session. Keep it as it is while a landmark wears it.
	PLACE "" + MODE "look" = all landmarks. "do" and "undo" want one name.
	LOOK_FIRST  also the rows of level 2: the nearest material we have, or a risk named in the note. Picture first.
	OWNER_WHITE also level 3: the owner set these walls white and flat by hand on 16 Nov. Only with his yes.
	ONLY        one part name from ROWS ("TER"), to try a single row.
]]
local MODE = "look" -- "look" | "do" | "undo"
local PLACE = "" -- a name from ROWS, e.g. "secretariat"
local LOOK_FIRST = false
local OWNER_WHITE = false
local ONLY = ""
local PRINT_OLD = false -- "do": also print each part's old material, variant and colour

local MAT = {
	RP = { Enum.Material.Plaster, "YgnRenderPainted" },
	SP = { Enum.Material.Metal, "YgnSteelPainted" },
	KC = { Enum.Material.Concrete, "YgnKerb" },
	PF = { Enum.Material.Sandstone, "YgnPavementFine" },
	CB = { Enum.Material.Concrete, "YgnConcreteBare" },
	MW = { Enum.Material.Marble, "YgnMarbleWhite" },
	GP = { Enum.Material.Granite, "YgnGranitePolished" },
	CZ = { Enum.Material.Metal, "YgnCorrugatedZinc" },
	TK = { Enum.Material.WoodPlanks, "YgnTeakPanel" },
	CT = { Enum.Material.ClayRoofTiles, "YgnClayRoofTile" },
}

-- part name (* = anything; WTR also takes WTR_anything), colour now, level, material, new colour ("" = keeps its own:
-- the map is light grey and tints), parts on 26 Dec, what it is
local ROWS: { [string]: { { any } } } = {
	MyanmarCentre = {
		{ "Ceiling", "ceccc6", 1, "KC", "", 5, "car park ceiling, plain concrete" },
		{ "Wall", "ceccc6", 1, "KC", "", 9, "car park walls, plain concrete" },
		{ "Column", "ceccc6", 1, "KC", "", 39, "car park columns, plain concrete" },
		{ "Column", "e2b824", 1, "KC", "", 39, "yellow painted foot of the concrete columns" },
		{ "PGR", "aa5842", 1, "GP", "ff9570", 2, "plinth, polished red-brown granite" },
		{ "MEL", "fafcfa", 3, "RP", "", 1, "Melia bands, white painted or rendered" },
		{ "GRN", "fcfffa", 3, "PF", "", 2, "podium bands, honed fine-grained stone" },
	},
	Sedona = {
		{ "SED", "d1d2d2", 3, "RP", "", 2, "Sedona walls, matte painted render" },
		{ "TEN", "a4523c", 2, "KC", "", 1, "tennis surround, painted hard court" },
		{ "CRT", "38785c", 2, "KC", "", 1, "tennis court, painted hard court" },
	},
	YangonConventionCentre = {
		{ "PLN", "b0aea8", 1, "KC", "", 1, "plinth, kerbs, skirts" },
		{ "FLR", "807e78", 2, "KC", "", 1, "hall floor, polished concrete (this map is matt)" },
	},
	Shwedagon = {
		{ "SHW_Stair*_CEIL", "6e482e", 1, "TK", "bda9a2", 4, "stairway ceilings, dark panelled timber" },
		{ "SHW_Platform_INLAY", "968a82", 2, "MW", "", 1, "grey-beige marble bands in the marble floor" },
		{ "SHW_Halls_RED", "96201c", 2, "RP", "", 1, "red hall walls and lacquered columns" },
		{ "SHW_Stair*_RED", "96201c", 2, "RP", "", 4, "red columns of the stairways" },
		{ "SHW_Elevators_RED", "96201c", 2, "RP", "", 1, "red walkway columns" },
		{ "SHW_*_GREEN", "286e50", 2, "SP", "", 19, "dark green pyatthat tiers" },
	},
	bogyoke_market = {
		{ "WTR", "fcfffa", 1, "RP", "", 2, "white painted walls and trim" },
		{ "TER", "ba644e", 2, "CT", "ffffff", 1, "clay tile roofs" },
	},
	secretariat = {
		{ "CRM", "e8d296", 1, "RP", "", 4, "yellow-cream painted bands" },
		{ "WTR", "fcfffa", 1, "RP", "", 1, "white painted trim" },
		{ "BRK", "a03e34", 2, "RP", "", 4, "red painted brick (paint fits, brick joints missing)" },
	},
	high_court = {
		{ "CRM", "e8d296", 1, "RP", "", 2, "cream painted bands" },
		{ "WTR", "fcfffa", 1, "RP", "", 1, "white painted eaves" },
		{ "BRK", "a03e34", 2, "RP", "", 3, "red washed brick (paint fits, brick joints missing)" },
	},
	Sule = {
		{ "WHT", "fffffa", 1, "RP", "", 17, "white painted shop ring" },
		{ "BLU", "2c74c4", 1, "RP", "", 1, "blue painted line on the same wall" },
		{ "MAR", "eceae4", 2, "MW", "", 9, "pale stone terrace and stairs (this marble went grey outdoors on 16 Nov)" },
		{ "PAV", "b2b0aa", 1, "PF", "", 1, "street pavement" },
		{ "ROF", "c4c4be", 1, "KC", "", 1, "flat concrete roofs of the ring" },
		{ "GRN", "3a7054", 2, "SP", "", 4, "green pyatthat roofs" },
	},
	Botataung = {
		{ "CON", "a8a69e", 1, "CB", "e6ebf4", 1, "concrete embankment and jetty" },
		{ "WHT", "fffffa", 1, "RP", "", 5, "white painted hall, compound wall, kiosks" },
		{ "CRM", "ecdb94", 1, "RP", "", 1, "cream painted piers" },
		{ "RED", "b42424", 1, "RP", "", 1, "red painted foot of the walls" },
		{ "RRF", "602a20", 1, "SP", "", 1, "maroon sheet roofs of the pond walk" },
		{ "RWD", "702824", 2, "SP", "", 1, "maroon slatted side of the pond walk (timber or metal)" },
		{ "GRN", "3a7054", 2, "SP", "", 1, "green pyatthat roof" },
	},
	Chaukhtatgyi = {
		{ "STM", "70322c", 1, "SP", "", 1, "maroon painted steel trusses" },
		{ "RFG", "48684c", 1, "SP", "", 1, "green painted sheet roof (hall turned 32 degrees: ribs would run crooked)" },
		{ "RUG", "606064", 1, "SP", "", 1, "the same sheets from below" },
		{ "NCM", "7a2e28", 1, "RP", "", 1, "maroon painted niche wall" },
		{ "NMI", "a4ceb8", 1, "RP", "", 1, "mint painted niches" },
		{ "TEA", "2c5c66", 1, "RP", "", 1, "teal painted dado" },
		{ "FLR", "96a096", 2, "MW", "", 1, "grey-green polished stone floor" },
	},
	Ngahtatgyi = {
		{ "STW", "e2e5e8", 1, "SP", "", 1, "white painted steel trusses" },
		{ "UND", "4a3630", 1, "CZ", "9b797e", 1, "corrugated roof sheets from below (their top wears this already)" },
	},
	MahaWizaya = {
		{ "Base_Cream", "f6ecc0", 1, "RP", "", 1, "cream painted base wall" },
		{ "Inside_Cream", "f6ecc0", 1, "RP", "", 1, "cream painted walk walls" },
		{ "Porch*_Cream", "f6ecc0", 1, "RP", "", 4, "cream painted porches" },
		{ "GatePavilion*_Cream", "f6ecc0", 1, "RP", "", 4, "cream painted gate pavilions" },
		{ "Inside_White", "fffffa", 1, "RP", "", 1, "white painted vaults and ceilings" },
		{ "Base_Red", "96342e", 1, "RP", "", 1, "red painted band at the foot" },
		{ "Plaza_Red", "96342e", 1, "RP", "", 1, "red painted edge of the platform" },
	},
	central_station = {
		{ "WTR", "fcfffa", 1, "RP", "", 1, "cream-white painted walls and trim" },
		{ "CEI", "f4f0e6", 1, "RP", "", 1, "painted concrete ceiling" },
	},
	strand_hotel = {
		{ "WTR", "fcfffa", 1, "RP", "", 1, "white painted trim" },
		{ "MRB", "eceae4", 1, "MW", "", 1, "white marble lobby floor and steps" },
	},
	holy_trinity = {
		{ "WTR", "fcfffa", 1, "RP", "", 1, "white painted spire and trim" },
	},
	immanuel_baptist = {
		{ "WTR", "fcfffa", 1, "RP", "", 1, "white painted church" },
	},
	TheCentral = {
		{ "Wall", "b0aca0", 1, "CB", "f1f4f7", 13, "bare concrete strips beside the tower pictures" },
	},
	IrlBuild21Nov = {
		{ "Steel", "e2e4e2", 1, "SP", "", 94, "white painted steel truss bridge" },
	},
	GemsMuseum = {
		{ "North", "d4c29c", 1, "RP", "", 1, "cream painted walls" },
		{ "East", "d4c29c", 1, "RP", "", 3, "cream painted walls" },
		{ "West", "d4c29c", 1, "RP", "", 1, "cream painted walls" },
		{ "Tower", "d4c29c", 1, "RP", "", 1, "cream painted round tower" },
		{ "Pier", "d4c29c", 1, "RP", "", 2, "cream painted porch" },
		{ "Head", "d4c29c", 1, "RP", "", 1, "cream painted porch" },
		{ "Balustrade", "d4c29c", 1, "RP", "", 4, "cream painted balcony walls" },
		{ "Column", "d4c29c", 1, "RP", "", 7, "cream painted balcony columns" },
		{ "SouthBack", "7a3e32", 1, "RP", "", 1, "maroon painted wall behind the balconies" },
		{ "Slope", "a04834", 2, "CT", "e4bac7", 4, "red tiled roof slopes" },
	},
	LotteHotelYangon = {
		{ "StoneBand", "c4c4c0", 1, "PF", "", 5, "grey stone podium band" },
		{ "Paver", "963c30", 1, "PF", "", 39, "red pavers, one part each" },
		{ "Paver", "e2d6be", 1, "PF", "", 38, "cream pavers, one part each" },
	},
	MeliaEntrance = {
		{ "Column", "2a2422", 1, "GP", "473d3a", 16, "square columns of polished black granite" },
		{ "PlanterKerb", "808082", 1, "KC", "", 14, "planter kerbs" },
	},
}

local MaterialService = game:GetService("MaterialService")
local CollectionService = game:GetService("CollectionService")
local History = game:GetService("ChangeHistoryService")
local STEP = 500 -- parts between two rests

local function fits(row: { any }, name: string): boolean
	local pat = "^" .. string.gsub(string.gsub(row[1], "[%-%.%+%(%)%[%]%%%^%$%?]", "%%%0"), "%*", ".*")
	return string.find(name, pat .. "$") ~= nil or string.find(name, pat .. "_.*$") ~= nil
end

-- a part no one has dressed yet: no picture, no map, no lamp or sign in it
local function plain(p: BasePart): boolean
	if p.Material ~= Enum.Material.SmoothPlastic or p.MaterialVariant ~= "" or p.Transparency >= 0.05 then
		return false
	end
	if p:IsA("MeshPart") and p.TextureID ~= "" then
		return false
	end
	if CollectionService:HasTag(p, "LampGlow") or CollectionService:HasTag(p, "LandmarkGlow") then
		return false
	end
	for _, c in p:GetChildren() do
		if c:IsA("SurfaceAppearance") or c:IsA("Decal") or c:IsA("SurfaceGui") or c:IsA("Light") then
			return false -- (a Texture is a Decal too)
		end
	end
	return true
end

local function run(): string
	assert(not game:GetService("RunService"):IsRunning(), "Edit only")
	assert(MODE == "look" or MODE == "do" or MODE == "undo", "MODE?")
	assert(PLACE == "" or ROWS[PLACE], "PLACE is not in ROWS: " .. PLACE)
	assert(MODE == "look" or PLACE ~= "", "one landmark at a time: set PLACE")
	local folder = workspace.Yangon1to1.Landmarks
	local out, seen = {}, 0
	local places = {}
	for name in ROWS do
		if PLACE == "" or name == PLACE then
			table.insert(places, name)
		end
	end
	table.sort(places)
	for _, place in places do
		local root = folder:FindFirstChild(place)
		if not root then
			table.insert(out, "## " .. place .. ": not in the place")
			continue
		end
		local rows = {}
		for _, row in ROWS[place] do
			local on = row[3] == 1 or (row[3] == 2 and LOOK_FIRST) or (row[3] == 3 and OWNER_WHITE)
			local mat = MAT[row[4]]
			assert(MaterialService:GetMaterialVariant(mat[1], mat[2]), "no such material in the place: " .. mat[2])
			table.insert(rows, {
				row = row, mat = mat[1], variant = mat[2],
				on = (on or MODE ~= "do") and (ONLY == "" or ONLY == row[1]),
				old = Color3.fromHex(row[2]), new = Color3.fromHex(if row[5] == "" then row[2] else row[5]),
				plain = {}, worn = {},
			})
		end
		for _, p in root:GetDescendants() do
			seen += 1
			if seen % STEP == 0 then
				task.wait()
			end
			if not p:IsA("BasePart") then
				continue
			end
			for _, r in rows do
				if fits(r.row, p.Name) then
					local hex = p.Color:ToHex()
					if hex == r.old:ToHex() and plain(p) then
						table.insert(r.plain, p)
						break
					elseif hex == r.new:ToHex() and p.Material == r.mat and p.MaterialVariant == r.variant then
						table.insert(r.worn, p)
						break
					end
				end
			end
		end
		table.insert(out, "## " .. place)
		if MODE ~= "look" then
			History:SetWaypoint("LandmarkMaterials27 before " .. MODE .. " " .. place)
		end
		for _, r in rows do
			local note = ""
			if MODE == "do" and r.on then
				for i, p in r.plain do
					if PRINT_OLD then
						table.insert(out, string.format("old|%s|%s|%s|%s", p:GetFullName(), p.Material.Name, p.MaterialVariant, p.Color:ToHex()))
					end
					p.Material = r.mat
					p.MaterialVariant = r.variant
					p.Color = r.new
					if i % STEP == 0 then
						task.wait()
					end
				end
				note = " | done " .. #r.plain
			elseif MODE == "undo" and r.on then
				for i, p in r.worn do
					p.MaterialVariant = ""
					p.Material = Enum.Material.SmoothPlastic
					p.Color = r.old
					if i % STEP == 0 then
						task.wait()
					end
				end
				note = " | undone " .. #r.worn
			elseif MODE == "do" then
				note = if ONLY ~= "" and ONLY ~= r.row[1] then " | left out: ONLY" else " | left out: level " .. r.row[3]
			end
			local count = #r.plain + #r.worn
			if count ~= r.row[6] then
				note ..= string.format(" | WARNING: %d parts on 26 Dec, %d now", r.row[6], count)
			end
			table.insert(out, string.format("%s %s | level %d | %s | plain %d, dressed %d | %s%s", r.row[1], r.row[2], r.row[3], r.variant, #r.plain, #r.worn, r.row[7], note))
		end
		if MODE ~= "look" then
			History:SetWaypoint("LandmarkMaterials27 " .. MODE .. " " .. place)
		end
		task.wait()
	end
	return table.concat(out, "\n")
end

return run()
