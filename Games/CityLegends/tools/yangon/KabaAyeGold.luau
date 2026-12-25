--[[
	KabaAyeGold (26 Dec 2026): the paler real gold for Kaba Aye Pagoda, and the same gold for the other two stupas.
	Vault note: "City Legends/2026-12-26 Botataung, City Hall, Kaba Aye - photo study.md" (photos, dates, how measured).

	Run in Studio Edit: paste the whole file into execute_luau. Change RUN on the last lines:
	  "kaba"    only Kaba Aye
	  "all"     Kaba Aye + Shwedagon's main stupa + Botataung (in the satellite pictures of 8 and 11 Feb 2026 all three
	            have the same gold, so this is the setting where they belong together)
	  "undo"    puts every old colour back, on all three
	  "report"  only prints the gold that is there now
	Old values stay on each part: Before26DecColor (and Before26DecDayColor where WorldFx keeps a DayColor).

	What was measured, white-balanced on the white next to the gold, as red/green and blue/green in linear light:
	  real gold     1.31-1.35 and 0.48-0.51 (three stupas, satellite Feb 2026); Kaba Aye photo 14 Mar 2015: 1.36 and 0.52
	  game at noon  Kaba Aye 1.37 and 0.41, Botataung 1.35 and 0.39: the hue is right, the yellow is too strong
	So the material stays as it is and only the tint gets bluer. YgnGoldLeaf has its gold baked into the picture: a tint
	moves its red/green by about 60% and its blue/green by about 30% (measured on the two test pictures of 16 Nov).
	Expected on the bell at noon: 198,166,103 now -> about 184,156,104. In late sun it stays warmer: that is the light.
]]
local RunService = game:GetService("RunService")
local rgb = Color3.fromRGB

local M = {}

-- Kaba Aye: gold leaf (Metal + YgnGoldLeaf, no reflectance), was 226,222,245 on everything
M.LEAF = rgb(196, 202, 255) -- bell, lotus bands, bud, mouldings, hti, terrace ring
M.TRIM = rgb(212, 206, 255) -- merlons, porch crests, drum bands, walkway fringe: a deeper gold in the 2015 photo
-- Botataung: plain Metal, was 255,187,84
M.PLAIN = rgb(255, 190, 104)

M.KABA = {
	-- mesh name -> tint ("%d+" stands for the number)
	{ "^1_hti_YgnGoldPlate_Trim$", M.LEAF },
	{ "^2_banana_bud_YgnGoldLeaf_Bell$", M.LEAF },
	{ "^3_lotus_petal_bands_YgnGoldLeaf_Bell$", M.LEAF },
	{ "^4_bell_YgnGoldLeaf_Bell$", M.LEAF },
	{ "^4_bell_YgnGoldPlate_Trim$", M.LEAF },
	{ "^5_bell_base_moulding_rings_YgnGoldLeaf_Bell$", M.LEAF },
	{ "^6_upper_terrace_ring_YgnGoldPlate_Trim$", M.TRIM },
	{ "^6_merlon%d+_YgnGoldPlate_Trim$", M.TRIM }, -- 88
	{ "^7_circular_hall_drum_YgnGoldPlate_Trim$", M.TRIM },
	{ "^8_porch%d+_YgnGoldPlate_Trim$", M.TRIM }, -- 5
	{ "^10_walkway%d+_YgnGoldPlate_Trim$", M.TRIM }, -- 5
	-- 7_buddha01..20 stay: the statues are a deeper orange gold in the 2015 photo
}

local function landmark(name: string): Instance
	local at: Instance = workspace
	for _, n in { "Yangon1to1", "Landmarks", name } do
		local c = at:FindFirstChild(n)
		if not c then
			error("KabaAyeGold: missing " .. at:GetFullName() .. "." .. n .. " (is this the Myanmar City place, in Edit?)", 0)
		end
		at = c
	end
	return at
end

