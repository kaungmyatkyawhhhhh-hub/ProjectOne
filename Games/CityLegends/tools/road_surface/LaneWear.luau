--[[
	LaneWear (Studio, Edit; 26 Dec 2026, owner: streets "clean, but used"): two polished wheel tracks and an oil-drip stripe
	in every lane of the main roads and flyovers. One see-through mesh per road cell, RMeshW, made by lane_wear.py.

	1. Upload imports/sync/wear/lane_wear.png as an Image, put its id in COLOR_MAP.
	2. Upload and insert wear_1 .. wear_4.glb (as the road packs of 24 Dec), all in one folder or one by one.
	local L = require(game.ServerStorage.ClaudeTools.LaneWear:Clone())
	L.place(folder)                      -> every RMeshW into its Workspace.Yangon1to1.Roads.Meshes.Cell_<cell>
	L.place(folder, { ["22x17"] = true }) -> only these cells (try one first)
	L.remove()                           -> all of them out again (nothing else is touched)
	Placing again replaces the old RMeshW of a cell. Every RMeshW wears the tag LowHide: hidden in low-end mode (client/LowEnd).
]]

local COLOR_MAP = "rbxassetid://89090450345943" -- lane_wear.png (uploaded 26 Dec)
local LIFT = 0 -- studs up or down for all strips; the meshes already lie 0.17 over the road and 0.09 over its paint

local L = {}

local function root()
	return workspace.Yangon1to1.Roads.Meshes
end

-- W_<cell>s0_<x>_<y>_<z>_<size x>_<y>_<z> in hundredths, n = minus (glb.code, as YangonRoadSwap)
local function parse(name: string): (string?, Vector3?)
	local id, cx, cy, cz = string.match(name, "^W_(%w+)_(n?%d+)_(n?%d+)_(n?%d+)_")
	if not id then
		return nil, nil
	end
	local function num(s)
		return if string.sub(s, 1, 1) == "n" then -tonumber(string.sub(s, 2)) / 100 else tonumber(s) / 100
	end
	return string.match(id, "^(.-)s%d+$") or id, Vector3.new(num(cx), num(cy), num(cz))
end

function L.place(holding: Instance, cells: { [string]: boolean }?): string
	assert(COLOR_MAP ~= "rbxassetid://0", "LaneWear: put the id of lane_wear.png in COLOR_MAP first")
	local look = Instance.new("SurfaceAppearance")
	look.AlphaMode = Enum.AlphaMode.Transparency
	look.ColorMap = COLOR_MAP
	local placed, skipped = 0, {}
	for _, m in holding:GetDescendants() do
		local cell, centre = nil, nil
		if m:IsA("MeshPart") then
			cell, centre = parse(m.Name)
		end
		if cell and centre and (not cells or cells[cell]) then
			local folder = root():FindFirstChild("Cell_" .. cell)
			if folder then
				local old = folder:FindFirstChild("RMeshW")
				while old do
					old:Destroy()
					old = folder:FindFirstChild("RMeshW")
				end
				local p = m:Clone()
				for _, c in p:GetChildren() do
					c:Destroy()
				end
				p.Name = "RMeshW"
				p.CFrame = CFrame.new(centre + Vector3.new(0, LIFT, 0))
				p.TextureID = ""
				p.Anchored = true
				p.CanCollide = false
				p.CanQuery = false
				p.CanTouch = false
				p.CastShadow = false
				p.DoubleSided = false
				-- the road's own look (YangonRoadSwap.LOOK.R): what shows until the picture has loaded
				p.Material = Enum.Material.Asphalt
				p.MaterialVariant = "YgnRoadAsphalt"
				p.Color = Color3.fromRGB(110, 110, 112)
				look:Clone().Parent = p
				p.Parent = folder
				p.RenderFidelity = Enum.RenderFidelity.Precise
				p.CollisionFidelity = Enum.CollisionFidelity.Box -- (after parenting: a clone's doesn't stick)
				placed += 1
				if placed % 10 == 0 then
					task.wait()
				end
			else
				table.insert(skipped, m.Name)
			end
		end
	end
	look:Destroy()
	return string.format("%d placed, %d without a cell %s", placed, #skipped, string.sub(table.concat(skipped, " "), 1, 300))
end

function L.remove(): string
	local n = 0
	for _, p in root():GetDescendants() do
		if p.Name == "RMeshW" then
			p:Destroy()
			n += 1
		end
	end
	return n .. " out"
end

return L
