--[[
	CityHallPaint (26 Dec 2026): Yangon City Hall in its real paint: white walls, white and light grey tiers, no lilac,
	no green eaves, no gold spires, pale sea-green metal roofs.
	Vault note: "City Legends/2026-12-26 Botataung, City Hall, Kaba Aye - photo study.md" (photos, dates, how measured).

	Run in Studio Edit: paste the whole file into execute_luau. Change RUN on the last lines:
	  "apply"   paints (safe to run twice)
	  "undo"    puts every old colour back
	  "report"  only prints the colours that are there now
	Old values stay on each part: Before26DecColor, Before26DecReflectance (and Before26DecDayColor where WorldFx keeps
	a DayColor). Only colours change: no part is made, moved or deleted. The night neon and lamps
	(Landmarks.IrlNight21Nov.CityHall, tag FacadeNight) are not touched here: see DowntownNight.luau.

	Colours = the sunlit paint in the photo of 22 Jan 2020 (Commons 02f-Yangon City Hall (NgnL)-09793), divided by the
	sunlit wall next to it, times normal white masonry paint (232, 232, 228). The photos of 13 Mar 2026 and 30 Jun 2026
	show the same paint. The roof is from the satellite picture of Feb 2026 and is less exact.
]]
local RunService = game:GetService("RunService")
local rgb = Color3.fromRGB

local M = {}

-- part name -> new colour (now = what IrlNight21Nov.luau gave it), new reflectance if it changes
-- (26 Dec, later: looked at in Play) the first, measured whites burnt out to paper in the noon sun and the "Metal" roofs came
-- out brown: a step darker, on real materials (4 = material, 5 = variant)
local RENDER, STEEL = { Enum.Material.Plaster, "YgnRenderWeathered" }, { Enum.Material.Metal, "YgnSteelPainted" }
M.PAINT = {
	Wall = { rgb(222, 227, 233), now = "238,230,212 cream", mat = RENDER },
	Block = { rgb(222, 227, 233), now = "238,230,212 cream", mat = RENDER },
	Drum = { rgb(222, 227, 233), now = "238,230,212 cream", mat = RENDER },
	Trim = { rgb(190, 192, 190), now = "218,206,182 tan" }, -- carved bands: white with grey in the holes, averaged
	BlockBand = { rgb(190, 192, 190), now = "218,206,182 tan" },
	Eave = { rgb(200, 201, 198), now = "70,120,84 green" }, -- the white board under each row of crests
	Roof = { rgb(172, 182, 185), now = "132,104,156 lilac", mat = STEEL }, -- the tiers, covered by rows of light grey crests
	RoofCore = { rgb(172, 182, 185), now = "132,104,156 lilac", mat = STEEL },
	RoofHip = { rgb(150, 158, 161), now = "132,104,156 lilac" },
	Horn = { rgb(146, 153, 155), now = "232,180,70 gold" }, -- corner crests
	Spire = { rgb(160, 167, 169), now = "232,180,70 gold", refl = 0 },
	SpireRod = { rgb(146, 152, 154), now = "232,180,70 gold", refl = 0 }, -- bare metal; thin in every photo: a guess
	SpireBud = { rgb(146, 152, 154), now = "232,180,70 gold", refl = 0 },
}
-- the big flat roof mesh in city_hall.Visual
M.ROOF = { name = "SLB", color = rgb(150, 170, 158), now = "168,164,156 grey" }

local function hall(): Instance
	local at: Instance = workspace
	for _, n in { "Yangon1to1", "Landmarks", "city_hall" } do
		local c = at:FindFirstChild(n)
		if not c then
			error("CityHallPaint: missing " .. at:GetFullName() .. "." .. n .. " (is this the Myanmar City place, in Edit?)", 0)
		end
		at = c
	end
	return at
end

