--!strict
--[[
	CarRadio (server, 1 Jan 2027, owner: "the car radio music should play from the car ... shouldnt stop until the player
	stops the radio, even when the driver exits the car"): the station is the car's own, its attribute Radio (0 = off).
	The driver, a passenger, or the owner beside it changes it. Every client plays it from the car (client/CarRadio).
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RadioData = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RadioData"))
local CarRadio = {}
local GAP = 0.2 -- seconds between two presses
local askedAt: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any

local function carOf(cars: Instance, player: Player): Instance?
	local human = if player.Character then player.Character:FindFirstChildOfClass("Humanoid") else nil
	local seat = if human then human.SeatPart else nil
	if seat and string.match(seat.Name, "^RideSeat") and seat.Parent and seat.Parent.Parent == cars then
		return seat.Parent
	end
	local own = cars:FindFirstChild(player.Name)
	return if own and own:GetAttribute("Owner") == player.UserId then own else nil
end

function CarRadio.ask(cars: Instance, player: Player, station: any): boolean
	local now = os.clock()
	if type(station) ~= "number" or station % 1 ~= 0 or station < 0 or station > #RadioData.Stations or now - (askedAt[player] or -9) < GAP then
		return false
	end
	askedAt[player] = now
	player:SetAttribute("Radio", station) -- (your next car starts on it)
	local car = carOf(cars, player)
	if car then
		car:SetAttribute("Radio", station)
	end
	return car ~= nil
end

function CarRadio.init(ctx: any)
	local cars: Instance = ctx.playerCars
	local remote: RemoteEvent = ctx.remote("RemoteEvent", "CarRadio")
	remote.OnServerEvent:Connect(function(player, station)
		CarRadio.ask(cars, player, station)
	end)
	local function new(car: Instance)
		local owner = game:GetService("Players"):FindFirstChild(car.Name)
		if car:GetAttribute("Radio") == nil and owner then
			car:SetAttribute("Radio", owner:GetAttribute("Radio") or 1)
		end
	end
	for _, c in cars:GetChildren() do
		new(c)
	end
	cars.ChildAdded:Connect(new)
end

return CarRadio
