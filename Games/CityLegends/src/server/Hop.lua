--!strict
--[[
	Hop (1 Jan 2027): the bounce key of the big Tri-Stars (shared/HopData). Anybody sitting in the car may ask (CarHop);
	here it is checked and put on the car as the attribute Hop, so every player sees and hears it. Nothing is moved here:
	no force, no height, only yes or no.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local HopData = require(Shared:WaitForChild("HopData"))

local Hop = {}
local ctx: any
local askedAt: { [Player]: number } = {}
local changedAt: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any

-- the car this player sits in: a passenger seat, or his own car while he drives (a driver has no character)
local function carOf(player: Player): Model?
	local character = player.Character
	if character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local seat = if humanoid then humanoid.SeatPart else nil
		local car = if seat and seat.Name:match("^RideSeat") then seat.Parent else nil
		return if car and car:IsA("Model") and car.Parent == ctx.playerCars then car else nil
	end
	local car = ctx.playerCars:FindFirstChild(player.Name)
	return if car and car:IsA("Model") and car:GetAttribute("Owner") == player.UserId then car else nil
end

local function still(car: Model): boolean
	local root = car.PrimaryPart
	return car.Parent == ctx.playerCars and root ~= nil and not root.Anchored and not car:GetAttribute("Parked")
		and root.CFrame.UpVector.Y > 0.9 and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude < HopData.Still
end

function Hop.ask(player: Player): boolean
	local now = os.clock()
	if now - (askedAt[player] or -9) < HopData.Gap then
		return false
	end
	askedAt[player] = now
	local car = carOf(player)
	local id = if car then car:GetAttribute("CarId") else nil
	if not car or type(id) ~= "string" or not HopData.Cars[Cars.modelOf(id)] or now - (changedAt[car] or -9) < HopData.Gap then
		return false
	end
	if car:GetAttribute("Hop") then
		changedAt[car] = now
		car:SetAttribute("Hop", nil)
		return true
	end
	if not still(car) then
		return false
	end
	changedAt[car] = now
	local t0 = workspace:GetServerTimeNow()
	car:SetAttribute("Hop", t0)
	task.spawn(function()
		local stop = now + HopData.Seconds
		while car:GetAttribute("Hop") == t0 and os.clock() < stop and still(car) do
			task.wait(0.25)
		end
		if car:GetAttribute("Hop") == t0 then
			car:SetAttribute("Hop", nil)
		end
	end)
	return true
end

function Hop.init(c: any)
	ctx = c
	local remote: RemoteEvent = ctx.remote("RemoteEvent", "CarHop")
	remote.OnServerEvent:Connect(Hop.ask)
	Players.PlayerRemoving:Connect(function(player)
		askedAt[player] = nil
	end)
end

return Hop
