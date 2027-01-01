--[[
	Heat (server, 1 Jan 2027): what follows a robbery, for one player alone and for many (rules and numbers: shared/HeatData; screen:
	client/HeatClient).
	  street cameras  each player's game puts them on the road ahead of him and says how he came through ("red" or "clean"). Nothing is
	                  paid for either: clean only takes seconds off the clock (never with a police player near, at most one answer in
	                  HeatData.Between s). A cheater who never says "red" misses the fun and wins nothing
	  bounty          player attribute Bounty. Rob.payout puts a share on it when a bag comes in with stars, an arrest by a police
	                  player pays it out (server/Crime: under the same once-an-hour rule as the star pay)
	  signs           workspace attribute Live_<id> = server time until which a place is BEING ROBBED
	Remotes: HeatCall ("red" | "clean"), HeatPush { kind = "red" | "clean" | "bounty" | "bountyGone" }.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local D = require(Shared:WaitForChild("HeatData"))
local Rob = require(script.Parent:WaitForChild("Rob"))

local Heat = {}

local ctx: any
local Police: any
local push: RemoteEvent
local crime: RemoteEvent
local last: { [Player]: number } = {}
local told: { [Player]: number } = {}

local function now(): number
	return workspace:GetServerTimeNow()
end

local function answer(player: Player, how: any)
	if how ~= "red" and how ~= "clean" then
		return
	end
	local stars = Police.getWanted(player)
	local car = ctx.getCar(player)
	local root = car and car.PrimaryPart
	if stars <= 0 or not root or player.Character or player:GetAttribute("Officer") or player:GetAttribute("Lockup") or now() - (last[player] or 0) < D.Between then
		return
	end
	last[player] = now()
	if how == "clean" then
		if not player:GetAttribute("CopNear") then
			Police.cool(player, D.Cool[D.stars(stars)])
			push:FireClient(player, { kind = "clean" })
		end
		return
	end
	local bag = (player:GetAttribute("Loot") :: number?) or 0
	Rob.shake(player, D.Cost, "late")
	Police.setWanted(player, math.min(5, stars + 1), "eye")
	push:FireClient(player, { kind = "red", lost = bag - ((player:GetAttribute("Loot") :: number?) or 0) })
	if now() - (told[player] or 0) > D.Tell then
		told[player] = now()
		for _, o in Players:GetPlayers() do
			if o:GetAttribute("Officer") then
				crime:FireClient(o, { kind = "seen", name = player.DisplayName, pos = root.Position })
			end
		end
	end
end

-- a bag came in with stars on him: cash = what it paid after every limit
function Heat.paid(player: Player, cash: number)
	if not Rob.on("Heat") or Police.getWanted(player) <= 0 then
		return
	end
	local was = (player:GetAttribute("Bounty") :: number?) or 0
	local is = math.min(D.BountyMost, was + math.floor(cash * D.BountyShare))
	if is > was then
		player:SetAttribute("Bounty", is)
		push:FireClient(player, { kind = "bounty", bounty = is })
	end
end

-- caught by police players: what was on his head, and it is off
function Heat.caught(player: Player): number
	local b = (player:GetAttribute("Bounty") :: number?) or 0
	player:SetAttribute("Bounty", nil)
	return b
end

function Heat.live(id: string)
	workspace:SetAttribute("Live_" .. id, now() + D.Live)
end

function Heat.init(c: any, police: any, crimeEvent: RemoteEvent)
	ctx, Police, crime = c, police, crimeEvent
	push = ctx.remote("RemoteEvent", "HeatPush")
	local call: RemoteEvent = ctx.remote("RemoteEvent", "HeatCall")
	if not Rob.on("Heat") then
		return
	end
	call.OnServerEvent:Connect(answer)
	Rob.onPaid = Heat.paid
	Players.PlayerRemoving:Connect(function(player)
		last[player], told[player] = nil, nil
	end)
end

return Heat
