--!strict
-- Save: a player's progress between visits. One key per player, "User_<id>".
-- by = the visit that wrote last, open = that visit is still going on.
-- A new visit waits for the old one to close, then takes over. A visit that lost its place can never write again, so old data cannot replace new data.
local Http = game:GetService("HttpService")
local Save = {}
Save.__index = Save
Save.Tries, Save.Waits = 5, { 1, 1, 2, 3, 5, 8, 10 } -- mostly the old server closes within seconds. After a crash it never does

function Save.new(store: any, wait: any?): any
	return setmetatable({ store = store, wait = wait or task.wait }, Save)
end
local function try(self: any, id: number, change: any): (boolean, any)
	local why
	for i = 1, self.Tries do
		local ok, err = pcall(function()
			self.store:UpdateAsync("User_" .. id, change)
		end)
		if ok then
			return true, nil
		end
		why = err
		if i < self.Tries then
			self.wait(2 ^ (i - 1) * (0.5 + 0.5 * math.random()))
		end
	end
	return false, why
end
-- returns the visit (with .data), or nil when the store does not answer. here() = is the player still waiting for it?
function Save.open(self: any, id: number, here: (() -> boolean)?): (any, any)
	local by = Http:GenerateGUID(false)
	for turn = 1, #self.Waits + 1 do
		if here and not here() then -- gone, maybe already in the next server: that one gets the save
			return nil, "left"
		end
		local held, got = false, nil
		local ok, why = try(self, id, function(old: any)
			old = old or {}
			held = old.open == true and old.by ~= by and turn <= #self.Waits
			if held then
				return nil
			end
			old.by, old.open = by, true
			got = old
			return old, { id }
		end)
		if not ok then
			return nil, why
		elseif not held then
			return { id = id, by = by, data = got, busy = false, lost = false }, nil
		end
		self.wait(self.Waits[turn])
	end
	return nil, "held"
end
-- fields we do not know (from a newer version) stay as they are
function Save.write(self: any, visit: any, data: any, close: boolean): boolean
	while visit.busy do
		self.wait(0.1)
	end
	if visit.lost then
		return false
	end
	visit.busy = true
	local ok = try(self, visit.id, function(old: any)
		if not old or old.by ~= visit.by then
			visit.lost = true
			return nil
		end
		visit.lost = false
		for k, v in data do
			old[k] = v
		end
		old.open = not close
		return old, { visit.id }
	end)
	visit.busy = false
	return ok and not visit.lost
end

-- saved table <-> the player's attributes
function Save.pack(p: Instance, Cfg: any): any
	local d = { gold = p:GetAttribute("Gold"), nomusic = p:GetAttribute("NoMusic") == true, played = p:GetAttribute("Played") == true, units = {}, team = {}, legends = {}, owned = {}, packed = p:GetAttribute("Packed") == true, lives = p:GetAttribute("Lives"), codes = p:GetAttribute("Codes"), gift = { p:GetAttribute("GiftN") or 0, p:GetAttribute("GiftDay") or 0 }, bills = p:GetAttribute("Bills"), host = p:GetAttribute("Host"), guests = p:GetAttribute("Guests"),
		goals = { day = p:GetAttribute("GDay"), n = { p:GetAttribute("G1") or 0, p:GetAttribute("G2") or 0, p:GetAttribute("G3") or 0 } } } :: any
	for _, q in Cfg.Shop do
		if p:GetAttribute("P_" .. q.Key) then
			table.insert(d.owned, q.Key)
		end
	end
	for _, l in Cfg.LegendOrder do
		d.legends[l] = { wins = p:GetAttribute("W_" .. l), miss = p:GetAttribute("M_" .. l), hard = p:GetAttribute("H_" .. l), best = p:GetAttribute("B_" .. l) }
	end
	for _, k in Cfg.UnitOrder do
		d.units[k] = p:GetAttribute("U_" .. k)
		if p:GetAttribute("E_" .. k) then
			table.insert(d.team, k)
		end
	end
	return d
end
local function whole(v: any, otherwise: number): number
	return if type(v) == "number" and v == v and v >= 0 and v < 1e12 then math.floor(v) else otherwise
end
function Save.apply(p: Instance, d: any, Cfg: any)
	for _, q in Cfg.Shop do -- as it was at the last visit. The server asks Roblox again right after
		if q.Pass and type(d.owned) == "table" and table.find(d.owned, q.Key) then
			p:SetAttribute("P_" .. q.Key, true)
		end
	end
	p:SetAttribute("Packed", d.packed == true)
	p:SetAttribute("Lives", whole(d.lives, 0))
	p:SetAttribute("Host", whole(d.host, 0)) -- who invited him, until the first match is over (Invite)
	p:SetAttribute("Guests", whole(d.guests, 0))
	local gift = if type(d.gift) == "table" then d.gift else {}
	p:SetAttribute("GiftN", whole(gift[1], 0))
	p:SetAttribute("GiftDay", whole(gift[2], 0))
	p:SetAttribute("Codes", if type(d.codes) == "string" then d.codes else "")
	p:SetAttribute("Bills", if type(d.bills) == "string" then d.bills else "")
	local slots = Cfg.slots(function(k)
		return p:GetAttribute(k)
	end)
	local units, team, n, last = if type(d.units) == "table" then d.units else {}, if type(d.team) == "table" then d.team else {}, 0, ""
	for _, k in Cfg.UnitOrder do
		local stars = math.min(whole(units[k], 0), Cfg.MaxStars)
		if k == "Llanero" then
			stars = math.max(1, stars)
		end
		if stars > 0 then
			local on = table.find(team, k) ~= nil and n < slots
			n += if on then 1 else 0
			last = if on then k else last
			p:SetAttribute("U_" .. k, stars)
			p:SetAttribute("E_" .. k, on)
		end
	end
	if not Cfg.mayTakeOut("", function(k)
		return p:GetAttribute(k)
	end) then -- nobody you could buy first
		if n >= slots then
			p:SetAttribute("E_" .. last, false)
		end
		p:SetAttribute("E_Llanero", true)
	end
	p:SetAttribute("NoMusic", d.nomusic == true)
	-- saves from before this was kept count as played, and so does every save with other gold than you start with
	p:SetAttribute("Played", d.played == true or d.gold ~= nil and (d.played == nil or d.gold ~= Cfg.StartGold))
	local legends = if type(d.legends) == "table" then d.legends else { Silbon = { wins = d.wins, miss = d.miss } } -- the first saves knew only him
	for _, l in Cfg.LegendOrder do
		local one = if type(legends[l]) == "table" then legends[l] else {}
		p:SetAttribute("W_" .. l, whole(one.wins, 0))
		p:SetAttribute("M_" .. l, whole(one.miss, 0))
		p:SetAttribute("H_" .. l, whole(one.hard, 0)) -- wins on hard
		p:SetAttribute("B_" .. l, whole(one.best, 0)) -- best wave in Endless
	end
	local goals = if type(d.goals) == "table" and type(d.goals.n) == "table" then d.goals else { n = {} }
	for i = 1, 3 do
		p:SetAttribute("G" .. i, if goals.n[i] == -1 then -1 else whole(goals.n[i], 0))
	end
	p:SetAttribute("GDay", whole(goals.day, 0))
	p:SetAttribute("Gold", whole(d.gold, Cfg.StartGold)) -- last: Gold being there means the player is ready
end
return Save
