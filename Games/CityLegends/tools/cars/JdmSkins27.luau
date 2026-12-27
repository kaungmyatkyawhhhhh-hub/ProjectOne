-- (2026-12-27) Edit, run as a plain chunk, returns one string. Five models lost the colour or picture of some parts at import
-- (plain import grey 163,162,165). This gives them back: every part of that name in "<id>" and "<id>@doors" (doors too, Wheels not).
-- Pictures: imports/sync/jdm_skins, drawn on the source models' own UVs. What was there is kept in OldColor27 / OldTex27 / OldLook27.
-- MODE: "check" = change nothing, only count. "place" = put the looks on. "undo" = everything back as it was.
local MODE = "place"

local WHITE, SMOOTH, SATIN, DULL = 80706608384906, 80957038981509, 94790098698658, 86359437843421 -- plain 8 px pictures: 255, 12, 44, 143
local function metal(r: number, g: number, b: number, rough: number)
	return { tint = { r, g, b }, sa = { color = WHITE, metal = WHITE, rough = rough } }
end
local RUBBER = { color = { 20, 20, 22 }, variant = "CL_CabinHard" } -- rough black (that picture is almost white, mean 240: the colour stays)
local BLACK = { color = { 26, 26, 28 } } -- satin black plastic
local GLOSS = { color = { 12, 12, 13 }, variant = "CL_GlassGloss" }
local CHROME = metal(200, 202, 205, SMOOTH)
local COLOURED = { sa = { color = 80033646672681, metal = 118510902412952, rough = 120894728952249 } } -- (Evo X trim: one picture of colour patches)

local LOOK = {
	pleiad_gc8 = {
		Body_Base = { tex = 111300168659429 },
		Body_Cabin = { tex = 137513423496863 }, -- (the picture the @doors body already has)
		Body_CabinRear = { tex = 99220948483232 },
		Body_Grille = { tex = 96716497941785 },
		Body_Lamp = { tex = 129080467804574 },
		Body_Lamp2 = { sa = { color = 116043132210495 } }, -- extra: it had a look, but the tail lamps' red was washed out to pink
		Body_Trim = { sa = { color = 93503477230727, metal = 129284362239773, rough = 72786170145544 } }, -- exhaust and door strips
		Body_TrimMisc = { tex = 81993956154800 },
	},
	pleiad_gdb = {
		Body_Lamp = { sa = { color = 120767659764658, metal = 124741830366196, rough = 119500796705653 } },
		Body_Trim = RUBBER,
		Body_Trim2 = GLOSS,
	},
	pleiad_zc6 = {
		Body_Chrome = CHROME,
		Body_Lamp = { sa = { color = 112840230676906, metal = 118597544213068, rough = 138115277123340 } },
		Body_Trim = GLOSS,
		Body_TrimMisc = BLACK,
	},
	ronin_ct9a = {
		Body_Alu = metal(150, 152, 156, DULL),
		Body_Base = RUBBER,
		Body_Lamp = { sa = { color = 85918237184049, metal = 133309698634253, rough = SATIN } },
		Body_Mirror = CHROME,
		Body_Trim = RUBBER,
		Body_Trim2 = BLACK,
	},
	ronin_cz4a = {
		Body_Base = RUBBER,
		Body_Lamp = { sa = { color = 134830992902988, metal = 124883724181193, rough = 98204929595324 } },
		Body_Trim_p1 = COLOURED,
		Body_Trim_p2 = COLOURED,
		Body_Trim_p3 = COLOURED,
		Body_Trim_p4 = COLOURED,
	},
} :: { [string]: { [string]: any } }

local CM = game:GetService("ReplicatedStorage"):FindFirstChild("CarModels", true)
local Http = game:GetService("HttpService")
local MAPS = { color = "ColorMap", normal = "NormalMap", rough = "RoughnessMap", metal = "MetalnessMap" }
local GREY = Color3.fromRGB(163, 162, 165)

local function uri(id: number): string
	return "rbxassetid://" .. string.format("%d", id)
end
local function rgb(t: { number }): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end

