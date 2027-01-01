--!strict
--[[
	RadioData (1 Jan 2027): the car radio's stations. Every station runs on the server's clock like a real one: all cars on a
	station play the same song at the same spot, so nothing but the station's number goes over the network (the car's
	attribute Radio, server/CarRadio). Songs: Roblox's own licensed library (DistroKid, APM), by id, never uploaded by us.
	A song = { id, seconds, loudness } (length and loudness measured in Studio, 1 Jan 2027).
]]
export type Song = { number }
export type Station = { name: string, songs: { Song }, tracks: { string } }

local RadioData = {}
local GAP = 1.2 -- seconds of quiet between two songs
local LOUD = 150 -- every song is brought near this loudness

local function station(name: string, songs: { Song }): Station
	local tracks = {}
	for i, s in songs do
		tracks[i] = "rbxassetid://" .. string.format("%d", s[1])
	end
	return { name = name, songs = songs, tracks = tracks }
end

RadioData.Stations = {
	station("MIDNIGHT FM", {
		{ 140215257631273, 127, 99 }, -- Eclipse Drift
		{ 139904111224548, 105.3, 134 }, -- Urban Mirage - Night Drive Edit
		{ 140486290054589, 198.8, 139 }, -- Insert Coin
		{ 138826080188438, 172, 286 }, -- Escape the Night
		{ 1842960025, 172, 203 }, -- Infinite Void
	}),
	-- (1 Jan 2027, owner: "a burmese song channel") songs with a Burmese title; no hymns
	station("BURMESE SONGS", {
		{ 78215503727871, 251.4, 166 },
		{ 139562429169926, 189.3, 119 },
		{ 99123461816301, 195, 191 },
		{ 74796150498411, 239.5, 251 },
		{ 129773274621286, 254.8, 120 },
		{ 132050052830941, 271.5, 121 },
		{ 77821396152342, 218.5, 380 }, -- a Thingyan song
		{ 103435465648040, 223.8, 167 },
		{ 75685411223595, 182.8, 150 },
		{ 96841499659724, 243.4, 113 },
		{ 135731333131877, 184.1, 114 },
		{ 112442560189812, 234.8, 132 },
		{ 82898461997782, 245, 94 },
		{ 115722255763871, 217.4, 251 },
		{ 110560003052528, 267.6, 142 },
		{ 91053981384180, 239.1, 97 },
		{ 118808455561555, 226.7, 201 },
	}),
	station("LO-FI CITY", {
		{ 100001805913571, 211.6, 223 }, -- Lofi Jazz Hip Hop Abstract Chill Beat
		{ 119721983234750, 164.3, 136 }, -- Neon Sidewalks with Chillhop and Midnight Lofi
		{ 136228570470406, 137.8, 150 }, -- Apartment Windows with Modern Chill Jazz
		{ 89402602954424, 199.1, 158 }, -- Pastel Corner Life
	}),
	station("DRIFT PHONK", {
		{ 85735197482652, 129.9, 112 }, -- Drift Night Phonk
		{ 78571301330361, 227.3, 147 }, -- Nightmare
		{ 114152684566510, 237, 176 }, -- Dead Yesterdays
		{ 128825897988432, 152, 244 }, -- Pieces
		{ 83420704049320, 220.9, 172 }, -- Everything Nothing
	}),
	station("CLUB RUSH", {
		{ 9042578586, 161.7, 83 }, -- Night To Remember
		{ 9042581323, 164.7, 113 }, -- Neon Nights
		{ 9041811979, 137.5, 64 }, -- Born A Winner
		{ 1841526682, 173, 236 }, -- Flashing Lights
	}),
} :: { Station }

-- the song for a bouncing car (shared/HopData): loud, from the car, from its start. Clean and without words.
-- The one the owner asked for is 71508180747782 (170 s, loudness 98); it goes in when its words have been listened to
RadioData.Hop = { 1847594711, 34.3, 238 } :: Song

function RadioData.gain(song: Song): number
	return math.clamp(LOUD / song[3], 0.45, 1.6)
end

-- what a station plays at this moment of the server's clock: the song, the seconds into it (over its length = the gap)
function RadioData.now(i: number, clock: number): (Song?, number)
	local st = RadioData.Stations[i]
	if not st then
		return nil, 0
	end
	local all = 0
	for _, s in st.songs do
		all += s[2] + GAP
	end
	local t = (clock + i * 61) % all
	for _, s in st.songs do
		if t < s[2] + GAP then
			return s, t
		end
		t -= s[2] + GAP
	end
	return st.songs[1], 0
end

return RadioData
