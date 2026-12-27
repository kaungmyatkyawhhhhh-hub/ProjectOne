-- The windscreen seen from the driver's seat (27 Dec 2026). Three blind judges, twice: "there seems to be no glass at all, no
-- reflection of the dash, no dust, no smears". One clear plate just inside the glass with one picture (tools/cars/
-- glass_film.py): a pale veil low down, faint wiper arcs, a few grains of dust. Only drawn in the driver's view, one per
-- player's own car; by night a windscreen mirrors almost nothing, so it fades (GlassFilm.night, called by DayCycle).
-- The place comes from Windscreens (measured per model), a car that isn't there gets a spot from the driver's eye.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Cars = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Cars")) :: any
local CarMoves = require(script.Parent:WaitForChild("CarMoves")) :: any
local Windscreens = require(script.Parent:WaitForChild("Windscreens")) :: any

local GlassFilm = {}
GlassFilm.IMAGE = "rbxassetid://135160251192028"
local TAG = "GlassFilm"
local VEIL = "GlassVeil" -- a thin white light over the whole glass, strongest at the top: what makes the street a little brighter than the cabin
local VEIL_DAY = 0.86 -- (its transparency by day; 0.62 looked even more like a camera but hid the road)
local dim = 0

-- the middle between the wheels and the wheelbase, both in the root's own space
local function wheels(car: Model, root: BasePart): (Vector3?, number)
	local at: { [string]: Vector3 } = {}
	for _, corner in { "FL", "FR", "RL", "RR" } do
		local w = car:FindFirstChild("Wheel" .. corner)
		if w and w:IsA("BasePart") then
			at[corner] = root.CFrame:PointToObjectSpace(w.Position)
		end
	end
	if not (at.FL and at.FR and at.RL and at.RR) then
		return nil, 0
	end
	local front, rear = (at.FL + at.FR) / 2, (at.RL + at.RR) / 2
	return (front + rear) / 2, (front - rear).Magnitude
end

function GlassFilm.new(car: Model): SurfaceGui?
	local root = car.PrimaryPart
	local eye = car:GetAttribute("Eye") :: Vector3?
	if not root or not eye then
		return nil
	end
	local id = car:GetAttribute("CarId") :: string?
	local spec = id and (Windscreens[Cars.modelOf(id)] or Windscreens[id])
	local mid, wb = wheels(car, root)
	local c: Vector3, n: Vector3, width: number, height: number
	if spec and mid and wb > 3 then
		n = Vector3.new(0, spec[4], -spec[3]).Unit
		c = mid + Vector3.new(0, spec[2] * wb, -spec[1] * wb) - n * 0.08
		width, height = spec[5] * wb * 1.06, spec[6] * wb * 1.1
	else
		n = Vector3.new(0, 0.87, -0.5).Unit
		c = Vector3.new(0, eye.Y + 0.35, eye.Z - 2.6)
		width, height = 4.6, 2.6
	end
	local p = Instance.new("Part")
	p.Name = "GlassFilm"
	p.Size = Vector3.new(width, height, 0.05)
	p.Transparency = 1
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
	local at = CFrame.lookAt(c, c + n) -- (front = out of the car, back = to the driver, up = up the screen)
	p.CFrame = root.CFrame * at
	local g = Instance.new("SurfaceGui")
	g.Name = "Film"
	g.Face = Enum.NormalId.Back
	g.LightInfluence = 0
	g.CanvasSize = Vector2.new(1024, 512)
	g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	g.Enabled = false
	g.MaxDistance = 6 -- (only for a camera inside the car: in photo mode it stood as a pale sheet behind the glass)
	local im = Instance.new("ImageLabel")
	im.BackgroundTransparency = 1
	im.Size = UDim2.fromScale(1, 1)
	im.Image = GlassFilm.IMAGE
	im.ImageTransparency = dim
	im.Parent = g
	im:AddTag(TAG)
	im.ZIndex = 2
	local v = Instance.new("Frame")
	v.Name = "Veil"
	v.Size = UDim2.fromScale(1, 1)
	v.BorderSizePixel = 0
	v.BackgroundColor3 = Color3.fromRGB(255, 252, 246)
	v.BackgroundTransparency = VEIL_DAY + (1 - VEIL_DAY) * math.min(dim / 0.82, 1)
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.55, 0.25), NumberSequenceKeypoint.new(1, 0.65) })
	fall.Parent = v
	v:AddTag(VEIL)
	v.Parent = g
	g.Brightness = 1.5
	g.Parent = p
	local w = Instance.new("Weld")
	w.Part0 = root
	w.Part1 = p
	w.C0 = at
	w.Parent = p
	p.Parent = car:FindFirstChild("Skin") or car -- (CarSkin switches off every picture outside the skin)
	pcall(CarMoves.film, car, p, g, im)
	return g
end

-- k: 0 by day, 1 at night
function GlassFilm.night(k: number)
	local want = math.floor(k * 0.82 * 20 + 0.5) / 20
	if want ~= dim then
		dim = want
		for _, im: any in CollectionService:GetTagged(TAG) do
			im.ImageTransparency = want
		end
		for _, v: any in CollectionService:GetTagged(VEIL) do
			v.BackgroundTransparency = VEIL_DAY + (1 - VEIL_DAY) * math.min(want / 0.82, 1)
		end
	end
end

return GlassFilm
