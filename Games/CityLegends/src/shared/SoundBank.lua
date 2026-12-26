--[[
	SoundBank (26 Dec 2026): the recordings behind each event, data only; client/SoundPlay plays them. Real recordings, by id.
	An event that is not here plays exactly as before. Never in here: a car's own sounds (Engine*, Exhaust*, Shared*,
	EngineStart), the owner picked those by hand.

	Events.<name> = {
		level = "Key" (big moment: music and Bed step back) | "Feedback" (presses, hits) | "Bed" (lies under everything),
		layers = { layer, ... }: all at the same moment, the most important first (far away only the first two play);
			a layer = { take, ... }, one of them at random: { id = 123, volume = 1, speed = 1, from = 0, to = 1.5 }
			(from / to in seconds of the recording; only id is needed),
		max = 3 plays of it at once, gap = 0 s between two plays, ear = 200 studs, near = 10 studs (full volume),
		tune = true: keeps its pitch (a horn, a melody),
		on = false: today's sound plays,
	}
	The volume the game asks for (how hard a hit is) is multiplied with the take's.
]]

local SoundBank = {}

SoundBank.On = true -- false: every event as before

SoundBank.Events = {} :: { [string]: any }

-- tests: "old" = everything as before, "new" = the whole bank, also what is switched off; nil = as the switches say
local forced: string? = nil
function SoundBank.force(which: string?)
	forced = which
end

function SoundBank.get(key: string): any
	local e = SoundBank.Events[key]
	return if e and forced ~= "old" and (forced == "new" or (SoundBank.On and e.on ~= false)) then e else nil
end

return SoundBank