local function text(c: Color3): string
	return string.format("%d,%d,%d", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end

local function paint(p: BasePart, color: Color3, refl: number?, mat: { any }?)
	if p:GetAttribute("Before26DecColor") == nil then
		p:SetAttribute("Before26DecColor", p.Color)
		p:SetAttribute("Before26DecReflectance", p.Reflectance)
		if p:GetAttribute("DayColor") ~= nil then
			p:SetAttribute("Before26DecDayColor", p:GetAttribute("DayColor"))
		end
	end
	p.Color = color
	if mat then
		if p:GetAttribute("Before26DecMaterial") == nil then
			p:SetAttribute("Before26DecMaterial", p.Material.Name)
			p:SetAttribute("Before26DecVariant", p.MaterialVariant)
		end
		p.Material, p.MaterialVariant = mat[1], mat[2]
	end
	if refl then
		p.Reflectance = refl
	end
	if p:GetAttribute("DayColor") ~= nil then
		p:SetAttribute("DayColor", color) -- (WorldFx puts DayColor back every morning)
	end
end

function M.apply(): string
	assert(not RunService:IsRunning(), "CityHallPaint: run this in Edit, not in Play")
	local h = hall()
	local model = h:FindFirstChild("Rebuild21Nov")
	if not model then
		error("CityHallPaint: missing " .. h:GetFullName() .. ".Rebuild21Nov (made by IrlNight21Nov.cityHallModel)", 0)
	end
	local out, count, was, other = {}, {}, {}, {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			local look = M.PAINT[d.Name]
			if look then
				was[d.Name] = was[d.Name] or text(d.Color)
				paint(d, look[1], look.refl, look.mat)
				count[d.Name] = (count[d.Name] or 0) + 1
			else
				other[d.Name] = (other[d.Name] or 0) + 1
			end
		end
	end
	for name, look in M.PAINT do
		if count[name] then
			table.insert(out, string.format("%-10s %4d parts  %s -> %s", name, count[name], was[name], text(look[1])))
		else
			table.insert(out, string.format("%-10s MISSING: no part with this name in Rebuild21Nov", name))
		end
	end
	table.sort(out)
	for name, n in other do
		table.insert(out, string.format("%-10s %4d parts  left as they are", name, n))
	end
	local visual = h:FindFirstChild("Visual")
	local n = 0
	if visual then
		for _, d in visual:GetDescendants() do
			if d:IsA("BasePart") and d.Name == M.ROOF.name then
				local old = text(d.Color)
				paint(d, M.ROOF.color)
				n += 1
				table.insert(out, string.format("Visual.%s  main roof  %s -> %s", M.ROOF.name, old, text(M.ROOF.color)))
			end
		end
	end
	if n == 0 then
		table.insert(out, "Visual." .. M.ROOF.name .. " MISSING: the main roof keeps its colour")
	end
	return "CityHallPaint: painted\n" .. table.concat(out, "\n")
end

function M.undo(): string
	assert(not RunService:IsRunning(), "CityHallPaint: run this in Edit, not in Play")
	local n = 0
	for _, d in hall():GetDescendants() do
		if d:IsA("BasePart") then
			local old = d:GetAttribute("Before26DecColor")
			if old then
				d.Color = old
				if d:GetAttribute("Before26DecMaterial") then
					d.Material = (Enum.Material :: any)[d:GetAttribute("Before26DecMaterial")]
					d.MaterialVariant = d:GetAttribute("Before26DecVariant") or ""
				end
				d.Reflectance = d:GetAttribute("Before26DecReflectance") or d.Reflectance
				local day = d:GetAttribute("Before26DecDayColor")
				if day then
					d:SetAttribute("DayColor", day)
				end
				for _, a in { "Before26DecColor", "Before26DecReflectance", "Before26DecDayColor", "Before26DecMaterial", "Before26DecVariant" } do
					d:SetAttribute(a, nil)
				end
				n += 1
			end
		end
	end
	return string.format("CityHallPaint: %d parts have their old colour again", n)
end

-- every name + colour in the model, so a leftover lilac or cream part shows up
function M.report(): string
	local seen, out = {}, {}
	for _, d in hall():GetDescendants() do
		if d:IsA("BasePart") then
			local k = string.format("%-12s %-12s %s", d.Name, text(d.Color), d.Material.Name)
			seen[k] = (seen[k] or 0) + 1
		end
	end
	for k, n in seen do
		table.insert(out, string.format("%s  x%d", k, n))
	end
	table.sort(out)
	return "CityHallPaint: now\n" .. table.concat(out, "\n")
end

local RUN = "apply" -- "apply" | "undo" | "report"
local said = M[RUN]()
print(said)
return said
