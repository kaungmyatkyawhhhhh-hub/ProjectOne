-- Plants.luau (26 Dec 2026): faults put in on purpose, to prove that CityCheck.luau catches them. They live only inside the run:
-- a script fault goes into the copy for the test and is put back with everything else, a place fault is undone before the Play.
--   Go(kit, "SHORT", { plant = "short" })    Go(kit, "FULL", { plant = "full" })    or one name
-- Each one must turn its own row (row = ...) to FAIL with the words in `says`; city_check.py counts them. A new row in the check = a new fault here.
local P = {}
P.faults = {
	-- a test setting left in the place: the live game would stand at 9 pm for ever
	leftover = { row = "place", says = "PreviewHour", place = function() workspace:SetAttribute("PreviewHour", 21) end, undo = function() workspace:SetAttribute("PreviewHour", nil) end },
	-- the Shop button of the driving screen stands outside the screen
	offscreen = { row = "hud", says = "Shop: it is off the screen", script = "client/UI", old = 'tile("shop", "Shop", 3,', new = 'tile("shop", "Shop", 30,' },
	-- one page of MORE opens nothing
	deadbutton = { row = "screens", says = "Leaderboard opens nothing", script = "client/MenuPages", old = 'name = "Leaderboard", line = "Speed and drift", go = function()', new = 'name = "Leaderboard", line = "Speed and drift", go = function() if true then return end' },
	-- a script error behind a page that still looks right
	scripterror = { row = "errors", says = "MenuPages", script = "client/MenuPages", old = 'local win = M.window("HOUSES")', new = 'local win = M.window("HOUSES") task.spawn(function() local t: any = nil t.x = 1 end)' },
	-- Roblox sends every receipt more than once: paid out twice
	paidtwice = { row = "buy", says = "the same receipt again gave $40000 more", script = "server/Store", old = "if table.find(d.Receipts, pid) then", new = "if false then" },
	-- the level is not written into the save
	lostlevel = { row = "save", says = "Level was", script = "server/PlayerData", old = "Level = profile.Level,\n		XP = profile.XP,\n		LastDaily", new = "XP = profile.XP,\n		LastDaily" },
	-- a sound number that does not exist: the game quietly plays its built-in sound instead
	lostsound = { row = "sound", says = "UICash did not load", script = "shared/ConfigSounds", old = 'UICash = "rbxassetid://133517145681997"', new = 'UICash = "rbxassetid://1"' },

	-- FULL: a crate that takes the money twice, nobody gets a car after the lockup, the low-end mode that never starts
	cratetwice = { row = "crates", says = "crate took", script = "server/Crates", old = 'PlayerData.addCash(player, -cost, "Shop"', new = 'PlayerData.addCash(player, -cost * 2, "Shop"' },
	nocar = { row = "robbery", says = "no car of his own on the street after the lockup", script = "server/Crime", old = "ctx.startSpawn(player)", new = "ctx.startSpawn()" }, -- (a real fault: live in versions 2833 and 2837)
	neverlow = { row = "weak phone", says = "the low-end mode did not switch on", script = "client/LowEnd", old = "	LowEnd.on = on\n", new = "	LowEnd.on = false\n" },
	-- (the first drive's delivery pays nothing: also every other delivery)
	nopay = { row = "first drive", says = "paid nothing", script = "server/Activities", old = "PlayerData.addCash(player, cash)", new = "" },
}
P.lists = {
	short = { "leftover", "offscreen", "deadbutton", "scripterror", "paidtwice", "lostlevel", "lostsound" },
	full = { "nopay", "cratetwice", "nocar", "neverlow", "lostlevel" },
}
return P
