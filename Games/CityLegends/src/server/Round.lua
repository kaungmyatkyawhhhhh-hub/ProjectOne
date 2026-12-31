--[[
	Round (server, 27 Dec 2026; owner: "i want the game to be like jailbreak, not just a car driving game"): the start of a
	visit is a side, and there is always a next thing to do. Second by second: vault "City Legends/2026-12-27 Start of the
	round - flow.md". Off switch: Config.SideStart (false = the start from before). What you see: client/SidePage (the
	choice), client/RoundClient (the car pick outside, the next goal).
	  * the very first visit has no choice: RoundCall("first") = a cell, one easy way out (Jail.lock(player, "start")), and his
	    first car waits outside. Three judges who didn't know whose idea was whose all put this first: a start in a car had
	    bored the owner's friends, and alone almost nobody would ever see the prison. Off switch: Config.FirstCell
	  * RoundCall(side) -> { ok, message?, go = "cell" | "car" | "drive" }: "police" = the City Police job from its base (Jobs.start),
	    "drive" = CIVILIAN, the old start. From the start screen or in the game
	  * nobody picks "criminal" (owner, 27 Dec: "they can be civilian or police. criminal is later when civilians or police do
	    something bad"). What somebody is NOW is his team (the player list, the map's dots): a robbery or a stolen car = a
	    criminal (a police player loses the job: Police.mayRob), caught = a prisoner (by the police, or by a robbed building's
	    shutter: Rob), out of the prison = a civilian again: at once, or when police players are on, after a minute of being
	    looked for (Jail, PrisonData.BreakoutStars)
	  * (1 Jan 2027, owner: "after i completed a robbery, i became a civilian. when i should still be a criminal") attribute
	    Criminal: a crime makes you one (Police.setWanted) and you stay one when the stars are gone and after a breakout, until
	    your time in the prison is served or paid, or you pick a side again. Only the stars let the police arrest you
	  * Jail calls Jail.onOut(player, way) when somebody is out; without that call a gone "Lockup" says the same
	  * a new player picks his first car when he needs one, not before the cell: until then spawnFor asks ctx.holdCar and
	    brings none (attribute PickCar: the client shows the pick; ClaimStarter takes it off)
	  * the first drive (server/Guide) is held meanwhile, not thrown away: CIVILIAN on the start screen starts it
	Player attributes: Side = the side picked, RoundNew = a new player before his first pay (no shop cards), PickCar.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local Track = require(script.Parent:WaitForChild("Track")) :: any
local Guide = require(script.Parent:WaitForChild("Guide")) :: any
local Jobs = require(script.Parent:WaitForChild("Jobs")) :: any
local Jail = require(script.Parent:WaitForChild("Jail")) :: any
local Rob = require(script.Parent:WaitForChild("Rob")) :: any

local Round = {}

local CAR_AFTER = 8 -- s outside without a car: your own one comes
local WORD = { first = "First cell", police = "Police", drive = "Civilian" }
local PAID = { heists = true, jobs = true, jobtasks = true } -- (Goals.note) the first pay: no longer new

-- step = the last step of the funnel "Round" (server/Track.lua)
type State = { side: string?, step: number, inside: boolean, lastCall: number }
local states: { [Player]: State } = {}
local ctx: any
local teams: { [string]: Team } = {}

local function stateOf(player: Player): State
	local st = states[player]
	if not st then
		st = { step = 0, inside = false, lastCall = -1 }
		states[player] = st
	end
	return st
end

local function step(player: Player, n: number)
	local st = states[player]
	if st and st.side == "first" and n > st.step then
		st.step = n
		Track.step(player, "Round", "", n)
	end
end

local function number(player: Player, name: string): number
	return (player:GetAttribute(name) :: number?) or 0
end

---------------------------------------------------------------------
-- What everybody is now
---------------------------------------------------------------------
local function setTeam(player: Player)
	player.Neutral = false
	player.Team = if player:GetAttribute("Officer") then teams.Police
		elseif player:GetAttribute("Lockup") then teams.Prisoners
		elseif number(player, "Wanted") > 0 or player:GetAttribute("Criminal") then teams.Criminals
		else teams.Civilians
end

---------------------------------------------------------------------
-- The choice
---------------------------------------------------------------------
-- why he can't change side now (nil: he can)
local function refusal(player: Player): string?
	if player:GetAttribute("Lockup") then
		return "You're in the lockup"
	elseif number(player, "Wanted") > 0 or player:GetAttribute("Loot") then
		return "Not while the police want you"
	elseif ctx.isBusy(player) or ctx.onCarJob(player) then
		return "Finish your race or job first"
	end
	return nil
end

local pick: { [string]: (Player, boolean) -> { [string]: any } } = {}

pick.first = function(player)
	Guide.hold(player, true)
	task.spawn(Jail.lock, player, "start")
	local t0 = os.clock()
	while not player:GetAttribute("Lockup") and player.Parent and os.clock() - t0 < 1 do
		task.wait(0.05)
	end
	if player:GetAttribute("Lockup") then
		return { ok = true, go = "cell" }
	end
	-- (no prison in this place: the old start)
	warn("[CityLegends] Round: no cell for " .. player.Name)
	stateOf(player).side = "drive"
	Guide.hold(player, false)
	return { ok = true, go = "drive" }
end

pick.police = function(player)
	Guide.hold(player, true)
	local r = Jobs.start(player, "police")
	if not r.ok then
		return { ok = false, message = r.message }
	end
	return { ok = true, go = if r.base then "car" else "drive" }
end

pick.drive = function(player, start)
	if start then
		Guide.hold(player, false)
	elseif player:GetAttribute("Officer") then
		Jobs.leave(player, true)
	end
	return { ok = true, go = "drive" }
end

local function choose(player: Player, side: any): { [string]: any }
	local profile = PlayerData.get(player) :: any
	local st = stateOf(player)
	if type(side) ~= "string" or not pick[side] or not profile or not profile.Loaded or os.clock() - st.lastCall < 0.5 then
		return { ok = false, message = "Try again" }
	end
	st.lastCall = os.clock()
	if side == "first" and (st.side or profile.Claimed ~= false) then
		return { ok = false, message = "Try again" }
	end
	local why = refusal(player)
	if why then
		return { ok = false, message = why }
	end
	local start = ctx.getCar(player) == nil and player.Character == nil
	local new = profile.Claimed == false
	Track.open(player, "Round", "", WORD[side], if new then "New" else "Returning", Track.VERSION)
	st.side, st.step = side, 1
	player:SetAttribute("RoundNew", if new and side ~= "drive" then true else nil)
	player:SetAttribute("Criminal", nil)
	local r = pick[side](player, start)
	player:SetAttribute("Side", st.side)
	return r
end

---------------------------------------------------------------------
-- In and out of the prison
---------------------------------------------------------------------
-- his own car; a new player who hasn't picked one yet has none (see ctx.holdCar)
local function ownCar(player: Player)
	local profile = PlayerData.get(player) :: any
	local id = profile and (if profile.Owned[profile.Selected] then profile.Selected else next(profile.Owned))
	if id then
		ctx.spawnCar(player, id)
	end
end

local function out(player: Player)
	local st = states[player]
	if not st or not st.inside then
		return -- (told twice)
	end
	st.inside = false
	step(player, 3)
	task.delay(CAR_AFTER, function()
		if player.Parent and not (player:GetAttribute("Lockup") or player:GetAttribute("PickCar") or ctx.getCar(player)) then
			ownCar(player)
		end
	end)
end

-- (Main.server's spawnFor) true = no car of his own yet: he picks his first one now
local function holdCar(player: Player, opts: any): boolean
	local st = states[player]
	local profile = PlayerData.get(player) :: any
	if not (st and st.side and profile and profile.Claimed == false) or (opts and (opts.stolen or opts.test)) then
		return false
	end
	player:SetAttribute("PickCar", true)
	return true
end

function Round.init(c: any)
	if not (Config.SideStart and Config.activeMap() == "Yangon") then
		return
	end
	ctx = c
	ctx.holdCar = holdCar
	for name, color in { Police = "Bright blue", Civilians = "White", Criminals = "Bright red", Prisoners = "Bright orange" } do
		local t = Instance.new("Team")
		t.Name, t.TeamColor, t.AutoAssignable = name, BrickColor.new(color), false
		t.Parent = Teams
		teams[name] = t
	end
	local call: RemoteFunction = ctx.remote("RemoteFunction", "RoundCall")
	call.OnServerInvoke = choose

	local toldOut = Jail.onOut
	Jail.onOut = function(player: Player, way: string?)
		if toldOut then
			toldOut(player, way)
		end
		-- (a very first cell is no crime: he hasn't robbed anybody yet)
		player:SetAttribute("Criminal", if way == "time" or way == "bail" or stateOf(player).side == "first" and not player:GetAttribute("Criminal") then nil else true)
		out(player)
	end
	Rob.onOpen = function(player: Player)
		step(player, 5)
	end
	local note = ctx.note
	ctx.note = function(player: Player, what: string, n: number, ...)
		note(player, what, n, ...)
		if PAID[what] then
			player:SetAttribute("RoundNew", nil)
		end
		if what == "heists" then
			step(player, 6)
		end
	end

	local function join(player: Player)
		stateOf(player)
		setTeam(player)
		for _, a in { "Officer", "Lockup", "Wanted", "Criminal" } do
			player:GetAttributeChangedSignal(a):Connect(function()
				setTeam(player)
			end)
		end
		player:GetAttributeChangedSignal("Lockup"):Connect(function()
			local st = states[player]
			if st and player:GetAttribute("Lockup") then
				st.inside = true
			elseif st and st.inside then
				task.delay(0.5, function() -- (Jail.onOut knows the way: it goes first)
					if not player:GetAttribute("Lockup") then
						out(player)
					end
				end)
			end
		end)
	end
	Players.PlayerAdded:Connect(join)
	for _, p in Players:GetPlayers() do
		join(p)
	end
	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
	end)
	-- the steps nobody tells us: on his feet in the cell, in his car
	task.spawn(function()
		while true do
			task.wait(1)
			for player, st in states do
				if st.inside and player.Character then
					step(player, 2)
				elseif st.step == 3 and not player.Character and ctx.getCar(player) then
					step(player, 4)
				end
			end
		end
	end)
end

return Round
