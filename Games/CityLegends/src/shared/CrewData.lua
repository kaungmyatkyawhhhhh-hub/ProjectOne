--!strict
--[[
	CrewData (2 Jan 2027, owner: "firefighter job should be played with an team, cuz i want there to be a community around the game.
	police too, and more"): the numbers of working together. His older rule stands above it: everything is there and winnable alone,
	another player only makes it quicker and better paid. Nothing ever says "waiting for players".
	Used by server/WorkCalls, WorkFire, Crime, Crew and client/CrewClient, WorkFlames. Off: Crew in Config.Jobs.
]]
local C = {}

-- the whole pay for everybody who really helped, and a part more for each colleague who did
C.Extra, C.ExtraMost = 0.25, 0.75
function C.bonus(people: number): number
	return 1 + math.min(C.ExtraMost, C.Extra * math.max(0, people - 1))
end

-- the big fire: one at a time in the whole city. Orange flames want water, blue ones powder: two with a tool each are quick,
-- one man changes his tool and the fire is slower for him
C.Big = {
	Flames = 10, Ring = 7.5,
	Pay = 1.7,
	Tough = 0.65, -- a flame gives way at this speed
	Alone = 0.5, -- it grows and burns at this speed while one man fights
	Active = 6, -- seconds: whoever had water on it this lately counts
	Least = 1, -- seconds on the flames to count as a colleague
	Wait = 90, -- seconds until the next one may start
	Dark = 450, -- studs: the street box this near is broken afterwards (work for the electricians)
}

-- police: cars behind one robber make his engine die sooner; officers this near share the arrest
C.Chase, C.ChaseMost, C.Arrest = 0.35, 2, 60
function C.chase(cars: number): number
	return math.min(C.ChaseMost, 1 + C.Chase * math.max(0, cars - 1))
end

-- the radio: fixed words (Strings "crew.<id>"), no typing, heard by your own department only
C.Talk = { "help", "coming", "follow", "done" }
C.Place = { help = true, follow = true } -- these put the speaker on the map...
C.Sign = 60 -- ...for so many seconds
C.Gap = 4 -- seconds between two calls of one player

return C
