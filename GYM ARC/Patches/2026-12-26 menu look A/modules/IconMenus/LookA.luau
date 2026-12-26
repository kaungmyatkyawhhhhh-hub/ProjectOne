-- IconMenus.LookA (26 Dec 2026, the owner: "Use A"): the calm flat look. Switch: Config/GlowUI IconLookA; off = nobody reads this file and everything is as before.
-- What it is: flat blue-grey cards with a dark edge and one darker lip, ONE gold title bar, strong condensed capitals (Oswald, built into Roblox), gold only for the bar,
-- the picked card and the best thing, green = go, red = close. No weight plate, brushed steel, rubber, glow or light sweeping over buttons.
-- It gives Paint another table (Look) and other hands (Hands). It asks for nothing itself: Paint, IconMenus and Dress all read it through Paint.
local A = {}
local OUT = "#0D0F13"
local STEEL = { "#5E697D", "#566073", "#3C4453" } -- light (top), main (bottom), lip
function A.Look(L)
	L.Ink = OUT
	L.Colors = { Steel = STEEL, Gold = { "#F0BB3F", "#F0BB3F", "#B9811A" }, Best = { "#B98A24", "#A67A1C", "#6A4F14" }, Green = { "#29B958", "#26B153", "#137234" }, Red = { "#D9382A", "#D3301F", "#8C170C" }, Bar = { "#8FAAD2", "#7F9CC8", "#566E94" } }
	L.Rim, L.Ready = "#566073", "#4BE07F"
	L.Style.title, L.Style.xmas, L.Style.best, L.Style.bar = "Gold", "Gold", "Best", "Bar"
	L.Things.TopAdvent, L.Things.Me = "reward", "best"
	L.Hard = { Light = { "#3CB565", "#1C7A3D" }, Working = { "#3F7FD6", "#24528F" }, Heavy = { "#DB8A34", "#93551A" }, PR = { "#D3301F", "#8C170C" } }
	L.Buttons = { green = L.Colors.Green, red = L.Colors.Red, glass = { "#333B49", "#2F3643", "#1B2028" }, white = { "#FFFFFF", "#F2F5F9", "#AEB8C8" }, off = { "#3A414E", "#373D49", "#262B34" }, gold = L.Colors.Gold }
	L.Window, L.Steel, L.Well = { "#2A2F39", "#2A2F39" }, "#2A2F39", { "#171A20", "#171A20" }
	L.Tab = { on = { "#FFFFFF", "#FFFFFF" }, foot = "#FFFFFF", word = OUT, off = { "#2A2F39", "#2A2F39" } }
	L.Corner, L.Line, L.Down = 5, { card = 2.4, window = 3, button = 2.4, tab = 2 }, { big = 4, small = 3, button = 3.4, window = 4 }
	L.Dim, L.DimInk = 0.5, "#262B34"
	L.Turn = 90
	-- Em: how big a letter is drawn against the old ones (Oswald's capitals are taller, its words 13 % narrower); Line: one line of it is 1.482 high
	L.Letters = { Family = "rbxasset://fonts/families/Oswald.json", Weight = Enum.FontWeight.Bold, Line = 1.482 * 0.92, Top = -0.084, Middle = -0.035, Edge = 0.05, Least = 15, Pad = 0, High = 0.86, ButtonHigh = 0.98 }
	L.Wide = { Best = 1.83, Auras = 2.58, Boosts = 2.97, Packs = 2.55, Bag = 1.58, Bars = 2.07, Ranks = 2.57, Gifts = 2.1, Workout = 3.74, Days = 1.97, Prizes = 2.64, Climb = 2.39, Present = 3.29, Other = 0.52 }
	-- colours that words ask for -> what they get: numbers of money stay yellow, everything else is white or a quiet grey
	L.Words = { ffd84a = "#FFD257", ffb35c = "#DFE4EC", ["8fd0ff"] = "#FFFFFF", c3c8d2 = "#BFC7D4", ["9fd8ff"] = "#FFFFFF" }
	L.Picked, L.Deep = { "#94A0B5", "#8B96AB", "#626D81" }, false
	return L
end

-- the short texts are capitals; a sentence stays a sentence. Marks (<b>, &amp;) stay as they are
function A.Caps(text: string): string
	if #text > 40 or not string.find(text, "%l") then return text end
	return (string.gsub("<>" .. text, "(<[^>]*>)([^<]*)", function(tag, rest)
		return (if tag == "<>" then "" else tag) .. string.gsub(rest, "(&?)(%a+)(;?)", function(a, word, b) return a .. (if a ~= "" and b ~= "" then word else string.upper(word)) .. b end)
	end))
end

-- the hands that draw. t = { plate, three, tones, New, INK, WHITE }
function A.Hands(M, t)
	local LOOK, plate, INK, WHITE = M.Look, t.plate, t.INK, t.WHITE
	local function fill(a: Color3, b: Color3): any return if a == b then a else ColorSequence.new(a, b) end
	-- three plates: the dark edge, the lip, the face. A fourth (a thin frame) only for what can be taken now, or has its own colour (how rare, which aura)
	local function card(face: Instance, c, look)
		local k = look.k or 1
		local r, e, down = look.r or LOOK.Corner * math.max(k, 0.7), (look.line or LOOK.Line.card) * k, (look.down or 0) * k
		local frame = if look.picked then nil elseif look.ready then Color3.fromHex(LOOK.Ready) elseif c.wide and not look.dim then c.rim else nil
		local top, main, lip = c[1], c[2], c[3]
		if look.picked then top, main, lip = Color3.fromHex(LOOK.Picked[1]), Color3.fromHex(LOOK.Picked[2]), Color3.fromHex(LOOK.Picked[3]) end
		plate(face, "Ink", r, 0, 0, 0, -down, INK)
		if frame then
			plate(face, "Frame", math.max(r - e, 1.5), e, e, e, e - down, frame)
			e += 2.2 * k
		end
		plate(face, "Lip", math.max(r - e, 1.5), e, e, e, e - down, lip)
		plate(face, "Fill", math.max(r - e, 1.5), e, e, e, e, fill(top, main))
	end
	M.SteelPlate = function(face, c, _w, _h, look) card(face, c, look) end
	function M.Card(face, color, w, h, look)
		card(face, t.tones(color, look.dim), { k = look.k, r = look.r and math.min(look.r, LOOK.Corner + 1), dim = look.dim, ready = look.ready, picked = look.picked, down = look.down or (if math.min(w, h) > 90 then LOOK.Down.big else LOOK.Down.small) })
	end
	function M.Plate(face, art, h)
		face:SetAttribute("Go", if art == "green" then true else nil)
		card(face, t.three(LOOK.Buttons[art] or LOOK.Buttons.glass), { k = math.clamp(h / 40, 0.55, 1), line = LOOK.Line.button, down = LOOK.Down.button })
	end
	function M.Band(parent, color) card(parent, t.tones(color), { line = LOOK.Line.window, down = LOOK.Down.window }) end
	function M.Window(parent)
		local e = LOOK.Line.window
		plate(parent, "Ink", LOOK.Corner + 1, 0, 0, 0, 0, INK)
		plate(parent, "Fill", LOOK.Corner - 1, e, e, e, e, Color3.fromHex(LOOK.Window[1]))
	end
	function M.Tab(face, on)
		if on then plate(face, "Ink", LOOK.Corner, 0, 0, 0, 0, INK) end
		local e = if on then LOOK.Line.tab else 0
		plate(face, "Fill", LOOK.Corner - 1, e, e, e, e, Color3.fromHex(if on then LOOK.Tab.on[1] else LOOK.Tab.off[1]))
	end
	function M.Cross(face)
		for _, turn in ipairs({ 45, -45 }) do
			local bar = t.New("Frame", { Name = "Cross", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(28, 6.5), Rotation = turn }, face)
			plate(bar, "Bar", 1, 0, 0, 0, 0, WHITE)
		end
	end
end
return A
