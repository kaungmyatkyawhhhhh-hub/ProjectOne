-- 5: arrests (server/Crime.lua): a friend gets arrested on purpose, five officers share a bag
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
local PD = plainData()
loaded.Luxe, loaded.OnFoot = {}, {}
R.services.ServerStorage = { FindFirstChild = function() end }
local CD = require("CrimeData")
local wanted, busts = {}, 0
local Police = {
	getWanted = function(p) return wanted[p] or 0 end,
	officerSaw = function() end,
	bust = function(p) wanted[p] = 0 p:SetAttribute("Loot", nil) busts = busts + 1 end,
}
local pays = {}
ctx.jobs = {
	officerBusy = function() end,
	officerPay = function(p, base, share, jobXp) pays[#pays + 1] = { p = p, base = base, share = share, xp = jobXp } PD.addCash(p, base + share) end, -- (server/Jobs.lua at rank 1)
}
require("Crime").init(ctx, Police)
local function person(id, officer) local p = newPlayer(id, "P" .. id) cars[p] = newCar("kio_ev6") if officer then p:SetAttribute("Officer", 1) end return p end
local far, here = Vector3.new(90000, 0, 0), Vector3.new(0, 0, 0)
-- (2 Jan 2027: the handcuffs of the first one do it, server/Guns)
-- the robber stops beside these officers with this in the bag; returns what each was paid
local function arrest(robber, officers, stars, bag)
	for _, c in pairs(cars) do at(c, far) end
	at(cars[robber], here)
	for _, o in ipairs(officers) do at(cars[o], here) end
	wanted[robber] = stars
	robber:SetAttribute("Loot", bag)
	pays = {}
	local n = busts
	require("Guns").onCuffed(officers[1], robber)
	assert(busts == n + 1, "not arrested")
	return pays
end
local cop, robber = person(1, true), person(2)
local got = arrest(robber, { cop }, 3, 15000)
check("honest", "one officer, a 3 star robber with $15,000: star pay and 25% of the bag", #got == 1 and got[1].base == CD.ArrestPay[3] and got[1].share == 3750 and got[1].xp == 3 * CD.ArrestXp)
local other = person(3)
got = arrest(other, { cop }, 5, 0)
check("honest", "another robber right after: his star pay too", got[1].base == CD.ArrestPay[5] and got[1].share == 0)

local five = {}
for i = 11, 15 do five[#five + 1] = person(i, true) end
got = arrest(person(4), five, 2, 15000)
local sum, stars = 0, true
for _, x in ipairs(got) do sum = sum + x.share stars = stars and x.base >= CD.ArrestPay[2] and x.base <= CD.ArrestPay[2] * 1.76 end -- (2 Jan 2027: colleagues near = up to 75% more, CrewData)
check("cheat", "five officers: one 25% between them, never more than the bag held", #got == 5 and sum == 3750, money(sum) .. " of $15,000")
check("honest", "five officers: star pay for each, with the team bonus", stars)

-- the friend, again and again for an hour
R.now = R.now + 3601
PD.get(cop).Cash = 0
local n, stop = 0, R.now + 3200
while R.now < stop do
	arrest(robber, { cop }, 5, 0)
	n = n + 1
	R.now = R.now + 200
end
check("cheat", "the same friend for 55 minutes: star pay once", PD.get(cop).Cash == CD.ArrestPay[5], n .. " arrests, " .. money(PD.get(cop).Cash))
local c = cars[cop]
cars[cop] = nil
cop = rejoin(cop)
cop:SetAttribute("Officer", 1)
cars[cop] = c
got = arrest(robber, { cop }, 5, 4000)
check("cheat", "leaving and coming back doesn't start it again; the bag's share is still paid", got[1].base == 0 and got[1].share == 1000, money(got[1].base))
R.now = R.now + 3601
got = arrest(robber, { cop }, 5, 0)
check("honest", "an hour later: star pay again", got[1].base == CD.ArrestPay[5])
finish()