local function text(c: Color3): string
	return string.format("%d,%d,%d", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end

local function near(c: Color3, r: number, g: number, b: number): boolean
	return math.abs(c.R * 255 - r) < 2 and math.abs(c.G * 255 - g) < 2 and math.abs(c.B * 255 - b) < 2
end

local function tint(p: BasePart, color: Color3)
	if p:GetAttribute("Before26DecColor") == nil then
		p:SetAttribute("Before26DecColor", p.Color)
		if p:GetAttribute("DayColor") ~= nil then
			p:SetAttribute("Before26DecDayColor", p:GetAttribute("DayColor"))
		end
	end
	p.Color = color
	if p:GetAttribute("DayColor") ~= nil then
		p:SetAttribute("DayColor", color) -- (WorldFx puts DayColor back every morning)
	end
end

local function kaba(out: { string })
	local visual = landmark("KabaAye"):FindFirstChild("Visual")
	if not visual then
		error("KabaAyeGold: missing Landmarks.KabaAye.Visual", 0)
	end
	for _, rule in M.KABA do
		local n, was, odd = 0, "", 0
		for _, d in visual:GetDescendants() do
			if d:IsA("BasePart") and string.match(d.Name, rule[1]) then
				if was == "" then
					was = text(d.Color)
				end
				if d.MaterialVariant ~= "YgnGoldLeaf" then
					odd += 1
				end
				tint(d, rule[2])
				n += 1
			end
		end
		local name = string.gsub(string.gsub(string.gsub(rule[1], "%^", ""), "%$", ""), "%%d%+", "#")
		if n == 0 then
			table.insert(out, "KabaAye  " .. name .. "  MISSING: no mesh with this name")
		else
			table.insert(out, string.format("KabaAye  %s  x%d  %s -> %s%s", name, n, was, text(rule[2]), if odd > 0 then "  (" .. odd .. " not on YgnGoldLeaf: look at them)" else ""))
		end
	end
end

local function others(out: { string })
	-- Shwedagon: only the main stupa's own meshes (SHW_Stupa_...): only its gold was measured
	local n = 0
	for _, d in landmark("Shwedagon"):GetDescendants() do
		if d:IsA("MeshPart") and string.find(d.Name, "^SHW_Stupa_") and (d.MaterialVariant == "YgnGoldLeaf" or d.MaterialVariant == "YgnGoldPlate") then
			table.insert(out, string.format("Shwedagon  %s  %s -> %s", d.Name, text(d.Color), text(M.LEAF)))
			tint(d, M.LEAF)
			n += 1
		end
	end
	if n == 0 then
		table.insert(out, "Shwedagon  MISSING: no gold mesh SHW_Stupa_... found")
	end
	-- Botataung: every plain gold part (groups GLD, GWF, GWR); its foil trim and carved panels stay
	n = 0
	for _, d in landmark("Botataung"):GetDescendants() do
		if d:IsA("BasePart") and d.Material == Enum.Material.Metal and d.MaterialVariant == "" and (near(d.Color, 255, 187, 84) or near(d.Color, 255, 190, 104)) then
			tint(d, M.PLAIN)
			n += 1
		end
	end
	table.insert(out, string.format("Botataung  plain gold  x%d  255,187,84 -> %s%s", n, text(M.PLAIN), if n == 0 then "  MISSING: its gold has another colour now" else ""))
end

function M.kaba(): string
	assert(not RunService:IsRunning(), "KabaAyeGold: run this in Edit, not in Play")
	local out = {}
	kaba(out)
	return "KabaAyeGold: Kaba Aye\n" .. table.concat(out, "\n")
end

function M.all(): string
	assert(not RunService:IsRunning(), "KabaAyeGold: run this in Edit, not in Play")
	local out = {}
	kaba(out)
	others(out)
	return "KabaAyeGold: all three\n" .. table.concat(out, "\n")
end

function M.undo(): string
	assert(not RunService:IsRunning(), "KabaAyeGold: run this in Edit, not in Play")
	local out = {}
	for _, name in { "KabaAye", "Shwedagon", "Botataung" } do
		local n = 0
		for _, d in landmark(name):GetDescendants() do
			-- (gold only: Before26DecColor on Botataung's floor belongs to BotataungYard)
			local old = d:IsA("BasePart") and d.Material == Enum.Material.Metal and d:GetAttribute("Before26DecColor")
			if old then
				d.Color = old
				local day = d:GetAttribute("Before26DecDayColor")
				if day then
					d:SetAttribute("DayColor", day)
				end
				d:SetAttribute("Before26DecColor", nil)
				d:SetAttribute("Before26DecDayColor", nil)
				n += 1
			end
		end
		table.insert(out, string.format("%s: %d parts have their old gold again", name, n))
	end
	return "KabaAyeGold: undo\n" .. table.concat(out, "\n")
end

function M.report(): string
	local out = {}
	for _, name in { "KabaAye", "Shwedagon", "Botataung" } do
		local seen = {}
		for _, d in landmark(name):GetDescendants() do
			if d:IsA("BasePart") and (d.Material == Enum.Material.Metal or d.Material == Enum.Material.Foil) then
				local k = string.format("%s  %s  %s %s  refl %.2f", name, text(d.Color), d.Material.Name, d.MaterialVariant, d.Reflectance)
				seen[k] = (seen[k] or 0) + 1
			end
		end
		for k, n in seen do
			table.insert(out, k .. "  x" .. n)
		end
	end
	table.sort(out)
	return "KabaAyeGold: now\n" .. table.concat(out, "\n")
end

local RUN = "kaba" -- "kaba" | "all" | "undo" | "report"
local said = M[RUN]()
print(said)
return said
