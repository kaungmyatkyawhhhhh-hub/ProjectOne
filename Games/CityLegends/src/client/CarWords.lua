-- The small flat pictures of shared/CarWordSpots on one imported car: model words, key signs, seat emblems (1 Jan 2027). Each is a
-- see-through part with one Texture on its Front face, like CarSkin's own badges: one draw, no SurfaceGui. CarSkin calls add once,
-- for the near skin only (never the lite one).
--   CarWords.add(skin, root, id, lo, hi, height)   -- lo, hi = the skin's box in root space; height = the car's
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local BrandLogos = require(Shared:WaitForChild("BrandLogos"))
local Spots = require(Shared:WaitForChild("CarWordSpots"))

local CarWords = {}

local THICK = 0.01

-- the picture of a row: its id, the cell's corner, the cell's size, the whole sheet's size. nil = nothing to draw (yet)
local function picture(kind: string, name: string): (string?, Vector2?, Vector2?, Vector2?)
	if kind == "badge" or kind == "press" then
		local image, at, size = BrandLogos.get(name)
		if kind == "press" then
			image = Spots.PRESS
		end
		return image, at, size, Vector2.new(BrandLogos.SHEET, BrandLogos.SHEET)
	end
	local c = Spots.CELLS[name]
	if not c then
		return nil, nil, nil, nil
	end
	local word = kind == "word"
	return if word then Spots.WORDS else Spots.SIGNS, Vector2.new(c[1], c[2]), Vector2.new(c[3], c[4]), Vector2.new(1024, if word then 1024 else 256)
end

function CarWords.add(skin: Instance, root: BasePart, id: string, lo: Vector3, hi: Vector3, height: number): number
	local rows = Spots.CARS[id]
	local long = hi.Z - lo.Z
	if not rows or long ~= long or long < 4 or long > 80 then
		return 0
	end
	local made = 0
	for _, r in rows do
		local kind, name = r[1], r[2]
		local plate = kind == "plate"
		local image, cell, size, sheet
		if not plate then
			image, cell, size, sheet = picture(kind, name)
		end
		if plate or (image and image ~= "rbxassetid://0" and cell and size and sheet) then
			local w, h = r[9] * long, r[10] * long
			local p = Instance.new("Part")
			p.Name = "CarWord"
			p.Size = Vector3.new(w, h, THICK)
			p.CastShadow = false
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
			local tint = Color3.fromRGB(r[11], r[12], r[13])
			if plate then
				p.Color = tint
				p.Material = Enum.Material.SmoothPlastic
			else
				p.Transparency = 1
				local t = Instance.new("Texture")
				t.Face = Enum.NormalId.Front
				t.Texture = image
				t.Color3 = tint
				t.StudsPerTileU = w * sheet.X / size.X
				t.StudsPerTileV = h * sheet.Y / size.Y
				t.OffsetStudsU = w * cell.X / size.X
				t.OffsetStudsV = h * cell.Y / size.Y
				t.Parent = p
			end
			local at = Vector3.new((lo.X + hi.X) / 2 + r[3] * long, -height / 2 + r[4] * long, lo.Z + r[5] * long)
			local n = Vector3.new(r[6], r[7], r[8])
			p.CFrame = root.CFrame * CFrame.lookAt(at, at + n, Vector3.yAxis) * CFrame.new(0, 0, THICK / 2)
			p.Parent = skin
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = root
			weld.Part1 = p
			weld.Parent = p
			made += 1
		end
	end
	return made
end

return CarWords
