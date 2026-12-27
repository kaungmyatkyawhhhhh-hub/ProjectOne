--[[
	PunchData (27 Dec 2026, owner: "also in jailbreak u can punch by pressing f and in mobile its a button"): every number of
	the punch, and who may hit whom. Used by server/Punch (decides), client/Punch (draws) and tools/round/test_punch.py.
	On / off: Config.Punch. Nobody is hurt: a push and a moment of slow. No fall, no blood, no health (the age label stays Mild).
]]

local P = {
	Gap = 0.45, -- s between two punches
	Early = 0.15, -- s one may come too soon (the network bunches them up); it is taken off the next one
	Range = 6, -- studs
	Lead = 3, Ping = 0.25, -- two people who move are seen late: at most so many studs more, for at most so many s of ping
	Front = 80, -- degrees to each side of where he looks
	Face = 70, -- ...and his own game turns him to somebody this far off (less than Front: the turn itself arrives late)
	Height = 5, -- studs up or down

	-- somebody who is hit
	Push = 7, PushTime = 0.3, -- studs, s
	Slow = 0.6, SlowTo = 0.5, -- s, share of his speed
	Rest = 1.5, -- s until the next punch, whoever's, moves him again
	Break = 1.5, -- s an officer can't go on with an arrest...
	BreakRest = 6, -- ...once in so many s (an arrest takes 4: one robber alone can't hold it off for ever)

	See = 150, -- studs: who gets to see it
	Time = 0.35, Contact = 0.14, -- s the move takes, and when the fist is there
	Reach = 4.5, -- studs a fist reaches a wall, a pole or a bin
	Scare = 14, -- people on the street this close run
	Art = "rbxassetid://89511358643510", -- the fist on the phone button
}

-- the gun rule (server/Guns.foes), and in the prison too: an officer and somebody wanted or locked up, only each other
function P.foes(a: Player, b: Player): boolean
	local officer = a:GetAttribute("Officer") ~= nil
	if a == b or officer == (b:GetAttribute("Officer") ~= nil) then
		return false
	end
	local other = if officer then b else a
	return ((other:GetAttribute("Wanted") :: number?) or 0) > 0 or other:GetAttribute("Lockup") ~= nil
end

local SOUND = { Metal = "PunchMetal", CorrodedMetal = "PunchMetal", DiamondPlate = "PunchMetal", Foil = "PunchMetal", Wood = "PunchWood", WoodPlanks = "PunchWood" }
function P.sound(material: Enum.Material): string
	return SOUND[material.Name] or "PunchHit"
end

return P
