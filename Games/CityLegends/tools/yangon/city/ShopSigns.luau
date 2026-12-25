--!strict
--[[
	ShopSigns (Studio, Edit; 2026-12-26): the Burmese + English shop signs on the ordinary buildings, made by shop_signs.py
	and shop_sign_atlas.py. One MeshPart per 1,792-stud map cell and picture: 284 meshes, 117,786 triangles, no collision.

	1. Upload imports/sync/signs/shop_signs_1.png and _2.png as Images, put their ids in TEXTURES.
	2. Upload shop_signs_pack_1..4.glb as Models, load each one (InsertService:LoadAsset) and place it:
		local S = require(ServerStorage.ClaudeTools.ShopSigns:Clone())
		S.place(model) -> report     once per pack; placing a pack again replaces its own meshes
		S.check()      -> report     after the last pack
		S.undo()                     takes every sign out again
]]
local TEXTURES = { -- atlas number -> image
	"rbxassetid://102476395444963", -- shop_signs_1.png
	"rbxassetid://124979144120311", -- shop_signs_2.png
}
local GLOWS = { -- which of them are lit boxes at night (shop_signs_glow.py)
	"rbxassetid://93154744150037", -- shop_signs_glow_1.png
	"rbxassetid://73336757272560", -- shop_signs_glow_2.png
}
local GLOW = 0.9 -- how bright at night (WorldFx.setFacadeNight reads the attribute)
local MESHES = 284
local FIDELITY = Enum.RenderFidelity.Precise -- (Automatic dropped the thin quads of the road lines: 26 Dec)

local S = {}

local function number(s: string): number
	local v = string.gsub(s, "n", "-")
	return (tonumber(v) :: number) / 100
end

-- "ShopSigns_<cell>_<atlas>_cx_cy_cz_sx_sy_sz" (hundredths of a stud, "n" = minus; the importer may add "_Node" to the parent)
local function parse(name: string): (string?, number, Vector3, Vector3)
	local cell, atlas, cx, cy, cz, sx, sy, sz =
		string.match(name, "^ShopSigns_(c%d+x%d+)_(%d)_(n?%d+)_(n?%d+)_(n?%d+)_(%d+)_(%d+)_(%d+)")
	if not cell then
		return nil, 0, Vector3.zero, Vector3.zero
	end
	return cell :: string, tonumber(atlas) :: number, Vector3.new(number(cx), number(cy), number(cz)), Vector3.new(number(sx), number(sy), number(sz))
end

local function map(): Instance
	return workspace:FindFirstChild("Yangon1to1") or error("workspace.Yangon1to1 is not in this place")
end

function S.place(model: Instance): string
	for i, id in TEXTURES do
		assert(id ~= "rbxassetid://0", "put the uploaded picture's id in TEXTURES[" .. i .. "] first")
	end
	local root = map()
	local folder = root:FindFirstChild("ShopSigns")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "ShopSigns"
		folder.Parent = root
	end
	local n, refused = 0, 0
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") then
			local cell, atlas, centre, size = parse(d.Name)
			if not cell and d.Parent then
				cell, atlas, centre, size = parse(d.Parent.Name)
			end
			if cell then
				local q = d:Clone()
				q:ClearAllChildren()
				q.Name = "ShopSigns_" .. cell .. "_" .. atlas
				q.Size = size
				q.CFrame = CFrame.new(centre)
				q.Anchored = true
				q.CanCollide = false
				q.CanQuery = false
				q.CanTouch = false
				q.CastShadow = false
				q.Color = Color3.new(1, 1, 1)
				q.Material = Enum.Material.SmoothPlastic
				q.Transparency = 0
				q.Reflectance = 0
				q.DoubleSided = false
				q.TextureID = TEXTURES[atlas]
				local ok = pcall(function() -- (needs plugin rights: the command bar and the MCP have them)
					q.RenderFidelity = FIDELITY
					q.CollisionFidelity = Enum.CollisionFidelity.Box
				end)
				if not ok then
					refused += 1
				end
				local sa = Instance.new("SurfaceAppearance") :: any
				sa.ColorMap = TEXTURES[atlas]
				sa.EmissiveMaskContent = Content.fromUri(GLOWS[atlas])
				sa.EmissiveStrength = 0
				sa.Parent = q
				q:SetAttribute("Glow", GLOW)
				q:AddTag("FacadeNight")
				local old = folder:FindFirstChild(q.Name)
				if old then
					old:Destroy()
				end
				q.Parent = folder
				n += 1
				if n % 20 == 0 then
					task.wait()
				end
			end
		end
	end
	return string.format("%d sign meshes placed, %d of %d in the folder, fidelity refused on %d", n, #folder:GetChildren(), MESHES, refused)
end

function S.check(): string
	local folder = map():FindFirstChild("ShopSigns")
	if not folder then
		return "no signs in the place"
	end
	local bad = {}
	for _, q in folder:GetChildren() do
		if not q:IsA("MeshPart") or not q.Anchored or q.CanCollide or q.CanQuery or q.CanTouch or q.CastShadow or q.TextureID == "" then
			table.insert(bad, q.Name)
		end
	end
	return string.format("%d of %d meshes, %d wrong %s", #folder:GetChildren(), MESHES, #bad, table.concat(bad, " "))
end

function S.undo(): string
	local folder = map():FindFirstChild("ShopSigns")
	if folder then
		folder:Destroy()
	end
	return "signs out"
end

return S
