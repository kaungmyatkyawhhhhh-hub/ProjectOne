--[[
	Homes (shared, 2 Jan 2027): who holds which hotel penthouse. One penthouse per hotel (Config.Towers.List, Config.Hotel.Suites).
	The homes sold before (Config.OldHomes) stay in the save for good: each is a share of the penthouse named in `now`. A share
	rides up, sleeps there, keeps its own old pay, and the full home costs only the difference.
	`own` is a set { [save id] = true }: profile.Penthouses on the server, the player attribute "Penthouses" on the client.
]]
local Config = require(script.Parent:WaitForChild("Config"))

local Homes = {}

local SPEC: { [string]: any } = {}
for _, list in { Config.Towers.List, Config.Hotel.Suites } :: { any } do
	for _, t in list do
		SPEC[t.id] = t
	end
end
local OLD: { [string]: any } = Config.OldHomes

-- the penthouse a save id means today
function Homes.now(id: string): string
	return if OLD[id] then OLD[id].now else id
end

-- the name an owner knows it by
function Homes.nameOf(id: string): string
	return if OLD[id] then OLD[id].name else SPEC[id].name
end

-- its full owner, or the owner of a share of it
function Homes.holds(own: { [string]: boolean }, id: string): boolean
	if own[id] then
		return true
	end
	for old, o in OLD do
		if o.now == id and own[old] then
			return true
		end
	end
	return false
end

-- what the full home costs this player: the price less the dearest share he holds of it
function Homes.price(own: { [string]: boolean }, id: string): number
	local paid = 0
	for old, o in OLD do
		if o.now == id and own[old] then
			paid = math.max(paid, o.paid)
		end
	end
	return SPEC[id].price - paid
end

-- the safe of a penthouse: what it pays this player a day, each part with the save id its clock runs under. The full home pays
-- its own rent; without it each share pays the rent it always paid. id may also be one share: that part alone
function Homes.rents(own: { [string]: boolean }, id: string): { { id: string, rent: number } }
	local list = {}
	local home = Homes.now(id)
	if own[home] then
		if id == home and (SPEC[home].rent or 0) > 0 then
			table.insert(list, { id = home, rent = SPEC[home].rent })
		end
		return list
	end
	for old, o in OLD do
		if o.now == home and own[old] and (id == home or id == old) and (o.rent or 0) > 0 then
			table.insert(list, { id = old, rent = o.rent })
		end
	end
	table.sort(list, function(a, b)
		return a.rent < b.rent
	end)
	return list
end

-- every save id he holds whose safe pays by the day
function Homes.safes(own: { [string]: boolean }): { string }
	local list = {}
	for id in own do
		if (SPEC[id] or OLD[id]) and #Homes.rents(own, id) > 0 then
			table.insert(list, id)
		end
	end
	return list
end

-- pay by the minute: only the best home pays. Gives the rate and that home's name (0, nil: none)
function Homes.perMinute(own: { [string]: boolean }): (number, string?)
	local best, name = 0, nil
	for id in own do
		local t = SPEC[id] or OLD[id]
		if t and (t.perMinute or 0) > best then
			best, name = t.perMinute, t.name
		end
	end
	return best, name
end

return Homes
