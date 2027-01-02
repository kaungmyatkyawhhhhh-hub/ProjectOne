--[[
	Render37Data (shared, 2 Jan 2027): the numbers and sums of the rendering round, without any other module, so DayCycle can ask it.
	Everything hangs on Config.Render37 (On = false: the game is as before). What and why: build/swarm37/render/RENDER.md
	Test outside Roblox: python build/swarm37/render/code/test_render37.py
]]
local D = {}

-- the six pictures of each sky, cut from real HDR skies (Poly Haven, CC0). Empty = not uploaded yet: the old sky stays
D.Skies = {
	Day = { Bk = "", Dn = "", Ft = "", Lf = "", Rt = "", Up = "" }, -- faces/noon_*.png
	Sunset = { Bk = "rbxassetid://106266946573112", Dn = "rbxassetid://135705121927758", Ft = "rbxassetid://134714141064673", Lf = "rbxassetid://109120564352613", Rt = "rbxassetid://84611710621980", Up = "rbxassetid://123842394101004" }, -- faces/sunset_*.png
}

-- how much of what a device gets, by quality level. Low = nothing that costs a frame: 0 everywhere
-- feet = dark patches under poles, trees and tagged props; wet = lamp streaks of cars on a wet road; speed = streaks beside the road;
-- wires = thin wires looked at per frame
D.Tiers = {
	Low = { feet = 0, wet = 0, speed = 0, wires = 0 },
	Medium = { feet = 10, wet = 4, speed = 6, wires = 12 },
	High = { feet = 16, wet = 8, speed = 10, wires = 24 },
	Ultra = { feet = 24, wet = 12, speed = 12, wires = 40 },
}
function D.tier(level)
	return D.Tiers[level] or D.Tiers.Low
end

-- Roblox leaves OutdoorAmbient out when GlobalShadows is off (its own page says so): phones got only the darker Ambient, by day and
-- by night. This much of the way from Ambient to OutdoorAmbient under the open sky
D.FILL = 0.7
-- k = DayCycle's light of this moment, covered = 0 outside .. 1 under a roof or in a lit room
function D.fill(k, shadows, covered)
	if not shadows then
		k.ambient = k.ambient:Lerp(k.outdoor, D.FILL * (1 - math.clamp(covered, 0, 1)))
	end
end

-- A wire thinner than a pixel breaks into crawling dots (phones have no edge smoothing). It is drawn one pixel wide and as much
-- see-through as it is too wide: the same darkness, no dots. high = the screen's height in pixels, fov = degrees from top to bottom.
-- Gives the width in studs and how solid it is, 0..1
D.PIXEL = 1.1
function D.wire(width, dist, high, fov)
	local pixel = 2 * dist * math.tan(math.rad(fov) / 2) / high * D.PIXEL
	if width >= pixel then
		return width, 1
	end
	return pixel, math.max(width / pixel, 0.12)
end

-- how long a still speck looks at this speed: a film camera's open shutter, 1/48 s, twice, or it is lost on a small screen
D.SHUTTER = 2 / 48
function D.streak(speed)
	return math.clamp(speed * D.SHUTTER, 1.5, 11)
end

-- a car's lamps on a wet road: how long the streak is towards you, how wide at the car, how strong (0 = none).
-- wet, night 0..1, d = studs to the camera. Only on a really wet road (the owner refused red patches on a dry one, 29 Dec)
D.WET_FROM, D.NEAR, D.FAR = 0.3, 18, 190
function D.carStreak(d, wet, night, head, brake)
	if wet <= D.WET_FROM or night <= 0 or d <= D.NEAR or d >= D.FAR then
		return 0, 0, 0
	end
	local k = math.min(1, (d - D.NEAR) / 14, (D.FAR - d) / 60) * (wet - D.WET_FROM) / (1 - D.WET_FROM) * night
	local base = 0.26
	if head then
		base = 0.3
	elseif brake then
		base = 0.42
	end
	return math.min(d * 0.5, 34), 1.1 + d * 0.006, base * k
end

return D
