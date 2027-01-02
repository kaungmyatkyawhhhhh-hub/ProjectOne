--!strict
--[[
	Crew (server, 2 Jan 2027): the radio of a department (shared/CrewData). A player at work says one of four fixed words; everybody in
	the same department of this server hears it (client/CrewClient). Nothing typed goes through here, so nothing needs a filter.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Data = require(Shared:WaitForChild("CrewData"))

local Crew = {}
local saidAt: { [Player]: number } = {}

-- may he say this now? (the sums alone: tools/jobs/test_crew.lua)
function Crew.may(player: Player, id: any, now: number): boolean
	if type(id) ~= "string" or not table.find(Data.Talk, id) or not player:GetAttribute("Dept") then
		return false
	end
	if now - (saidAt[player] or -math.huge) < Data.Gap then
		return false
	end
	saidAt[player] = now
	return true
end

function Crew.init(ctx: any)
	if not Config.Jobs.Crew then
		return
	end
	local radio: RemoteEvent = ctx.remote("RemoteEvent", "CrewRadio")
	radio.OnServerEvent:Connect(function(player: Player, id: any)
		if not Crew.may(player, id, os.clock()) then
			return
		end
		local dept = player:GetAttribute("Dept")
		local at: Vector3? = nil
		if Data.Place[id] then
			local car = ctx.getCar(player)
			local root = (car and car.PrimaryPart) or (player.Character and player.Character:FindFirstChild("HumanoidRootPart"))
			at = if root then (root :: BasePart).Position else nil
		end
		for _, p in Players:GetPlayers() do
			if p:GetAttribute("Dept") == dept then
				radio:FireClient(p, { id = id, who = player.DisplayName, sign = player:GetAttribute("Callsign"), user = player.UserId, at = at })
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		saidAt[player] = nil
	end)
end

return Crew
