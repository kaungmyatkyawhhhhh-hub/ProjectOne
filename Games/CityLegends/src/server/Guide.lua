--[[
	Guide (server; owner approved 24 Nov 2026: "the first 5 minutes for new players"; vault
	"City Legends/2026-11-24 First 5 minutes for new players.md")
	A new player's playable first drive (25 Dec; vault "City Legends/2026-12-25 First minute - playable tutorial.md"):
	1 pick a language and a car (the menu) -> 2 in the car -> 3 GAS: the first parcel is on its way -> 4 delivered: the
	next goal -> DONE. The drive itself is the client's (client/Guide.lua, shared/FirstDrive.lua); this only keeps the
	step, saves it and counts it.
	  * Saved as profile.Activities.guide = step (DONE when finished or skipped). Only a save that is
	    still unclaimed when it loads starts it: old saves never see it.
	  * Player attribute "Guide" = the step while it runs: Activities gives the first parcel
	    (FirstDrive's drop); Offers and OffersClient show no shop card / pass link while it runs (Playbook:
	    no shop offers in the tutorial).
	  * Remote GuideCall: "step"(n) moves forward only, "skip".
	  * The first-minutes funnel is Track's (24 Dec): it follows what a player does, not these steps, so
	    somebody who skips the guide still counts. Here only: the event GuideSkipped (field: the step).
	Studio hook: server player attribute TestGuide = true starts the guide again from step 1.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local Track = require(script.Parent:WaitForChild("Track")) :: any

local Guide = {}

local DONE = 99

local function profileOf(player: Player): any
	local profile = PlayerData.get(player) :: any
	if profile and profile.Loaded and type(profile.Activities) == "table" then
		return profile
	end
	return nil
end

local held: { [Player]: boolean } = {} -- (27 Dec) the drive waits: he picked the prison or the police (server/Round.lua)
local function set(player: Player, profile: any, step: number)
	profile.Activities.guide = step
	player:SetAttribute("Guide", if step < DONE and not held[player] then step else nil)
end
-- true: nobody is asked to drive anywhere, the saved step stays; false: on from there
function Guide.hold(player: Player, on: boolean)
	held[player] = on or nil
	local profile = profileOf(player)
	local cur = profile and tonumber(profile.Activities.guide)
	if cur then
		set(player, profile, cur)
	end
end

local handlers: { [string]: (Player, any, any) -> any } = {}

handlers.step = function(player, profile, n)
	local cur = tonumber(profile.Activities.guide) or DONE -- (not set yet: the join hasn't read the save)
	if type(n) ~= "number" or n ~= n or cur >= DONE or n <= cur then
		return { step = cur }
	end
	n = math.clamp(math.floor(n), cur + 1, DONE)
	set(player, profile, n)
	return { step = n }
end

handlers.skip = function(player, profile)
	local cur = tonumber(profile.Activities.guide) or DONE -- (not set yet: the join hasn't read the save)
	if cur < DONE then
		Track.event(player, "GuideSkipped", 1, "Step " .. cur, nil, Track.VERSION)
		set(player, profile, DONE)
	end
	return { step = DONE }
end

function Guide.init(ctx: any)
	local call: RemoteFunction = ctx.remote("RemoteFunction", "GuideCall")
	local lastCall: { [Player]: number } = {}
	-- delivered = a delivery that paid (Activities notes "jobs"; a late one doesn't): the next goal
	local note = ctx.note
	ctx.note = function(player: Player, what: string, n: number, ...)
		note(player, what, n, ...)
		local profile = if what == "jobs" then profileOf(player) else nil
		if profile and (tonumber(profile.Activities.guide) or DONE) < 4 then
			set(player, profile, 4)
		end
	end
	call.OnServerInvoke = function(player: Player, what: any, arg: any)
		local h = if type(what) == "string" then handlers[what] else nil
		local profile = profileOf(player)
		if not (h and profile) or os.clock() - (lastCall[player] or 0) < 0.2 then
			return nil
		end
		lastCall[player] = os.clock()
		return h(player, profile, arg)
	end
	local function join(player: Player)
		task.spawn(function()
			local deadline = os.clock() + 60
			local profile = profileOf(player)
			while player.Parent and os.clock() < deadline and not profile do
				task.wait(0.5)
				profile = profileOf(player)
			end
			if not profile then
				return
			end
			local g = profile.Activities.guide
			if type(g) ~= "number" then
				-- (only a brand-new save starts it: an unclaimed first car)
				g = if profile.Claimed == false then 1 else DONE
			end
			set(player, profile, g)
		end)
		if RunService:IsStudio() then
			player:GetAttributeChangedSignal("TestGuide"):Connect(function()
				local profile = profileOf(player)
				if player:GetAttribute("TestGuide") == true and profile then
					player:SetAttribute("TestGuide", nil)
					set(player, profile, 1)
				end
			end)
		end
	end
	Players.PlayerAdded:Connect(join)
	for _, p in Players:GetPlayers() do
		join(p)
	end
	Players.PlayerRemoving:Connect(function(player)
		lastCall[player] = nil
		held[player] = nil
	end)
end

return Guide
