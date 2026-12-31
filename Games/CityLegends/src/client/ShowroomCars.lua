--!strict
--[[
	ShowroomCars (client, 1 Jan 2027): the cars in the showrooms (shared/Showrooms). Only the nearest showroom's cars exist, only
	on this player's machine: nothing in the saved place, nothing over the network. Every one can be bought: E at the car opens
	the dealer's screen at it. (No button in the car: it would take the place of GET OUT.)
	  ShowroomCars.init(openDealer)
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local CarBuilder = require(Shared:WaitForChild("CarBuilder"))
local Config = require(Shared:WaitForChild("Config"))
local Showrooms = require(Shared:WaitForChild("Showrooms"))
local CarSkin = require(script.Parent:WaitForChild("CarSkin"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))

local ShowroomCars = {}

local SHOW, HIDE = 330, 420 -- studs from the camera to the hall
local LOW_CARS = 3 -- on phones: this many

local open: ((string?) -> ()) -- the dealer's screen
local folder: Folder? = nil
local shown: Showrooms.Room? = nil

local function commas(n: number): string
	local s = tostring(math.floor(n))
	local k
	repeat
		s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1,%2")
	until k == 0
	return s
end

local function car(parent: Instance, id: string, at: CFrame, nr: number)
	local spec = Cars.ById[id]
	if not spec then
		return
	end
	local model = CarBuilder.build(spec, { interior = false, anchored = true, simpleWheels = true, lite = true })
	local h = (model:GetAttribute("Height") :: number?) or 4
	model:PivotTo(at * CFrame.new(0, h / 2 + 0.15, 0))
	CarSkin.apply(model, true, true)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
		elseif d:IsA("Light") then
			d:Destroy()
		end
	end
	-- one plain block to bump into, and the E at it
	local body = Instance.new("Part")
	body.Name = "Body"
	body.Anchored = true
	body.Transparency = 1
	body.CanQuery = false
	body.Size = Vector3.new((model:GetAttribute("Width") :: number?) or 6, h * 0.8, (model:GetAttribute("Length") :: number?) or 14)
	body.CFrame = at * CFrame.new(0, h * 0.45, 0)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ShowroomCar"
	prompt.ActionText = "View cars"
	prompt.ObjectText = spec.Name .. "  $" .. commas(spec.Price)
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function()
		open(id)
	end)
	prompt.Parent = body
	body.Parent = model
	model.Name = "ShowroomCar"
	model:SetAttribute("Row", nr)
	model.Parent = parent
end

local function clear()
	if folder then
		folder:Destroy()
		folder = nil
	end
	shown = nil
end

local function fill(room: Showrooms.Room)
	clear()
	shown = room
	local f = Instance.new("Folder")
	f.Name = "ShowroomCars"
	f.Parent = workspace
	folder = f
	task.spawn(function()
		for i, at in Showrooms.slots(room) do
			if folder ~= f or (LowEnd.on and i > LOW_CARS) then
				return
			end
			local ok, err = pcall(car, f, room.cars[i], at, i)
			if not ok then
				warn("[CityLegends] showroom car " .. room.cars[i] .. " failed:", err)
			end
			task.wait(0.15) -- (one at a time: no hitch as you drive up)
		end
	end)
end

local function distance(room: Showrooms.Room, p: Vector3): number
	local q = room.at:PointToObjectSpace(p)
	return Vector2.new(math.max(math.abs(q.X) - room.size.X / 2, 0), math.max(math.abs(q.Z) - room.size.Y / 2, 0)).Magnitude
end

function ShowroomCars.init(openDealer: (string?) -> ())
	open = openDealer
	if Config.activeMap() ~= "Yangon" then
		return
	end
	task.spawn(function()
		while true do
			task.wait(0.5)
			local at = workspace.CurrentCamera.CFrame.Position
			local best: Showrooms.Room?, bestD = nil, SHOW
			for _, room in Showrooms.List do
				local d = distance(room, at)
				if d < bestD then
					best, bestD = room, d
				end
			end
			if best and best ~= shown then
				fill(best)
			elseif not best and shown and distance(shown, at) > HIDE then
				clear()
			end
			-- a device that drops to Low while it stands there keeps the three at the door
			if LowEnd.on and folder then
				for _, m in folder:GetChildren() do
					if (m:GetAttribute("Row") or 0) > LOW_CARS then
						m:Destroy()
					end
				end
			end
		end
	end)
end

return ShowroomCars