local function keep(p: any)
	if p:GetAttribute("OldLook27") then
		return -- (a second run keeps the first notes)
	end
	local old: any = { material = p.Material.Name, variant = p.MaterialVariant }
	local s = p:FindFirstChildOfClass("SurfaceAppearance")
	if s then
		old.sa = { name = s.Name, alpha = s.AlphaMode.Name, tint = { s.Color.R, s.Color.G, s.Color.B } }
		for k, prop in MAPS do
			old.sa[k] = s[prop]
		end
	end
	p:SetAttribute("OldColor27", p.Color)
	p:SetAttribute("OldTex27", p.TextureID)
	p:SetAttribute("OldLook27", Http:JSONEncode(old))
end

local function clear(p: any)
	for _, c in p:GetChildren() do
		if c:IsA("SurfaceAppearance") then
			c:Destroy()
		end
	end
end

local function place(p: any, look: any)
	keep(p)
	clear(p)
	p.Material = Enum.Material.SmoothPlastic
	p.MaterialVariant = look.variant or ""
	p.TextureID = if look.tex then uri(look.tex) else ""
	if look.color then
		p.Color = rgb(look.color)
	end
	if look.sa then
		local s = Instance.new("SurfaceAppearance") :: any
		s.Name = "Jdm27"
		for k, id in look.sa do
			s[MAPS[k]] = uri(id)
		end
		if look.tint then
			s.Color = rgb(look.tint)
		end
		s.Parent = p
	end
end

local function undo(p: any): boolean
	local note = p:GetAttribute("OldLook27")
	if not note then
		return false
	end
	local old = Http:JSONDecode(note)
	clear(p)
	p.Color = p:GetAttribute("OldColor27")
	p.TextureID = p:GetAttribute("OldTex27")
	p.Material = (Enum.Material :: any)[old.material]
	p.MaterialVariant = old.variant
	if old.sa then
		local s = Instance.new("SurfaceAppearance") :: any
		s.Name = old.sa.name
		s.AlphaMode = (Enum.AlphaMode :: any)[old.sa.alpha]
		s.Color = Color3.new(old.sa.tint[1], old.sa.tint[2], old.sa.tint[3])
		for k, prop in MAPS do
			s[prop] = old.sa[k]
		end
		s.Parent = p
	end
	for _, a in { "OldColor27", "OldTex27", "OldLook27" } do
		p:SetAttribute(a, nil)
	end
	return true
end

assert(CM, "no CarModels")
assert(MODE == "check" or MODE == "place" or MODE == "undo", "MODE?")
local out, bare = { "JdmSkins27 " .. MODE }, {}
for _, id in { "pleiad_gc8", "pleiad_gdb", "pleiad_zc6", "ronin_ct9a", "ronin_cz4a" } do
	for _, name in { id, id .. "@doors" } do
		local model = CM:FindFirstChild(name)
		if not model then
			table.insert(out, name .. ": NO MODEL")
			continue
		end
		local n, seen = 0, {}
		for _, p in model:GetDescendants() do
			if not p:IsA("MeshPart") or p:FindFirstAncestor("Wheels") then
				continue
			end
			local look = LOOK[id][p.Name]
			if look then
				seen[p.Name] = true
				if MODE == "place" then
					place(p, look)
					n += 1
				elseif MODE == "check" or undo(p) then
					n += 1
				end
			end
			-- still plain import grey (Body_Paint gets its colour from the game, LampFx parts are its lights)
			if p.Color == GREY and p.TextureID == "" and p.MaterialVariant == "" and p.Name:sub(1, 10) ~= "Body_Paint" and not p:FindFirstChildOfClass("SurfaceAppearance") then
				table.insert(bare, name .. "/" .. (if p.Parent == model then "" else p.Parent.Name .. "/") .. p.Name)
			end
		end
		local missing = {}
		for part in LOOK[id] do
			if not seen[part] then
				table.insert(missing, part)
			end
		end
		table.sort(missing)
		table.insert(out, string.format("%s: %d parts%s", name, n, if #missing > 0 then ", not found: " .. table.concat(missing, " ") else ""))
	end
end
table.insert(out, "still without a look: " .. #bare .. (if #bare > 0 then " = " .. table.concat(bare, " ") else ""))
return table.concat(out, "\n")
