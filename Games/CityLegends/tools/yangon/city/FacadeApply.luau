--[[
	FacadeApply (Studio, Edit; 28 Dec 2026): real materials on the landmarks that were still plain plastic or flat glass.
	Two of our own (facade_maps.py): YgnFacadeGlass (mirror glass, every pane leans a hair) and YgnFacadePanel (white metal panels).
	Myanmar Plaza's bands are beige granite with a cream ledge, measured from photos (note 2026-11-16 Research - Myanmar Plaza...);
	the owner had set them white on 16 Nov, his "it must look identical to real life" of 28 Dec goes before that.
	return M.apply() / M.undo(): the old look is kept in the part's attribute FacadeWas.
]]
local MS = game:GetService("MaterialService")
local rgb = Color3.fromRGB
local M = {}

local function make(name: string, maps: { string })
	local v = MS:FindFirstChild(name) or Instance.new("MaterialVariant")
	v.Name, v.BaseMaterial, v.StudsPerTile = name, Enum.Material.SmoothPlastic, 40
	v.ColorMap, v.NormalMap, v.RoughnessMap = "rbxassetid://" .. maps[1], "rbxassetid://" .. maps[2], "rbxassetid://" .. maps[3]
	if maps[4] then
		v.MetalnessMap = "rbxassetid://" .. maps[4]
	end
	v.Parent = MS
end

local GLASS, PANEL, GRANITE = "YgnFacadeGlass", "YgnFacadePanel", "YgnGranitePolished"
local RENDER, STONE, BRICK = "YgnRenderPainted", "RivLimestone", "YgnBrickRed"
local OLD = { GLASS, rgb(178, 192, 202) } -- (old buildings; 118,134,146 turned into black holes)
local LOOK = {
	MyanmarCentre = {
		SPA = { PANEL, rgb(226, 219, 203) }, SPB = { PANEL, rgb(206, 201, 188) }, CRN = { PANEL, rgb(222, 214, 196) },
		MEL = { PANEL, rgb(222, 216, 202) }, FAS = { PANEL, rgb(200, 190, 166) }, SIL = { PANEL, rgb(224, 212, 188) },
		GRN = { GRANITE, rgb(212, 202, 190) }, GLA = { GLASS, rgb(158, 180, 200) }, GLB = { GLASS, rgb(146, 166, 184) },
		GLM = { GLASS, rgb(164, 182, 198) }, GLP = { GLASS, rgb(150, 172, 188) },
	},
	Sedona = { GLU = { GLASS, rgb(158, 174, 184) }, GLA = { GLASS, rgb(158, 178, 194) }, WLT = { RENDER }, CRM = { RENDER } },
	YangonConventionCentre = { GLB = { GLASS, rgb(150, 172, 192) }, RFW = { PANEL }, CLD = { PANEL }, WHT = { PANEL } },
	bogyoke_market = { GLW = OLD, PNL = { RENDER } },
	immanuel_baptist = { GLW = OLD, STN = { STONE }, STK = { STONE } },
	secretariat = { GLW = OLD, STN = { STONE }, STK = { STONE } },
	high_court = { GLW = OLD, STN = { STONE }, STK = { STONE } },
	strand_hotel = { GLW = OLD, STN = { STONE }, STK = { STONE } },
	holy_trinity = { GLW = OLD, STN = { STONE }, STK = { STONE } },
	central_station = { GLW = OLD, STN = { STONE }, STK = { STONE } },
	city_hall = { GLW = OLD },
}

local function each(f: (MeshPart, { any }) -> ())
	for place, list in LOOK do
		local lm = workspace.Yangon1to1.Landmarks:FindFirstChild(place)
		for _, q in if lm then lm:GetDescendants() else {} do
			if q:IsA("MeshPart") and q.Transparency < 1 and not q:FindFirstChildOfClass("SurfaceAppearance") then
				local s = list[(string.gsub(q.Name, "[%d_]+$", ""))]
				if s then
					f(q, s)
				end
			end
		end
	end
end

function M.apply(): string
	make(GLASS, { "103944170283659", "109379463291838", "91756992922110", "95536789527358" })
	make(PANEL, { "119966168611786", "95982548974248", "89249208769233" })
	local n, per = 0, {}
	each(function(q, s)
		if not q:GetAttribute("FacadeWas") then
			q:SetAttribute("FacadeWas", table.concat({ q.Material.Name, q.MaterialVariant, q.Color:ToHex(), tostring(q.Reflectance) }, "|"))
		end
		local v = MS:FindFirstChild(s[1], true) :: MaterialVariant
		q.Material, q.MaterialVariant, q.Reflectance = v.BaseMaterial, s[1], 0
		if s[2] then
			q.Color = s[2]
		end
		n += 1
		per[s[1]] = (per[s[1]] or 0) + 1
	end)
	local t = {}
	for k, c in per do
		table.insert(t, k .. " " .. c)
	end
	return n .. " parts: " .. table.concat(t, ", ")
end

function M.undo(): string
	local n = 0
	each(function(q)
		local was = q:GetAttribute("FacadeWas")
		if was then
			local w = string.split(was, "|")
			q.Material, q.MaterialVariant, q.Color, q.Reflectance = (Enum.Material :: any)[w[1]], w[2], Color3.fromHex(w[3]), tonumber(w[4]) :: number
			q:SetAttribute("FacadeWas", nil)
			n += 1
		end
	end)
	return n .. " back"
end

return M
