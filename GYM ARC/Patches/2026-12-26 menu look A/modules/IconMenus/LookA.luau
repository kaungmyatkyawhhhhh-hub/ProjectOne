-- IconMenus.LookA (27 Dec 2026): the calm look on our own metal. Switch: Config/GlowUI IconLookA; off = nobody reads this file and everything is as before.
-- The owner, 26 Dec: "Use A", then about its flat colours: "These colourings are bad. The 2nd pic's colouring and gradients & textures are better" (2nd = the live game).
-- So the brushed gold, the dark steel, the gold rims and the green metal are Paint's own, untouched. New here: real pictures, strong condensed capitals (Oswald, built into
-- Roblox), a soft light behind a picture instead of a weight plate, and only the picked card and the best thing have a bright rim.
-- It changes Paint's table (Look) and gives it a few hands (Hands). It asks for nothing itself: Paint, IconMenus and Dress all read it through Paint.
local A = {}
local OUT = "#12151C"
function A.Look(L)
	L.Things.TopAdvent, L.Things.Me = "reward", "best"
	L.Tab.word = OUT
	L.Window = { "#262A35", "#14161D" }
	L.Calm = { rim = 0.42, pool = 0.34, size = 1.5, rubber = 0.45 } -- rim of a plain card, the soft light behind a picture (how strong, how big), how clear the rubber of the window is
	L.Edge = { card = 1, dim = 0.22, button = 0.45 }
	L.Line = { card = 3, window = 4, button = 2.6, tab = 2.6 }
	-- Em: how big a letter is drawn against the old ones (Oswald's capitals are taller, its words 13 % narrower); Line: one line of it is 1.482 high
	L.Letters = { Family = "rbxasset://fonts/families/Oswald.json", Weight = Enum.FontWeight.Bold, Line = 1.482 * 0.92, Top = -0.084, Middle = -0.035, Edge = 0.05, Least = 15, Pad = 0, High = 0.86, ButtonHigh = 0.98 }
	L.Wide = { Best = 1.83, Auras = 2.58, Boosts = 2.97, Packs = 2.55, Bag = 1.58, Bars = 2.07, Ranks = 2.57, Gifts = 2.1, Workout = 3.74, Days = 1.97, Prizes = 2.64, Climb = 2.39, Present = 3.29, Other = 0.52 }
	-- colours that words ask for -> what they get: numbers of money stay yellow, everything else is white or a quiet grey
	L.Words = { ffd84a = "#FFD257", ffb35c = "#DFE4EC", ["8fd0ff"] = "#FFFFFF", c3c8d2 = "#BFC7D4", ["9fd8ff"] = "#FFFFFF" }
	L.Deep = false
	L.Well, L.Track = { "#141821", "#212734" }, "#566074" -- an empty bar is a bar, not a hole: a lighter dip with a steel edge
	return L
end

-- the short texts are capitals; a sentence stays a sentence. Marks (<b>, &amp;) stay as they are
function A.Caps(text: string): string
	if #string.gsub(text, "<[^>]*>", "") > 40 or not string.find(text, "%l") then return text end
	return (string.gsub("<>" .. text, "(<[^>]*>)([^<]*)", function(tag, rest)
		return (if tag == "<>" then "" else tag) .. string.gsub(rest, "(&?)(%a+)(;?)", function(a, word, b) return a .. (if a ~= "" and b ~= "" then word else string.upper(word)) .. b end)
	end))
end

-- the hands that draw. t = { plate, New, WHITE }
function A.Hands(M, t)
	function M.Cross(face) -- (a clean white cross, no black one behind it)
		for _, turn in ipairs({ 45, -45 }) do
			local bar = t.New("Frame", { Name = "Cross", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(28, 6.5), Rotation = turn }, face)
			t.plate(bar, "Bar", 1, 0, 0, 0, 0, t.WHITE)
		end
	end
end
return A
