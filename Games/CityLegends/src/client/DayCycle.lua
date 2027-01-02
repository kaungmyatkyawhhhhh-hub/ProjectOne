--[[
	DayCycle (client)
	Time of day (owner, 2026-10-22: "add time throughout the day like morning, evening, sunset and
	night"). The clock runs from the server's time, so everyone has the same hour; one full day takes
	Config.DayCycle.CycleMinutes. The sky, sun and moon follow the clock, and the light is blended
	between keyframes: a blue moonlit night (the game's own look), a pink dawn, a bright morning and
	day, a gold and orange sunset, a violet dusk. Weather lays its rain mood on top (setBaseLighting).
]]

local Lighting = game:GetService("Lighting")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Weather = require(script.Parent:WaitForChild("Weather"))
local WorldFx = require(script.Parent:WaitForChild("WorldFx"))
local BuildingSkin = require(script.Parent:WaitForChild("BuildingSkin"))
local LookFx = require(script.Parent:WaitForChild("LookFx"))
local Render37Data = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Render37Data")) :: any

local DayCycle = {}

-- (28 Dec 2026, owner: "one of the reason why our game doesnt look like real life is because of the glare too") the glare of
-- the realistic light by the hour: bloom strength, sun rays, Atmosphere.Glare. "was" = what the keys below gave (their own
-- bloom, rays and glare no longer count in Yangon). How it was judged: build/lights28/NOTES.md
local GLARE: { { number } } = {
	-- hour, bloom, rays, glare
	{ 0, 0.15, 0, 0 }, -- was 0.24, 0, 0
	{ 4.6, 0.15, 0, 0 }, -- was 0.24, 0, 0
	{ 6, 0.14, 0.02, 0.15 }, -- was 0.23, 0.04, 0.3
	{ 7.2, 0.08, 0.01, 0.05 }, -- was 0.15, 0.02, 0.1
	{ 8.5, 0.08, 0.01, 0.05 }, -- was 0.15, 0.02, 0.1
	{ 13, 0.08, 0.01, 0.1 }, -- was 0.19, 0.04, 0.3
	{ 16.5, 0.12, 0.05, 0.15 }, -- was 0.23, 0.14, 0.3
	{ 17.3, 0.2, 0.09, 0.15 }, -- was 0.42, 0.26, 0.2
	{ 18.3, 0.2, 0.08, 0.2 }, -- was 0.38, 0.24, 0.3
	{ 19.6, 0.17, 0, 0.1 }, -- was 0.26, 0, 0.2
	{ 21, 0.15, 0, 0 }, -- was 0.24, 0, 0
	{ 24, 0.15, 0, 0 },
}
local BLOOM_FROM_DAY, BLOOM_FROM_NIGHT = 2, 2.5 -- only what is brighter than this glows (day was 1.6: sunlit white walls glowed)
local function glareAt(hour: number): (number, number, number)
	for i = 2, #GLARE do
		local a, b = GLARE[i - 1], GLARE[i]
		if hour <= b[1] then
			local t = (hour - a[1]) / (b[1] - a[1])
			return a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t, a[4] + (b[4] - a[4]) * t
		end
	end
	return GLARE[1][2], GLARE[1][3], GLARE[1][4]
end

type Key = {
	hour: number,
	brightness: number,
	ambient: Color3,
	outdoor: Color3,
	shiftTop: Color3,
	exposure: number,
	density: number,
	haze: number,
	glare: number,
	atmo: Color3,
	decay: Color3,
	bloom: number,
	rays: number,
	tint: Color3,
	water: Color3,
	sat: number?, -- colour grade saturation / contrast (the Riviera's keys; the old map keeps the place's)
	con: number?,
	soft: number?, -- how soft the shadows are (Lighting.ShadowSoftness; 0.12 unless a key says so)
	cover: number?, -- the cloud cover (0.48 unless a key says so)
	offset: number?, -- Atmosphere.Offset: how far things fade into the sky (0.12 unless a key says so)
	fog: number?, -- the low fog band, 0..1 (LookFx)
	cloud: Color3?, -- the clouds' colour by day
}

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- the night matches CityBuilder.setupLighting (the game's rainy neon night)
local NIGHT: Key = { hour = 0, brightness = 2.3, ambient = rgb(96, 98, 108), outdoor = rgb(108, 114, 136), shiftTop = rgb(150, 160, 190), exposure = 0.75, density = 0.3, haze = 1.2, glare = 0.25, atmo = rgb(96, 104, 128), decay = rgb(46, 50, 70), bloom = 0.45, rays = 0.03, tint = rgb(246, 248, 255), water = rgb(14, 34, 44) }
local KEYS: { Key } = {
	NIGHT,
	table.freeze({ hour = 4.6, brightness = 2.3, ambient = rgb(96, 98, 108), outdoor = rgb(108, 114, 136), shiftTop = rgb(150, 160, 190), exposure = 0.75, density = 0.3, haze = 1.2, glare = 0.25, atmo = rgb(96, 104, 128), decay = rgb(46, 50, 70), bloom = 0.45, rays = 0.03, tint = rgb(246, 248, 255), water = rgb(14, 34, 44) }),
	-- dawn: pink and lilac
	{ hour = 6, brightness = 2.5, ambient = rgb(108, 104, 106), outdoor = rgb(146, 136, 136), shiftTop = rgb(255, 170, 150), exposure = 0.45, density = 0.34, haze = 1.8, glare = 0.7, atmo = rgb(224, 168, 160), decay = rgb(120, 90, 120), bloom = 0.55, rays = 0.12, tint = rgb(255, 238, 236), water = rgb(40, 62, 78) },
	-- morning: clear and fresh
	{ hour = 8.5, brightness = 3, ambient = rgb(118, 120, 128), outdoor = rgb(146, 150, 162), shiftTop = rgb(255, 236, 214), exposure = 0.1, density = 0.28, haze = 1.2, glare = 0.35, atmo = rgb(196, 208, 230), decay = rgb(110, 128, 168), bloom = 0.35, rays = 0.08, tint = rgb(255, 252, 246), water = rgb(34, 92, 104) },
	-- day: bright, a little haze over the far towers
	{ hour = 13, brightness = 3.2, ambient = rgb(124, 124, 130), outdoor = rgb(150, 152, 160), shiftTop = rgb(255, 248, 236), exposure = 0, density = 0.25, haze = 1, glare = 0.2, atmo = rgb(204, 216, 240), decay = rgb(120, 140, 180), bloom = 0.3, rays = 0.05, tint = rgb(255, 255, 252), water = rgb(30, 100, 112) },
	{ hour = 16.5, brightness = 3, ambient = rgb(126, 118, 116), outdoor = rgb(156, 146, 140), shiftTop = rgb(255, 222, 180), exposure = 0.08, density = 0.27, haze = 1.2, glare = 0.4, atmo = rgb(226, 206, 190), decay = rgb(130, 120, 150), bloom = 0.35, rays = 0.1, tint = rgb(255, 246, 232), water = rgb(34, 88, 100) },
	-- sunset: gold to orange, long shadows
	{ hour = 18.3, brightness = 2.6, ambient = rgb(122, 96, 98), outdoor = rgb(172, 122, 108), shiftTop = rgb(255, 150, 90), exposure = 0.25, density = 0.36, haze = 2, glare = 1, atmo = rgb(255, 156, 108), decay = rgb(150, 76, 92), bloom = 0.5, rays = 0.18, tint = rgb(255, 228, 206), water = rgb(52, 60, 70) },
	-- dusk: violet, the neon coming up
	{ hour = 19.6, brightness = 2.2, ambient = rgb(92, 86, 116), outdoor = rgb(112, 104, 152), shiftTop = rgb(170, 120, 200), exposure = 0.6, density = 0.33, haze = 1.6, glare = 0.5, atmo = rgb(140, 108, 172), decay = rgb(60, 50, 104), bloom = 0.65, rays = 0.06, tint = rgb(240, 236, 255), water = rgb(26, 36, 56) },
	table.freeze({ hour = 21, brightness = 2.3, ambient = rgb(96, 98, 108), outdoor = rgb(108, 114, 136), shiftTop = rgb(150, 160, 190), exposure = 0.75, density = 0.3, haze = 1.2, glare = 0.25, atmo = rgb(96, 104, 128), decay = rgb(46, 50, 70), bloom = 0.45, rays = 0.03, tint = rgb(246, 248, 255), water = rgb(14, 34, 44) }),
}

-- the Riviera (the Monaco-shaped map east of X 9000): a cold misty morning that clears through
-- the day (owner, 2026-11-05), a gold sunset, a navy-blue "blue hour" and a warm night lit by
-- sodium lamps and windows. No neon. Blended in by the camera's position.
local function with(k: Key, hour: number): Key
	local c = table.clone(k)
	c.hour = hour
	return c
end
-- (2026-11-02, "Realistic graphics, lighting and buildings" prompt, from the owner's two Monaco videos:
-- the morning drive and the blue-hour / night drive) a crisp deep-blue day with strong sun, a warm
-- golden hour, a long navy blue hour with the lamps just on, and a navy (never black) night under
-- warm sodium lamps. Grade kept subtle: a touch more saturation and contrast, warm by day.
-- (owner, 2026-11-21: "its the real life yangon city", the night videos) Yangon's night is a near-black sky over
-- neutral warm grey streets, not navy: was ambient 74,86,124 / outdoor 88,104,154 / atmo 34,50,96 / tint 255,242,226
-- (owner, 2026-12-24: "at night its hard to see", "it becomes dark on some spots which we dont want") the fill light was
-- 80,78,74 / 96,94,90, and REAL.shade took it to 66 / 86: past the lamps everything went black. The sky stays black.
-- (26 Dec) water: Yangon's lakes are dark green, never swimming-pool blue (the bed is bright sand: Terrain.WaterTransparency is 0.12)
-- (26 Dec, judge: "the near road pale, the far side black") less light from everywhere and less contrast: the lamps make the
-- light, the dark parts keep their detail, white is white (was ambient 124,122,118, outdoor 146,144,140, tint 255,240,220, con 0.12)
-- (29 Dec, owner: "0 of 3 passed ... people dont suspect that its a game"; 26 night photos of Yangon) house fronts were lit evenly
-- up to the roof, the first thing every judge named: less light from everywhere (was brightness 1.3, ambient 108,108,112,
-- outdoor 126,126,132), the lamps' light on the road stronger instead (LampPools MAIN, SIDE), so the road stays easy to see
-- (31 Dec, rival video 3: the night was black; the air's colour paints the sky, the sky's picture hardly shows. Before: atmo 34,35,40, decay 18,19,23)
-- (31 Dec: the night air was light violet, 158,162,196 / 112,104,112, and dyed the whole horizon; now a faint warm city glow)
-- (1 Jan 2027, judge 6: roads 150 where the photos have 80 to 110, walls and leaves glowed: exposure was 0.66, at 19.4 0.7)
local R_NIGHT: Key = { hour = 0, brightness = 0.72, ambient = rgb(72, 74, 82), outdoor = rgb(80, 83, 94), shiftTop = rgb(120, 116, 108), exposure = 0.34, density = 0.2, haze = 0.4, glare = 0, atmo = rgb(76, 68, 60), decay = rgb(44, 39, 35), bloom = 0.32, rays = 0, tint = rgb(255, 247, 236), water = rgb(10, 18, 20), sat = 0.04, con = 0.03, fog = 0.1 }
local RIVIERA_KEYS: { Key } = {
	R_NIGHT,
	table.freeze(with(R_NIGHT, 4.6)),
	-- dawn
	{ hour = 6, brightness = 2.2, ambient = rgb(122, 120, 132), outdoor = rgb(158, 154, 166), shiftTop = rgb(255, 214, 190), exposure = 0.3, density = 0.3, haze = 1.8, glare = 0.3, atmo = rgb(226, 214, 216), decay = rgb(170, 160, 176), bloom = 0.3, rays = 0.04, tint = rgb(252, 244, 244), water = rgb(32, 44, 46), sat = 0.04, con = -0.05, soft = 0.4, cover = 0.62, fog = 0.6 },
	-- the cold misty morning (overnight step 4, owner 2026-11-05): cool blue-grey light, a pale soft sun, a low mist,
	-- soft shadows and a lower contrast; the mist thins by midday (density, haze), it never gets thick enough to hide the road
	{ hour = 7.2, brightness = 2.5, ambient = rgb(150, 158, 174), outdoor = rgb(174, 186, 206), shiftTop = rgb(232, 236, 248), exposure = 0.2, density = 0.33, haze = 1.4, glare = 0.1, atmo = rgb(220, 224, 230), decay = rgb(186, 192, 204), bloom = 0.2, rays = 0.02, tint = rgb(244, 247, 255), water = rgb(30, 46, 46), sat = 0.01, con = -0.09, soft = 0.5, cover = 0.74, fog = 0.85 },
	-- morning: still cold, the mist lifting
	{ hour = 8.5, brightness = 2.83, ambient = rgb(156, 163, 178), outdoor = rgb(179, 191, 209), shiftTop = rgb(238, 240, 248), exposure = 0.12, density = 0.3, haze = 0.8, glare = 0.1, atmo = rgb(222, 224, 226), decay = rgb(196, 198, 204), bloom = 0.2, rays = 0.02, tint = rgb(246, 248, 255), water = rgb(28, 46, 43), sat = 0.02, con = -0.09, soft = 0.45, cover = 0.72, fog = 0.55 },
	-- day: a light haze left over the far towers
	-- (27 Nov, owner: "the game still dont look like the tiktok video car game", TorqX midday: muted, warm-neutral,
	-- a pale hazy sky, crisp shadows against darker shade; was ambient 154,161,176, outdoor 177,188,206, atmo 222,228,236,
	-- decay 170,186,208, haze 1.5 (2.3 tuned live: 2.8 read as fog), sat 0.06, soft 0.35, cover 0.6: a bright blue, shadowless, cartoon-clear noon)
	-- (31 Dec, judge: "flat light"; owner's list: soft shadows, colour grade) more sun, less light from everywhere, the shade cooler than the
	-- sun; was 13: 3.3, 136,134,136, 160,158,158, 0.06; 16.5: 2.7, 134,137,146, 156,160,172, shiftTop 255,230,196, 0.03;
	-- 17.3: 2.05, 148,155,172, 184,194,215; 18.3: 1.9, 148,146,166, 186,182,200
	{ hour = 13, brightness = 3.7, ambient = rgb(108, 111, 120), outdoor = rgb(134, 140, 154), shiftTop = rgb(255, 246, 232), exposure = 0.04, density = 0.27, haze = 0.55, glare = 0.3, atmo = rgb(226, 222, 214), decay = rgb(168, 176, 188), bloom = 0.25, rays = 0.04, tint = rgb(255, 251, 244), water = rgb(24, 44, 40), sat = -0.02, con = 0.02, soft = 0.22, cover = 0.45, fog = 0.2 },
	-- afternoon, warming
	-- (27 Nov, owner: "get close to that game reference", TorqX: a strong low sun against darker shade, glow toward the
	-- sun) the sun is stronger and the shade fill lower from here on, so lit and shaded sides read apart
	{ hour = 16.5, brightness = 3.8, ambient = rgb(104, 109, 122), outdoor = rgb(144, 153, 172), shiftTop = rgb(255, 236, 214), exposure = 0.04, density = 0.22, haze = 0.5, glare = 0.3, atmo = rgb(234, 218, 200), decay = rgb(156, 164, 176), bloom = 0.3, rays = 0.14, tint = rgb(255, 246, 232), water = rgb(26, 44, 41), sat = 0.08, con = 0.02, soft = 0.22, cover = 0.52, fog = 0.35, offset = 0.15 },
	-- the sunset look (owner, 2026-11-06, the Ghost Driver videos): a warm pink haze the far city fades
	-- into, the road ahead clear, a soft filmic grade (with REAL: contrast +0.16, saturation -0.07), dark
	-- contact shadows, few clouds so the sky's own show
	-- (27 Nov, TorqX reference, tuned live facing the sun on Thitsar Road: was brightness 2.55, ambient 207,195,207,
	-- outdoor 252,238,240, glare 0.25: the shade fill was near white, so walls blew out and everything looked flat)
	-- (27 Dec, owner: "they think its real life"; measured in a Play) the pink cast on asphalt, tyres and grey walls came from the
	-- AIR: haze, glare and the decay colour are mirrored by every surface. Real evenings: the sun warm, the shade cool from the
	-- blue sky. Was ambient 183,161,166, outdoor 224,197,193, haze 1.5, glare 1.3, atmo 248,204,170, decay 186,140,140, con 0.08
	-- (27 Dec: 3.26 -> 2.05: a low sun shines straight onto walls, white ones (Myanmar Plaza, the menu city) burnt out)
	{ hour = 17.3, brightness = 2.6, ambient = rgb(98, 107, 128), outdoor = rgb(134, 146, 174), shiftTop = rgb(255, 214, 184), exposure = 0.22, density = 0.09, haze = 0.4, glare = 0.2, atmo = rgb(236, 216, 196), decay = rgb(150, 158, 172), bloom = 0.56, rays = 0.26, tint = rgb(255, 249, 241), water = rgb(40, 47, 50), sat = 0.09, con = 0.03, soft = 0.12, cover = 0.3, offset = 0.18, fog = 0.4, cloud = rgb(255, 200, 175) },
	-- golden hour / sunset: warm, long shadows (the sun just above the sea: see sunClock)
	{ hour = 18.3, brightness = 2.1, ambient = rgb(114, 115, 138), outdoor = rgb(148, 147, 170), shiftTop = rgb(255, 170, 120), exposure = 0.45, density = 0.1, haze = 0.5, glare = 0.3, atmo = rgb(244, 206, 178), decay = rgb(142, 144, 164), bloom = 0.5, rays = 0.24, tint = rgb(255, 244, 232), water = rgb(36, 45, 54), sat = 0.11, con = 0.03, soft = 0.12, cover = 0.3, offset = 0.2, fog = 0.4, cloud = rgb(255, 176, 150) },
	-- (1 Jan 2027, judge 5: a lilac band over the horizon and house walls lit from nowhere; was atmo 160,160,192, decay 114,104,112, ambient
	-- 88,91,101, outdoor 99,103,116, and the night 82,84,92 / 92,94,104)
	-- the lamps just on. (31 Dec, seen in a Play) the night sky is already black from 19.4 (NIGHT_SKY_FROM), but the light was still
	-- navy (ambient 96,108,148, outdoor 116,132,182, atmo 62,86,152): white walls and cars turned lilac under a black sky. Now the
	-- night's own neutral light, a little brighter and cooler
	{ hour = 19.4, brightness = 0.8, ambient = rgb(74, 76, 85), outdoor = rgb(83, 86, 98), shiftTop = rgb(122, 121, 122), exposure = 0.38, density = 0.2, haze = 0.45, glare = 0, atmo = rgb(74, 75, 86), decay = rgb(42, 42, 48), bloom = 0.35, rays = 0, tint = rgb(252, 249, 252), water = rgb(14, 24, 36), sat = 0.08, con = 0.05, fog = 0.3 },
	table.freeze(with(R_NIGHT, 21)),
}
-- the realistic grade laid over RIVIERA_KEYS (see DayCycle.start)
local REAL = table.freeze({ sat = 0.16, con = 0.05, density = 0.08, hazeMin = 0.4, brightness = 0.92, shade = 0.18 })

-- On the Riviera the sun follows a stretched evening clock, so the golden hour and the blue hour
-- last (in Roblox the sun sets at 18:00 and it is dark by 18:40): game hour -> sun clock
-- (26 Dec: Roblox dyes the sky purple from 18:40 to 21:30, so the sun clock jumps over those hours.
-- 30 Dec: it is purple from 18:15 already, seen at The Central: the jump comes with the change to the night sky at 19.4)
local SUN_CLOCK = { { 0, 0 }, { 16.5, 16.5 }, { 17.6, 16.92 }, { 18.3, 17.5 }, { 19.39, 18.1 }, { 19.4, 21.7 }, { 20.9, 22.4 }, { 24, 24 } }
local function sunClock(hour: number): number
	for i = 2, #SUN_CLOCK do
		local a, b = SUN_CLOCK[i - 1], SUN_CLOCK[i]
		if hour <= b[1] then
			return a[2] + (b[2] - a[2]) * (hour - a[1]) / (b[1] - a[1])
		end
	end
	return hour
end
-- the Riviera's skyboxes (ReplicatedStorage.RivieraSkies: Day, Dusk, Night; Creator Store skies,
-- only their textures kept, 2026-11-02), picked by the hour
-- (the clear blue Day sky also makes the navy blue hour and night once the sun is down: the
-- Night box is near black, kept for later)
local NIGHT_SKY_FROM, NIGHT_SKY_TO = 19.4, 4.6 -- (from: the sun clock is past the purple hours)
-- What a car's mirrors show: the street behind, photographed in our own city (27 Dec; a real reflection of the street is not
-- possible). Parts with the tag MirrorFace carry the picture, mirrored by their own faces (tools/lambo/CabinPlace)
local CollectionService = game:GetService("CollectionService")
local MIRROR = { Day = 128016283553022, Sunset = 88147812289212, Dusk = 88147812289212, Night = 126257679177826 }
local mirrorNow = "rbxassetid://" .. MIRROR.Day
local function mirrorLook(name: string)
	local id = "rbxassetid://" .. (MIRROR[name] or MIRROR.Day)
	if id ~= mirrorNow then
		mirrorNow = id
		for _, p: any in CollectionService:GetTagged("MirrorFace") do
			p.TextureID = id
		end
	end
end
CollectionService:GetInstanceAddedSignal("MirrorFace"):Connect(function(p: any)
	p.TextureID = mirrorNow
end)

local function rivieraSky(hour: number): string
	if hour >= 16.9 and hour < 19.4 then
		return "Sunset" -- (2026-11-06: big clouds lit from below, Creator Store model 135758030102263, only its 6 pictures kept)
	elseif hour >= 5 and hour < 6.8 then
		return "Dusk"
	elseif hour >= NIGHT_SKY_FROM or hour < NIGHT_SKY_TO then
		-- (27 Nov, night streetlights: every real Yangon night frame has a black sky, no navy, no stars) the near-black
		-- Night box once the blue hour has gone dark, back to Day before the dawn colours
		return "Night"
	end
	return "Day"
end
local SKY_FACES = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }
DayCycle.RIVIERA_X = 9000 -- east of this the camera is on the Riviera map
-- Yangon's day colours, laid over the Riviera's light from about 8:00 to 16:30 (faded in from 6:24 and out by
-- 17:36, so dawn and the sunset keep their colours); the sky's ambient fill drops to YANGON_SKY_FILL
local YANGON_DAY = table.freeze({
	outdoor = Color3.fromRGB(172, 164, 150),
	ambient = Color3.fromRGB(126, 122, 116),
	atmo = Color3.fromRGB(220, 222, 215),
	decay = Color3.fromRGB(210, 200, 180),
	tint = Color3.fromRGB(255, 250, 242),
	shiftTop = Color3.fromRGB(255, 246, 230),
})
local YANGON_SKY_FILL = 0.3
-- (27 Nov) daytime sun vs sky fill, measured in Play: noon keys x1.35 sun, outdoor fill -36 %, sky light -40 %
-- (26 Dec: ambient was -30 %. It only lights what no sky reaches: under a hotel's canopy or a car park the car was nearly
-- black at noon. It is lifted to SHADE_FILL now; open streets and their shadows look the same, measured side by side)
local SUN_PUNCH = table.freeze({ brightness = 0.35, outdoor = 0.36, exposure = -0.12, skyFill = 0.4 })
local SHADE_FILL = Color3.fromRGB(128, 126, 128)
-- (26 Dec, owner's rule: "the map must never be foggy") thinner air by day: noon was density 0.35, haze 2.3, and towers
-- 300 studs away were grey-blue. Now 0.28 / 1.75: the other side of Inya Lake shows, the far end still fades out.
-- The menu's camera (DayCycle.menuAir, set by Main) gets clear air: 0.2 / 0.7
local CLEAR = table.freeze({ density = 0.2, haze = 0.24 })
DayCycle.menuAir = -10
-- The late afternoon, about 16:55 to 18:05 (31 Dec, owner: "use the studies from the first tiktok video"): a golden sun low over the road,
-- blue shade, blue sky with lit clouds. Tuned live next to its frames: brightness 6 burnt out white walls, a sun redder than this made white cars pink
local GOLD = table.freeze({ brightness = 3.7, exposure = 0.12, density = 0.1, haze = 0.5, glare = 0.25, ambient = rgb(76, 88, 114), outdoor = rgb(90, 106, 142),
	shiftTop = rgb(255, 204, 112), atmo = rgb(255, 214, 160), decay = rgb(214, 150, 96) })
-- (29 Dec, beside real lanes at noon) a real one: pale sky, soft bright shade without blue, ours: deep blue sky, dark blue shade
local REAL_DAY = table.freeze({ brightness = 2.7, exposure = -0.05, density = 0.27, haze = 0.45, glare = 0.1,
	ambient = Color3.fromRGB(132, 131, 130), outdoor = Color3.fromRGB(120, 125, 135), atmo = Color3.fromRGB(190, 207, 230), decay = Color3.fromRGB(128, 156, 196) }) -- (1 Jan 2027, judge 5: "the day is washed out", sky 227,235,237; was brightness 3.3, exposure 0.12, haze 1.3, outdoor 134,133,132, atmo 236,237,238, decay 208,212,217)
-- (2 Jan 2027, owner: "our game need to match this much realism", two car clips of other Roblox games; the same shot tried in a Play)
-- what made theirs look filmed: one strong sun, shade nearly black and a little blue, clear air, contrast. Cinematic and photo mode
-- get all of it by day (FILM); driving gets darker shade only (DRIVE_SHADE), so the road and the cars ahead stay easy to see
local FILM = table.freeze({ brightness = 5, exposure = -0.1, density = 0.16, haze = 0.1, con = 0.16, sat = 0.02, ambient = rgb(40, 45, 52), outdoor = rgb(58, 68, 84),
	shiftTop = rgb(255, 226, 190), tint = rgb(255, 249, 240) })
local FILM_SKY = 0.35 -- Lighting.EnvironmentDiffuseScale in that look
local DRIVE_SHADE = table.freeze({ brightness = 3.9, con = 0.08, ambient = rgb(94, 97, 103), outdoor = rgb(100, 108, 122) })
local YANGON_LOOK = false -- owner, 2026-11-16: Riviera (Monaco) light in Yangon too; true brings the warm hazy look back
-- (2026-11-16, the street survey: Yangon's midday sky is pale and hazy, zenith about 150, 185, 220 with a near-white band
-- at the horizon, not deep blue) more haze over the day, less glare
local YANGON_DAY_N = table.freeze({ haze = 1.7, density = 0.32, glare = 0.05 })

-- the old map's grade (the place's ColorCorrection)
local BASE_SAT, BASE_CON = 0.02, 0.12
local function blend(k: any, want: any, part: number)
	if part < 0.01 then
		return
	end
	for key, v in want do
		if type(v) == "number" then
			local base = k[key] or (if key == "con" then BASE_CON else BASE_SAT)
			k[key] = base + (v - base) * part
		else
			k[key] = k[key]:Lerp(v, part)
		end
	end
end
local BASE_SOFT, BASE_COVER = 0.12, 0.48
local BASE_OFFSET = 0.12
local BASE_CLOUD = Color3.fromRGB(236, 238, 242)

local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

-- the light at an hour: the two keyframes round it, blended smoothly
local function sample(hour: number, keys: { Key }?): Key
	local KEYS = keys or KEYS
	local a, b = KEYS[#KEYS], KEYS[1]
	local ha, hb = a.hour - 24, b.hour
	for k = 1, #KEYS do
		local nk = KEYS[k % #KEYS + 1]
		local nh = if k == #KEYS then nk.hour + 24 else nk.hour
		if hour >= KEYS[k].hour and hour < nh then
			a, b, ha, hb = KEYS[k], nk, KEYS[k].hour, nh
			break
		end
	end
	local t = math.clamp((hour - ha) / math.max(hb - ha, 1e-3), 0, 1)
	t = t * t * (3 - 2 * t)
	return {
		hour = hour,
		brightness = lerp(a.brightness, b.brightness, t),
		ambient = a.ambient:Lerp(b.ambient, t),
		outdoor = a.outdoor:Lerp(b.outdoor, t),
		shiftTop = a.shiftTop:Lerp(b.shiftTop, t),
		exposure = lerp(a.exposure, b.exposure, t),
		density = lerp(a.density, b.density, t),
		haze = lerp(a.haze, b.haze, t),
		glare = lerp(a.glare, b.glare, t),
		atmo = a.atmo:Lerp(b.atmo, t),
		decay = a.decay:Lerp(b.decay, t),
		bloom = lerp(a.bloom, b.bloom, t),
		rays = lerp(a.rays, b.rays, t),
		tint = a.tint:Lerp(b.tint, t),
		water = a.water:Lerp(b.water, t),
		sat = lerp(a.sat or BASE_SAT, b.sat or BASE_SAT, t),
		con = lerp(a.con or BASE_CON, b.con or BASE_CON, t),
		soft = lerp(a.soft or BASE_SOFT, b.soft or BASE_SOFT, t),
		cover = lerp(a.cover or BASE_COVER, b.cover or BASE_COVER, t),
		offset = lerp(a.offset or BASE_OFFSET, b.offset or BASE_OFFSET, t),
		fog = lerp(a.fog or 0, b.fog or 0, t),
		cloud = (a.cloud or BASE_CLOUD):Lerp(b.cloud or BASE_CLOUD, t),
	}
end

-- photo mode can hold the time of day (nil: the shared clock)
DayCycle.override = nil :: number?

-- (2026-11-06) the start menu holds the sunset; playing eases over to the server's clock
local menuHeld = false
local menuLeft: number? = nil
function DayCycle.holdMenu(on: boolean)
	if on then
		menuHeld, menuLeft = true, nil
	elseif menuHeld then
		menuHeld, menuLeft = false, os.clock()
	end
end

-- the hour now (0 - 24), the same for everyone (unless a player sets their own in Settings)
function DayCycle.hour(): number
	if DayCycle.override then
		return DayCycle.override
	end
	-- Studio previews (Claude's lighting screenshots): a test script holds the hour
	local preview = workspace:GetAttribute("PreviewHour")
	if type(preview) == "number" and RunService:IsStudio() then
		return preview
	end
	local mine = LookFx.state.Time
	if type(mine) == "number" then
		return mine
	end
	local c = Config.DayCycle
	if menuHeld then
		return c.MenuHour
	end
	local zero = workspace:GetAttribute("DayZero")
	local now = workspace:GetServerTimeNow()
	local real = if type(zero) == "number"
		then ((now - zero) / 60 / c.CycleMinutes * 24 + c.ServerStartHour) % 24
		else (now / 60 / c.CycleMinutes * 24 + c.StartHour) % 24
	if menuLeft then
		local t = (os.clock() - menuLeft) / c.MenuBlend
		if t >= 1 then
			menuLeft = nil
		else
			local way = (real - c.MenuHour + 12) % 24 - 12 -- the short way round the clock
			return (c.MenuHour + way * t * t * (3 - 2 * t)) % 24
		end
	end
	return real
end

-- how much of the night it is: 1 from late evening to dawn, 0 through the day, smooth between
function DayCycle.night(hour: number?): number
	local h = hour or DayCycle.hour()
	local function ramp(a: number, b: number): number
		local t = math.clamp((h - a) / (b - a), 0, 1)
		return t * t * (3 - 2 * t)
	end
	if h < 12 then
		return 1 - ramp(5.6, 7.6) -- dawn
	end
	return ramp(17.8, 19.9) -- dusk
end

-- the part of the day, for the HUD
function DayCycle.phase(hour: number?): string
	local h = hour or DayCycle.hour()
	if h >= 5 and h < 9 then
		return "MORNING"
	elseif h >= 9 and h < 17 then
		return "DAY"
	elseif h >= 17 and h < 19.6 then
		return "SUNSET"
	elseif h >= 19.6 and h < 21 then
		return "EVENING"
	end
	return "NIGHT"
end

-- (24 Dec 2026) low-end phones draw no shadows, so no roof kept the sun out: every floor indoors was white at noon.
-- Inside a building (on foot, or in a slow or parked car) the sun is turned down, as the roof would do: a roof overhead and something on at least
-- three of four sides (a flyover, an awning or a bus shelter is open on two).
local SIDES = { Vector3.new(150, 55, 0), Vector3.new(-150, 55, 0), Vector3.new(0, 55, 150), Vector3.new(0, 55, -150) }
DayCycle.inside = false -- (the upgrade screen's own room says so itself)
local function underRoof(cam: Camera): boolean
	if DayCycle.inside then
		return true
	elseif Lighting.GlobalShadows then
		return false
	end
	-- (a driver has no walking character: the car is found by its name)
	local me = Players.LocalPlayer
	local cars = workspace:FindFirstChild("PlayerCars")
	local car = cars and cars:FindFirstChild(me.Name)
	local root = car and (car :: Model).PrimaryPart
	if not me.Character and root and root.AssemblyLinearVelocity.Magnitude > 20 then
		return false
	end
	local at = cam.CFrame.Position
	local hit = workspace:Raycast(at, Vector3.new(0, 80, 0))
	local roof = hit and hit.Instance
	if not roof or not roof:IsA("BasePart") or roof.Transparency >= 0.5 or roof.Material == Enum.Material.Glass then
		return false
	end
	local n = 0
	for _, d in SIDES do
		if workspace:Raycast(at, d) then
			n += 1
		end
	end
	return n >= 3
end

-- (24 Dec 2026, the gems hall) the street's night exposure (+0.66) blew a lit hall out to white. A model in the map's
-- Interiors folder with the attributes LitRoom (its size) and LitAt (its middle) keeps shop light inside at every hour.
local ROOM = { exposure = -0.06, ambient = Color3.fromRGB(78, 77, 78), outdoor = Color3.fromRGB(91, 90, 90) }
local function litRoom(at: Vector3): boolean
	local map = Config.mapRoot()
	local all = map and map:FindFirstChild("Interiors")
	for _, m in (if all then all:GetChildren() else {}) do
		local size, mid = m:GetAttribute("LitRoom"), m:GetAttribute("LitAt")
		if typeof(size) == "Vector3" and typeof(mid) == "CFrame" then
			local p = mid:PointToObjectSpace(at)
			if math.abs(p.X) < size.X / 2 and math.abs(p.Y) < size.Y / 2 and math.abs(p.Z) < size.Z / 2 then
				return true
			end
		end
	end
	return false
end

function DayCycle.start()
	if not Config.DayCycle.Enabled then
		return
	end
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	local rays = Lighting:FindFirstChildOfClass("SunRaysEffect")
	local grade: ColorCorrectionEffect? = nil
	for _, c in Lighting:GetChildren() do
		if c:IsA("ColorCorrectionEffect") and c.Name ~= "WeatherGrade" then
			grade = c
		end
	end
	local acc = math.huge
	local lastNight = -1
	local w = 0
	local seat = 0 -- 1 in the driver's seat
	local film = 0 -- 1 with the cinematic look by day
	local indoors = 0 -- 0 outside .. 1 under a roof (no shadows only)
	local lit = 0 -- 0 .. 1 in a lit room at night
	-- the place's own sky (the old map) and the Riviera's three
	local sky = Lighting:FindFirstChildOfClass("Sky")
	local baseSky: { [string]: any } = {}
	if sky then
		for _, f in SKY_FACES do
			baseSky[f] = (sky :: any)[f]
		end
		baseSky.MoonAngularSize = sky.MoonAngularSize
		baseSky.StarCount = sky.StarCount
		baseSky.SunAngularSize = sky.SunAngularSize
	end
	local skies = ReplicatedStorage:FindFirstChild("RivieraSkies")
	local skyNow = "base"
	local function setSky(name: string)
		if name == skyNow or not sky then
			return
		end
		local src = if name == "base" then nil else (skies and skies:FindFirstChild(name))
		if name ~= "base" and not src then
			return
		end
		skyNow = name
		for _, f in SKY_FACES do
			(sky :: any)[f] = if src then (src :: any)[f] else baseSky[f]
		end
		sky.MoonAngularSize = if src then 7 else baseSky.MoonAngularSize
		sky.StarCount = if src then 0 else baseSky.StarCount -- (27 Nov: no stars over Yangon; 28 Dec: nor white dots in the evening sky)
		sky.SunAngularSize = if name == "Sunset" then 5 elseif src then 4 else baseSky.SunAngularSize -- (30 Dec: was 9 and Roblox's own 21, a white plate with a cut-out edge; the real one is half a degree plus its glow)
		-- (28 Dec) one side that failed to download (seen: HTTP 502) left Roblox's own blue sky for the whole visit: ask again
		if src then
			task.spawn(function()
				for try = 1, 6 do
					task.wait(8 * try)
					local bad = {}
					for _, f in SKY_FACES do
						if ContentProvider:GetAssetFetchStatus((src :: any)[f]) == Enum.AssetFetchStatus.Failure then
							table.insert(bad, f)
						end
					end
					if skyNow ~= name or #bad == 0 then
						return
					end
					for _, f in bad do
						(sky :: any)[f] = ""
					end
					task.wait(0.5)
					if skyNow ~= name then
						return
					end
					for _, f in bad do
						(sky :: any)[f] = (src :: any)[f]
					end
				end
			end)
		end
	end
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		-- the light needs a few updates a second, the sun too: moved every frame, Roblox draws every shadow again every
		-- frame (26 Dec, measured: 492 shadow draws a frame, 31 when it stands still); a step is 0.1 degree
		if acc < 0.25 then
			return
		end
		acc = 0
		local hour = DayCycle.hour()
		Lighting.ClockTime = hour + (sunClock(hour) - hour) * w
		-- (28 Dec, owner: "it must look identical to real life") Yangon's real December sun: 50 degrees up at noon, in the south (+Z),
		-- so fronts have a lit and a shaded side. At 30 it stood 80 degrees up: no side shadows, every wall flat. Dusk to dawn as before
		local high = math.clamp(math.min((hour - 5.2) / 1.6, (16.9 - hour) / 1.4), 0, 1)
		Lighting.GeographicLatitude = 30 + 30 * high * w
		local k = sample(hour)
		-- on the Riviera map its own light (blended over 1500 studs so it never pops)
		local cam = workspace.CurrentCamera
		w = if cam then math.clamp((cam.CFrame.Position.X - (DayCycle.RIVIERA_X - 1500)) / 1500, 0, 1) else 0
		local look = LookFx.state
		local skyName = if w >= 0.5 then rivieraSky(hour) else "base"
		-- (2026-11-16, the street survey) Yangon's day sky is pale and hazy, not the Riviera's deep blue: its own box
		-- (tools/yangon/city/yangon_sky.py, RivieraSkies.YangonDay) wherever the camera is in Yangon
		-- (owner, 2026-11-16: "so foggy i felt like monaco lighting was better") Yangon uses the Riviera light: YANGON_LOOK off
		if YANGON_LOOK and skyName == "Day" and cam and Config.isYangonAt(cam.CFrame.Position) and skies and skies:FindFirstChild("YangonDay") then
			skyName = "YangonDay"
		end
		setSky(skyName)
		mirrorLook(skyName)
		local picture = skies and skies:FindFirstChild(skyName)
		local painted = picture ~= nil and picture:GetAttribute("Painted") == true
		if sky then
			sky.CelestialBodiesShown = true
		end
		if w > 0 then
			local r = sample(hour, RIVIERA_KEYS)
			-- (owner, 2026-11-03: "the game look a little bit like an arcade game, I want it to feel
			-- very realistic") a photographic grade over the Riviera's light: colours a little muted
			-- (the bright pastels and the deep-blue sky read as cartoon), firmer contrast, deeper
			-- shade (less flat ambient fill), a real distance haze so far streets fade into the air,
			-- and a softer bloom
			r.sat = (r.sat or BASE_SAT) - REAL.sat
			r.con = (r.con or BASE_CON) + REAL.con
			r.density += REAL.density
			r.haze = math.max(r.haze, REAL.hazeMin)
			r.bloom, r.rays, r.glare = glareAt(hour)
			r.brightness *= REAL.brightness
			local shade = REAL.shade * (1 - DayCycle.night(hour)) -- (deeper shade is for daylight; at night it only blacks out)
			r.ambient = r.ambient:Lerp(Color3.new(0, 0, 0), shade)
			r.outdoor = r.outdoor:Lerp(Color3.new(0, 0, 0), shade * 0.6)
			for key, v in r do
				local base = (k :: any)[key]
				if typeof(v) == "Color3" then
					(k :: any)[key] = base:Lerp(v, w)
				elseif type(v) == "number" and key ~= "hour" then
					(k :: any)[key] = base + (v - base) * w
				end
			end
		end
		-- Yangon's daylight (owner, 2026-11-16: "Warm the Yangon daylight"): the Riviera keys made every white
		-- render pale blue there (sky fill and a blue haze); real Yangon is warm and hazy, whites neutral in sun
		-- and grey in shade (tools/yangon/Swatches.luau + PlayLight.luau measured it)
		local wy = if YANGON_LOOK and cam and Config.isYangonAt(cam.CFrame.Position) then 1 else 0
		local mid = math.clamp(math.min((hour - 6.4) / 1.6, (17.6 - hour) / 1.1), 0, 1) * wy
		if mid > 0 then
			for key, v in YANGON_DAY do
				(k :: any)[key] = ((k :: any)[key] :: Color3):Lerp(v, mid)
			end
			for key, v in YANGON_DAY_N do
				local base = (k :: any)[key] :: number
				(k :: any)[key] = base + (v - base) * mid
			end
		end
		-- (27 Nov, owner: "the shadows on the cars arent showing") real daylight is a strong sun over a weak sky fill;
		-- the keys' sky fill was so high that every shadow washed out (a 30-stud test pillar cast none you could see).
		-- In full day the sun gets stronger and the sky fill weaker, so cars, people and poles have real shadows.
		local sunUp = math.clamp(math.min((hour - 7) / 1.5, (17.5 - hour) / 1), 0, 1)
		if sunUp > 0 then
			k.brightness *= 1 + SUN_PUNCH.brightness * sunUp
			k.outdoor = k.outdoor:Lerp(Color3.new(0, 0, 0), SUN_PUNCH.outdoor * sunUp)
			k.ambient = k.ambient:Lerp(SHADE_FILL, sunUp)
			k.exposure += SUN_PUNCH.exposure * sunUp
			k.density *= 1 - CLEAR.density * sunUp
			k.haze *= 1 - CLEAR.haze * sunUp
		end
		local noon = math.clamp(math.min((hour - 7) / 1.5, (16.5 - hour) / 2), 0, 1) * w
		if noon > 0 then
			for key, v in REAL_DAY do
				local base = (k :: any)[key]
				if type(v) == "number" then
					(k :: any)[key] = base + (v - base) * noon
				else
					(k :: any)[key] = base:Lerp(v, noon)
				end
			end
		end
		local gold = math.clamp(math.min((hour - 16.2) / 0.7, (18.7 - hour) / 0.6), 0, 1) * w
		if gold > 0 then
			for key, v in GOLD do
				local base = (k :: any)[key]
				if type(v) == "number" then
					(k :: any)[key] = base + (v - base) * gold
				else
					(k :: any)[key] = base:Lerp(v, gold)
				end
			end
		end
		-- (not in the rain: there is no hard sun then)
		local clear = sunUp * (1 - gold) * w * (1 - Weather.level())
		film += ((if LookFx.photo then clear else 0) - film) * 0.5
		blend(k, DRIVE_SHADE, clear * (1 - film) * (1 - seat)) -- (the cabin keeps its light)
		blend(k, FILM, film)
		if cam then
			indoors += ((if sunUp > 0 and underRoof(cam) then 1 else 0) - indoors) * 0.4
			if indoors > 0.02 then
				k.brightness *= 1 - 0.85 * indoors
				k.outdoor = k.outdoor:Lerp(Color3.new(0, 0, 0), 0.35 * indoors)
			end
			local dark = 1 - sunUp
			lit += ((if dark > 0 and litRoom(cam.CFrame.Position) then dark else 0) - lit) * 0.4
			if lit > 0.02 then
				k.exposure += (ROOM.exposure - k.exposure) * lit
				k.ambient = k.ambient:Lerp(ROOM.ambient, lit)
				k.outdoor = k.outdoor:Lerp(ROOM.outdoor, lit)
				k.brightness *= 1 - 0.85 * lit
			end
		end
		-- (27 Dec) from the driver's seat a real camera opens up: the street nearly white, the roof nearly black
		seat += ((if Players.LocalPlayer:GetAttribute("DriverView") and not LookFx.photo then 1 else 0) - seat) * 0.5
		k.exposure += Config.Camera.InteriorLight * seat * math.max(sunUp, 0.8 * (1 - DayCycle.night(hour))) -- (evening too: it stayed gloomy at 17:00)
		if LookFx.photo then
			-- (27 Dec, three judges: "the car is lit evenly in front of a black street") a photo at night lives from the lamps
			local n = 0.5 * DayCycle.night(hour)
			k.ambient = k.ambient:Lerp(Color3.new(0, 0, 0), n)
			k.outdoor = k.outdoor:Lerp(Color3.new(0, 0, 0), n)
		end
		local diffuse = if look.Ambient == "High" or LookFx.photo then 1 else Config.Look.AmbientLow
		diffuse += (1 - diffuse) * DayCycle.night(hour) -- (26 Dec) it dims the sky picture too: a phone's night sky was pure black
		Lighting.EnvironmentDiffuseScale = diffuse * (1 - (1 - YANGON_SKY_FILL) * mid) * (1 - SUN_PUNCH.skyFill * sunUp)
		if film > 0.01 then
			Lighting.EnvironmentDiffuseScale += (FILM_SKY - Lighting.EnvironmentDiffuseScale) * film
		end
		-- from high up (the menu's circle over the plaza, photo mode) the street haze lay over the whole city like blue fog
		local high = if cam then math.clamp((cam.CFrame.Position.Y - 220) / 200, 0, 1) else 0
		k.haze *= 1 - 0.52 * high
		k.density *= 1 - 0.26 * high
		if os.clock() - DayCycle.menuAir < 3 then
			k.haze *= 0.4
			k.density *= 0.72
		end
		if Config.Render37.On and Config.Render37.Fill then
			Render37Data.fill(k, Lighting.GlobalShadows, math.max(indoors, lit)) -- (phones ignore OutdoorAmbient)
		end
		Lighting.Brightness = k.brightness
		Lighting.Ambient = k.ambient
		-- (owner, 2026-11-21: "too grainy, I want it very smooth") Roblox draws soft shadow edges with a dither, which
		-- reads as grain: keep the edges crisp
		Lighting.ShadowSoftness = math.min(k.soft or BASE_SOFT, 0.08)
		Lighting.ColorShift_Top = k.shiftTop
		if bloom and bloom.Parent then
			bloom.Intensity = k.bloom
			bloom.Threshold = BLOOM_FROM_DAY + (BLOOM_FROM_NIGHT - BLOOM_FROM_DAY) * DayCycle.night() -- (26 Dec) lamp light on road paint glowed like neon tubes
		end
		if rays and rays.Parent then
			rays.Intensity = k.rays
		end
		if grade and grade.Parent then
			grade.TintColor = k.tint
			grade.Saturation = (k.sat or BASE_SAT) + look.Saturation
			grade.Contrast = (k.con or BASE_CON) + look.Contrast
		end
		workspace.Terrain.WaterColor = k.water
		local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
		if atmo then
			atmo.Glare = k.glare
			atmo.Offset = k.offset or BASE_OFFSET
		end
		LookFx.setFog(k.fog or 0, k.atmo:Lerp(Color3.new(1, 1, 1), 0.3))
		-- how many windows are lit: most through the evening, fewer after midnight
		local share = if hour >= 12 then 0.2 elseif hour < 0.5 then 0.2 elseif hour < 3 then 0.2 - (hour - 0.5) / 2.5 * 0.1 else 0.1 -- (29 Dec: 0.45; real blocks 5 to 24%)
		WorldFx.setWindowShare(share)
		-- lit windows and street lamps follow the night
		local n = DayCycle.night(hour)
		if math.abs(n - lastNight) > 0.04 or (n == 0 and lastNight ~= 0) or (n == 1 and lastNight ~= 1) then
			lastNight = n
			BuildingSkin.setNight(n)
			WorldFx.setDaylight(1 - n)
		end
		-- haze, exposure and the outdoor light go through Weather, which adds the rain on top; clouds
		-- are white and lighter by day, dark and fuller at night
		Weather.setBaseLighting({
			cloudColor = (k.cloud or BASE_CLOUD):Lerp(Color3.fromRGB(38, 40, 48), n),
			-- (27 Dec) the day sky picture has its own clouds (tools/sky/sky_real.py): Roblox's moving ones only come with rain
			cover = if painted then 0 else (k.cover or BASE_COVER) + 0.06 * n,
			density = k.density,
			haze = k.haze,
			atmoColor = k.atmo,
			decay = k.decay,
			exposure = k.exposure + look.Brightness,
			outdoor = k.outdoor,
		})
	end)
end

return DayCycle
