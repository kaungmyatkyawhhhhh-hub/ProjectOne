--!strict
--[[
	HopKey (1 Jan 2027): the bounce key in the cabin of the big Tri-Stars (shared/HopData): a small dark key with a car between two
	arrows and a lamp that burns while it bounces. Click or tap it, or J. Also: the sound of every bouncing car near you, and the
	other players' wheels, which stay on the ground while their car goes up and down.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local HopData = require(Shared:WaitForChild("HopData"))
local Strings = require(Shared:WaitForChild("Strings"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local UI = require(script.Parent:WaitForChild("UI"))

local HopKey = {}
local SIZE = Vector3.new(0.2, 0.125, 0.03) -- studs: 6.7 by 4.2 cm
local AMBER, INK = Color3.fromRGB(255, 176, 64), Color3.fromRGB(214, 218, 224)
type Key = { car: Model, part: Part, rest: CFrame, lamp: Frame, weld: Weld }
local key: Key? = nil
local pressedAt = -9
local hinted = false

local function bar(parent: Instance, x: number, y: number, w: number, h: number, turn: number?, round: number?, c: Color3?): Frame
	local f = Instance.new("Frame")
	f.AnchorPoint, f.BorderSizePixel = Vector2.new(0.5, 0.5), 0
	f.Position, f.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	f.Rotation, f.BackgroundColor3 = turn or 0, c or INK
	if round then
		local k = Instance.new("UICorner")
		k.CornerRadius = UDim.new(0, round)
		k.Parent = f
	end
	f.Parent = parent
	return f
end

-- the picture on the key, 200 x 125: a car from the side, an arrow up and an arrow down on each side of it
local function face(part: Part): Frame
	local g = Instance.new("SurfaceGui")
	g.Name, g.Face = "Face", Enum.NormalId.Back
	g.SizingMode, g.CanvasSize = Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(200, 125)
	g.LightInfluence, g.Brightness, g.MaxDistance, g.Active = 0.35, 1, 12, false
	g.Parent = part
	bar(g, 100, 62, 96, 17, 0, 7)
	bar(g, 97, 47, 50, 20, 0, 9)
	for _, x in { 72, 128 } do
		bar(g, x, 72, 24, 24, 0, 12, Color3.fromRGB(22, 23, 26))
		bar(g, x, 72, 15, 15, 0, 8)
	end
	for _, x in { 24, 176 } do
		for _, up in { 1, -1 } do
			local y = 57 - up * 20
			bar(g, x - 6, y, 20, 5, -45 * up, 2)
			bar(g, x + 6, y, 20, 5, 45 * up, 2)
		end
	end
	return bar(g, 100, 105, 60, 7, 0, 3, Color3.fromRGB(64, 58, 50))
end

local function idOf(car: Model): string
	local id = car:GetAttribute("CarId")
	return if type(id) == "string" then Cars.modelOf(id) else ""
end

function HopKey.clear()
	if key then
		key.part:Destroy()
		key = nil
	end
end

-- car = the one you sit in and look out of (nil: none); called a few times a second by client/CabinLife
function HopKey.show(car: Model?)
	if key and (key.car ~= car or not key.part.Parent) then
		HopKey.clear()
	end
	local row = if car then HopData.Cars[idOf(car)] else nil
	local mount = if car then car:GetAttribute("SteerMount") else nil
	local root = if car then car.PrimaryPart else nil
	if not (car and row and root and typeof(mount) == "CFrame") then
		return
	end
	if not key then
		local n = row.face.Unit
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color, p.Material = "HopKey", SIZE, Color3.fromRGB(26, 27, 30), Enum.Material.SmoothPlastic
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = false, false, false, false, true
		local at = mount.Position + row.at + n * 0.012 -- (half of it stands out of the dash: 9 mm)
		local rest = CFrame.lookAt(at, at - n, (Vector3.yAxis - n * n.Y).Unit)
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1, weld.C0 = root, p, rest
		weld.Parent = p
		p.CFrame = root.CFrame * rest
		p.Parent = car
		key = { car = car, part = p, rest = rest, lamp = face(p), weld = weld }
		if not hinted then
			hinted = true
			task.delay(4, function()
				if key and key.car == car then
					UI.toast(Strings.get("hop.hint"))
				end
			end)
		end
	end
	local k = key :: Key
	k.lamp.BackgroundColor3 = if car:GetAttribute("Hop") then AMBER else Color3.fromRGB(64, 58, 50)
end

-- does this line of sight meet the key? (a box a little bigger than it: a thumb is not a needle)
function HopKey.hit(from: Vector3, dir: Vector3): boolean
	local k = key
	local root = if k then k.car.PrimaryPart else nil
	if not k or not root then
		return false
	end
	local cf = root.CFrame * k.rest
	local o, d = cf:PointToObjectSpace(from), cf:VectorToObjectSpace(dir.Unit)
	if d.Z > -0.05 then
		return false -- (from behind or along it)
	end
	local t = -o.Z / d.Z
	local p = o + d * t
	local more = if UI.isTouch then 0.14 else 0.05
	return t > 0 and t < 9 and math.abs(p.X) < SIZE.X / 2 + more and math.abs(p.Y) < SIZE.Y / 2 + more
end

function HopKey.press(): boolean
	local car = if key then key.car else nil
	local root = if car then car.PrimaryPart else nil
	if not car or not root or os.clock() - pressedAt < HopData.Gap then
		return false
	end
	pressedAt = os.clock()
	local k = key :: Key
	k.weld.C0 = k.rest * CFrame.new(0, 0, -0.01)
	TweenService:Create(k.weld, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { C0 = k.rest }):Play()
	Audio.play("HopKey", 0.5, 0.95 + math.random() * 0.1)
	if not car:GetAttribute("Hop") and root.AssemblyLinearVelocity.Magnitude >= HopData.Still then
		UI.toast(Strings.get("hop.stop"))
		return false
	end
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = if remotes then remotes:FindFirstChild("CarHop") else nil
	if remote and remote:IsA("RemoteEvent") then
		remote:FireServer()
	end
	return true
end

-- one bouncing car's sounds: the valves open, air at every lift, the air goes out at the end
local function sing(car: Model)
	local root = car.PrimaryPart
	local camera = workspace.CurrentCamera
	if not root or (root.Position - camera.CFrame.Position).Magnitude > 140 then
		return
	end
	local function air(name: string, volume: number)
		Audio.play(name, volume, 0.92 + math.random() * 0.16, root)
	end
	air("HopStart", 0.7)
	task.spawn(function()
		while car.Parent and car:GetAttribute("Hop") do
			task.wait(1 / HopData.Rate)
			if car:GetAttribute("Hop") then
				air("HopAir", 0.45)
			end
		end
		if car.Parent then
			air("HopEnd", 0.6)
		end
	end)
end

-- another player's car: how far this wheel hangs below its place, so that it stays on the ground. nil = no bounce
local rests: { [Model]: { cf: CFrame, off: number? } } = setmetatable({}, { __mode = "k" }) :: any
function HopKey.others(car: Model, root: BasePart): ((Vector3) -> number)?
	local r = rests[car]
	if car:GetAttribute("Hop") then
		r = r or { cf = root.CFrame }
		r.off = nil
		rests[car] = r
	elseif r then
		r.off = r.off or os.clock()
		if os.clock() - (r.off :: number) > 1.2 or root.AssemblyLinearVelocity.Magnitude > HopData.Still * 1.5 then
			rests[car] = nil
			return nil
		end
	else
		return nil
	end
	local was, now = (r :: any).cf :: CFrame, root.CFrame
	return function(at: Vector3): number
		return math.clamp((was * at - now * at).Y, -0.3, 0.3)
	end
end

function HopKey.init()
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not key or UI.modalOpen then
			return
		end
		local kind = input.UserInputType
		if input.KeyCode == HopData.Key then
			HopKey.press()
		elseif kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			local ray = workspace.CurrentCamera:ScreenPointToRay(input.Position.X, input.Position.Y)
			if HopKey.hit(ray.Origin, ray.Direction) then
				HopKey.press()
			end
		end
	end)
	local cars = workspace:WaitForChild("PlayerCars", 60)
	if not cars then
		return
	end
	local function watch(car: Instance)
		if car:IsA("Model") then
			car:GetAttributeChangedSignal("Hop"):Connect(function()
				if car:GetAttribute("Hop") then
					sing(car)
				end
			end)
		end
	end
	cars.ChildAdded:Connect(watch)
	for _, car in cars:GetChildren() do
		watch(car)
	end
end

return HopKey
