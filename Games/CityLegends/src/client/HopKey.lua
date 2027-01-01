--!strict
--[[
	HopKey (1 Jan 2027): the bounce key in the cabin of the big Tri-Stars (shared/HopData): a black glass key in a
	chrome frame, a car between two arrows on it, and a lamp line that burns while it bounces. Press the button itself (click or tap it); the driver's hand does it. Also: the sound of every bouncing car near you, and the
	other players' wheels, which stay on the ground while their car goes up and down.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AssetService = game:GetService("AssetService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local HopData = require(Shared:WaitForChild("HopData"))
local Strings = require(Shared:WaitForChild("Strings"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local UI = require(script.Parent:WaitForChild("UI"))

local HopKey = {}
local SIZE = Vector3.new(0.24, 0.15, 0.03) -- studs: what a thumb can hit, 8 by 5 cm (the button you see is a little smaller)
local AMBER, DARK = Color3.fromRGB(255, 176, 64), Color3.fromRGB(66, 50, 30) -- the lamp line: on, off
local TRAVEL = 0.004 -- studs: the key goes in a good millimetre
local GLOW = { day = 0.1, night = 0.35, over = 1.6 } -- how strong the picture on the key shines

-- the button's meshes (build/swarm35/hopbutton/glb): mid = studs from the middle of the frame's top, size in studs.
-- The pictures (colour, roughness, metalness, glow) sit in ReplicatedStorage.HopButtonLook, a SurfaceAppearance made in Edit:
-- a running game may not set those maps itself. PICTURE is what shows if it is missing.
type Piece = { mesh: string, mid: Vector3, size: Vector3 }
local PICTURE = "130904734732555"
local ART: { [string]: { bezel: Piece, cap: Piece, lamp: Piece } } = {
	bentz_s680 = {
		bezel = { mesh = "113934345271787", mid = Vector3.new(-0.0002, -0.001, -0.0201), size = Vector3.new(0.1383, 0.17, 0.0402) },
		cap = { mesh = "103211717187909", mid = Vector3.new(0, 0.0093, -0.0109), size = Vector3.new(0.1068, 0.1176, 0.0093) },
		lamp = { mesh = "128910701702922", mid = Vector3.new(0, -0.0615, -0.0087), size = Vector3.new(0.078, 0.0102, 0.0138) },
	},
	bentz_gls = {
		bezel = { mesh = "131634696710517", mid = Vector3.new(0, 0, -0.0059), size = Vector3.new(0.2282, 0.0615, 0.0213) },
		cap = { mesh = "95281699845725", mid = Vector3.new(-0.0093, 0, -0.0109), size = Vector3.new(0.1842, 0.0363, 0.0093) },
		lamp = { mesh = "103222724062335", mid = Vector3.new(0.0936, 0, -0.0087), size = Vector3.new(0.009, 0.0285, 0.0138) },
	},
}

type Key = { car: Model, part: Part, rest: CFrame, lamp: BasePart?, cap: Weld?, capRest: CFrame, look: SurfaceAppearance? }
local key: Key? = nil
local pressedAt = -9
local hinted = false

local function uri(id: string): string
	return if tonumber(id) then "rbxassetid://" .. id else id
end

-- the three meshes of this car's button, loaded once and kept (nil: not there, asked again next time you sit in)
local made: { [string]: { [string]: MeshPart } } = {}
local function pieces(id: string): { [string]: MeshPart }?
	if made[id] then
		return made[id]
	end
	local out: { [string]: MeshPart } = {}
	local look = ReplicatedStorage:FindFirstChild("HopButtonLook")
	for name, a in ART[id] :: any do
		local ok, m = pcall(function()
			return AssetService:CreateMeshPartAsync(Content.fromUri(uri(a.mesh)), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise })
		end)
		if not ok or not m then
			warn("HopKey: no mesh for", id, name)
			return nil
		end
		m.Name, m.Size = "Hop_" .. name, a.size
		m.CanCollide, m.CanQuery, m.CanTouch, m.CastShadow, m.Massless, m.Anchored = false, false, false, false, true, false
		m.Color, m.Material = Color3.new(1, 1, 1), Enum.Material.SmoothPlastic
		if name ~= "lamp" then
			if look and look:IsA("SurfaceAppearance") then
				look:Clone().Parent = m
			else
				m.TextureID = uri(PICTURE)
			end
		end
		out[name] = m
	end
	made[id] = out
	return out
end

-- puts the meshes on the key: frame and lamp stay, the cap has its own weld (it goes in)
local function dress(k: Key, id: string)
	local kit = pieces(id)
	if not kit or key ~= k or not k.part.Parent then
		return
	end
	for name, a in ART[id] :: any do
		local m = kit[name]:Clone()
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1, weld.C0 = k.part, m, CFrame.new(a.mid) * CFrame.Angles(0, math.pi, 0) -- (the meshes look the other way)
		weld.Parent = m
		m.CFrame = k.part.CFrame * weld.C0
		m.Parent = k.part
		if name == "lamp" then
			k.lamp = m
		elseif name == "cap" then
			k.cap, k.capRest, k.look = weld, weld.C0, m:FindFirstChildOfClass("SurfaceAppearance")
		end
	end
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
		-- (this part is only the place and what a thumb hits; the button you see hangs on it)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Transparency = "HopKey", SIZE, 1
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = false, false, false, false, true
		local at = mount.Position + row.at
		local rest = CFrame.lookAt(at, at - n, (Vector3.yAxis - n * n.Y).Unit)
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1, weld.C0 = root, p, rest
		weld.Parent = p
		p.CFrame = root.CFrame * rest
		p.Parent = car
		local new: Key = { car = car, part = p, rest = rest, lamp = nil, cap = nil, capRest = CFrame.identity, look = nil }
		key = new
		task.spawn(dress, new, idOf(car))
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
	local lamp = k.lamp
	if lamp then
		local on = car:GetAttribute("Hop") ~= nil
		lamp.Color, lamp.Material = if on then AMBER else DARK, if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
	local over = false -- (under the mouse the button's picture lights up: you can press it)
	if not UI.isTouch then
		local m = UserInputService:GetMouseLocation()
		local ray = workspace.CurrentCamera:ViewportPointToRay(m.X, m.Y)
		over = HopKey.hit(ray.Origin, ray.Direction)
	end
	local look = k.look
	if look then
		local night = Lighting.ClockTime < 6.3 or Lighting.ClockTime > 17.9
		look.EmissiveStrength = if over then GLOW.over elseif night then GLOW.night else GLOW.day
	end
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

-- fromSeat = the driver pressed the button on the dash: his hand goes there first
function HopKey.press(fromSeat: boolean?): boolean
	local car = if key then key.car else nil
	local root = if car then car.PrimaryPart else nil
	if not car or not root or os.clock() - pressedAt < HopData.Gap then
		return false
	end
	pressedAt = os.clock()
	local k = key :: Key
	if fromSeat then
		HopData.hand = { at = k.rest.Position, t0 = os.clock() }
		task.wait(HopData.Touch)
		if key ~= k or not k.part.Parent then
			return false
		end
	end
	local cap = k.cap
	if cap then
		cap.C0 = k.capRest * CFrame.new(0, 0, TRAVEL)
		TweenService:Create(cap, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { C0 = k.capRest }):Play()
	end
	Audio.play("HopKey", 0.5, 0.95 + math.random() * 0.1)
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
		local loud = 0.45
		while car.Parent and car:GetAttribute("Hop") do
			task.wait(1 / HopData.Rate)
			local near = car.PrimaryPart and (root.Position - camera.CFrame.Position).Magnitude < 140
			if near and car:GetAttribute("Hop") then
				air("HopAir", loud)
			end
			loud = math.max(0.16, loud - 0.03) -- (on a long drive it is only a soft breath)
		end
		if car.Parent then
			air("HopEnd", 0.6)
		end
	end)
end

-- another player's car: how far this wheel hangs below its place, so that it stays on the ground. nil = no bounce.
-- He may be driving, uphill too. How high and how fast it bounces is known (HopData.wave); only the beat is listened for, in the way
-- the body goes up and down (tools/moves/hop_wheels.py: 2 cm off at worst, 4 to 5 for a moment where a very steep hill begins)
type Ride = { t: number, y: number, mean: number, c: number, s: number, k: number }
local rides: { [Model]: Ride } = setmetatable({}, { __mode = "k" }) :: any
local OMEGA = HopData.Rate * 2 * math.pi
function HopKey.others(car: Model, root: BasePart): ((Vector3) -> number)?
	local now, y = os.clock(), root.Position.Y
	local on = car:GetAttribute("Hop") ~= nil
	local r = rides[car]
	if not r or now - r.t > 0.5 then
		if not on then
			rides[car] = nil
			return nil
		end
		r = { t = now, y = y, mean = 0, c = 0, s = 0, k = 0 }
		rides[car] = r
	end
	local q = r :: Ride
	local dt = now - q.t
	if dt > 0 then
		local v = (y - q.y) / dt
		q.mean += (v - q.mean) * (1 - math.exp(-dt / 0.4)) -- (the hill)
		v = math.clamp(v - q.mean, -2, 2)
		local mid, a = OMEGA * (now - dt / 2), 1 - math.exp(-dt)
		q.c += (v * math.cos(mid) - q.c) * a
		q.s += (v * math.sin(mid) - q.s) * a
		q.k += ((if on then 1 else 0) - q.k) * (1 - math.exp(-dt * 5))
		q.t, q.y = now, y
	end
	if not on and q.k < 0.02 then
		rides[car] = nil
		return nil
	end
	local lift, _, tilt = HopData.wave(now + math.atan2(-q.s, q.c) / OMEGA)
	local k = q.k
	return function(at: Vector3): number
		return (at.Z * tilt - lift) * k
	end
end

function HopKey.init()
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not key or UI.modalOpen then
			return
		end
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			local ray = workspace.CurrentCamera:ScreenPointToRay(input.Position.X, input.Position.Y)
			if HopKey.hit(ray.Origin, ray.Direction) then
				HopKey.press(true)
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
