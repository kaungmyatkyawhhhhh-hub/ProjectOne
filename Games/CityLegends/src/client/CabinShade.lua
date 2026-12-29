--!strict
-- CabinShade (29 Dec 2026). On phones and at low quality the world has no shadows: at noon the sun then shines through the
-- roof, and white dials and leather burn out (the Gallardo's dials were white balls, half the SVJ's dash a white patch).
-- While shadows are off, everything inside the cabin of the car you sit in is drawn darker by day, about as dark as a
-- roof makes it. Colours only, once when something changes: no parts, nothing per frame.
--   CabinShade.sit(model)   you sit in this car      CabinShade.leave()   its own colours again

local Lighting = game:GetService("Lighting")
local Live = require(script.Parent:WaitForChild("DashGauges"):WaitForChild("Live")) :: any

local CabinShade = {}
local DARK = 0.42 -- by full day, against the maker's colour

local seat: Model? = nil
local was: { [Instance]: Color3 } = {}
local last = 1

local function share(): number
	return if Lighting.GlobalShadows then 1 else 1 - (1 - DARK) * (1 - Live.night())
end

local function draw(force: boolean?)
	local k = math.floor(share() * 20 + 0.5) / 20
	if k == last and not force then
		return
	end
	last = k
	for o, c in was do
		if o.Parent then
			(o :: any).Color = Color3.new(c.R * k, c.G * k, c.B * k)
		end
	end
end

-- a part with its whole box between the doors, under the roof and behind the engine wall
local function inside(p: BasePart, root: CFrame, eye: Vector3, half: number): boolean
	local cf, h = root:ToObjectSpace(p.CFrame), p.Size / 2
	local at = cf.Position
	local ex = math.abs(cf.RightVector.X) * h.X + math.abs(cf.UpVector.X) * h.Y + math.abs(cf.LookVector.X) * h.Z
	local ey = math.abs(cf.RightVector.Y) * h.X + math.abs(cf.UpVector.Y) * h.Y + math.abs(cf.LookVector.Y) * h.Z
	local ez = math.abs(cf.RightVector.Z) * h.X + math.abs(cf.UpVector.Z) * h.Y + math.abs(cf.LookVector.Z) * h.Z
	return math.abs(at.X) + ex < half and at.Y + ey < eye.Y + 0.6 and at.Z - ez > eye.Z - 3.8 and at.Z + ez < eye.Z + 6
end

function CabinShade.leave()
	last = 1
	for o, c in was do
		if o.Parent then
			(o :: any).Color = c
		end
	end
	table.clear(was)
	seat = nil
end

function CabinShade.sit(model: Model)
	if seat == model then
		return
	end
	CabinShade.leave()
	local skin, root, eye, width = model:FindFirstChild("Skin"), model.PrimaryPart, model:GetAttribute("Eye"), model:GetAttribute("Width")
	if not skin or not root or typeof(eye) ~= "Vector3" or type(width) ~= "number" then
		return
	end
	seat = model
	for _, d in skin:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.3 and d.Material ~= Enum.Material.Neon then
			local name = tostring(d:GetAttribute("SrcName") or "")
			if not name:find("^Body_Paint") and not d.Name:find("^SkinWheel") and not d.Name:find("^SkinCaliper") and inside(d, root.CFrame, eye, width / 2 - 0.12) then
				local sa = d:FindFirstChildOfClass("SurfaceAppearance")
				if sa then
					was[sa] = sa.Color
				else
					was[d] = d.Color
				end
			end
		end
	end
	draw(true)
end

Lighting:GetPropertyChangedSignal("GlobalShadows"):Connect(function()
	draw()
end)
task.spawn(function()
	while true do
		task.wait(3)
		if seat and not Lighting.GlobalShadows then
			draw()
		end
	end
end)

return CabinShade
