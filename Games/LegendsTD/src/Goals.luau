--!strict
-- Goals: three things to do today, the same three for everyone. New ones at midnight UTC. Only things you do anyway by playing.
-- On the player: GDay = the day they belong to, G1 to G3 = how far, -1 = gold taken
local Goals = {}
local Kinds = {
	{ { Id = "Place", N = 12, Text = "Place 12 units", Gold = 40, Pic = "Llanero" }, { Id = "Up", N = 15, Text = "Upgrade units 15 times", Gold = 40, Pic = "Bolt" } },
	{ { Id = "Kill", N = 120, Text = "Beat 120 enemies", Gold = 60, Pic = "Sword" }, { Id = "Wave", N = 14, Text = "Clear 14 waves", Gold = 60, Pic = "Shield" } },
	{ { Id = "Win", N = 2, Text = "Win 2 matches", Gold = 100, Pic = "Silbon" }, { Id = "Chest", N = 2, Text = "Open 2 chests", Gold = 100, Pic = "Chest" } },
} :: any
function Goals.list(day: number): { any }
	local rng, l = Random.new(day * 7919 + 13), {}
	for i, k in Kinds do
		l[i] = k[rng:NextInteger(1, #k)]
	end
	return l
end
function Goals.fresh(p: Instance, day: number)
	if p:GetAttribute("GDay") ~= day then
		for i in Kinds do
			p:SetAttribute("G" .. i, 0)
		end
		p:SetAttribute("GDay", day)
	end
end
-- gives the goals that were reached just now
function Goals.count(p: Instance, what: string, n: number, day: number): { any }
	Goals.fresh(p, day)
	local reached = {}
	for i, g in Goals.list(day) do
		local was = p:GetAttribute("G" .. i) :: number
		if g.Id == what and was >= 0 and was < g.N then
			p:SetAttribute("G" .. i, math.min(g.N, was + n))
			if was + n >= g.N then
				table.insert(reached, g)
			end
		end
	end
	return reached
end
-- the gold, or nothing. i comes from the player's own machine
function Goals.claim(p: Instance, i: any, day: number): number?
	Goals.fresh(p, day)
	local g = type(i) == "number" and i == i and Goals.list(day)[i]
	if not g or p:GetAttribute("G" .. i) ~= g.N then
		return nil
	end
	p:SetAttribute("G" .. i, -1)
	p:SetAttribute("Gold", p:GetAttribute("Gold") :: number + g.Gold)
	return g.Gold
end
-- a gift for every day you play. A missed day costs nothing: you go on where you were (owner: no pressure). GiftN = how many you took, GiftDay = the last day
Goals.Gifts = { { Gold = 100 }, { Unit = "Capybara" }, { Gold = 120 }, { Gold = 150 }, { Unit = "Gallo" }, { Gold = 200 }, { Gold = 300 } } :: { any }
function Goals.gift(p: Instance): number? -- which one waits for you now
	if not p:GetAttribute("Played") or p:GetAttribute("GiftDay") == p:GetAttribute("GDay") then
		return nil
	end
	return (p:GetAttribute("GiftN") or 0) % #Goals.Gifts + 1
end
function Goals.takeGift(p: Instance, give: (string) -> ()): any
	local i = Goals.gift(p)
	if not i then
		return nil
	end
	local g = Goals.Gifts[i]
	p:SetAttribute("GiftN", (p:GetAttribute("GiftN") or 0) + 1)
	p:SetAttribute("GiftDay", p:GetAttribute("GDay"))
	if g.Unit then
		give(g.Unit)
	else
		p:SetAttribute("Gold", p:GetAttribute("Gold") :: number + g.Gold)
	end
	return g
end
return Goals
