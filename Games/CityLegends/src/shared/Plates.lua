--[[
	Plates (shared, 19 Nov 2026, owner: "add license plates like the real myanmar. its like the 9E-9999
	is expensive and 3Q-3152 (random letters & numbers) are cheap").
	Research: vault "City Legends/2026-11-19 Research - Myanmar license plates.md".

	Real Yangon plate: black, white letters, top line "YGN-38" (region + township), big line "5T-1648". Taxis / hire /
	buses: red, doubled letters "HH-7891". It depends on the year (27 Dec): a plate since the change of 2021 to 2023 also has
	the car's name as a third line; one of before has two lines, with only "YGN" on top.
	Owner rules (19 Nov): prefix digit 1-9 (never 0), number 1000-9999 (never starts with 0).
	Letters: I and O are left out (unconfirmed in the research; they read as 1 and 0).

	  Plates.valid("9E-9999")        -> true (private plates only)
	  Plates.roll(rng)               -> a random private plate
	  Plates.taxi(rng)               -> a random taxi / hire plate ("AA".."HH")
	  Plates.price("9E-9999")        -> cash price at the Plate Office, { "why" lines }
	  Plates.draw(parent, text, kind)-> draws the plate (kind "taxi" = red) into a SurfaceGui / Frame
	  Plates.mount(where)            -> the real 3D plate on a car (27 Dec: pressed metal, tools/plates/kit)
	  Plates.redraw(plate, text, kind) -> the same plate with another number
	  Plates.selfTest()              -> asserts (10,000 rolls valid, price checks)
]]

local Plates = {}

Plates.LETTERS = "ABCDEFGHJKLMNPQRSTUVWXYZ" -- (no I, no O)
Plates.TAXI = "ABCDEFGH" -- AA..HH (the real taxi series has reached HH)
Plates.EVENT = { GGFEST26 = true } -- event plates (Customs looks) that still show

-- a plate nobody can pick: an event's, or a Launch Edition car's number ("LAUNCH 37", given by server/Store.lua)
function Plates.isEvent(t: any): boolean
	return type(t) == "string" and (Plates.EVENT[t] == true or string.match(t, "^LAUNCH [1-9]%d*$") ~= nil)
end

Plates.ROLL_COST = 3000 -- a new random plate from the menu
Plates.BASE = 25000 -- choosing your own number at the office (no pattern)
Plates.SELL_SHARE = 0.5 -- selling a plate back pays half of what you paid
Plates.BAG_MAX = 20 -- bought plates one player can own (free ones on cars don't count)

local PRIVATE = "^([1-9])([" .. Plates.LETTERS .. "])%-([1-9]%d%d%d)$"

function Plates.parse(text: any): (number?, string?, string?)
	if type(text) ~= "string" then
		return nil
	end
	local p, l, n = string.match(text, PRIVATE)
	if not p then
		return nil
	end
	return tonumber(p), l, n
end

function Plates.valid(text: any): boolean
	return Plates.parse(text) ~= nil
end

-- "9e 9999" / "9E9999" -> "9E-9999" (nil if it can't be a plate)
function Plates.normalize(text: any): string?
	if type(text) ~= "string" then
		return nil
	end
	local t = string.upper(text):gsub("[^%w]", "")
	local p, l, n = string.match(t, "^(%d)(%a)(%d%d%d%d)$")
	if not p then
		return nil
	end
	local out = p .. l .. "-" .. n
	return if Plates.valid(out) then out else nil
end

function Plates.roll(rng: Random): string
	local k = rng:NextInteger(1, #Plates.LETTERS)
	return string.format("%d%s-%d", rng:NextInteger(1, 9), Plates.LETTERS:sub(k, k), rng:NextInteger(1000, 9999))
end

function Plates.taxi(rng: Random): string
	local k = rng:NextInteger(1, #Plates.TAXI)
	local l = Plates.TAXI:sub(k, k)
	return string.format("%s%s-%d", l, l, rng:NextInteger(1000, 9999))
end

-- the township number on the top line ("YGN-38"): fixed per plate, 1-45 like Yangon's townships
function Plates.township(text: string): number
	local h = 0
	for i = 1, #text do
		h = (h * 31 + string.byte(text, i)) % 9973
	end
	return h % 45 + 1
end

---------------------------------------------------------------------
-- Price by pattern (cash only). Ordinary vanity plates ~$50k-$500k; the top (9E-9999) ~$3.5M, above
-- the best Local car ($1.8M, economy proposal 19 Nov). Lucky digits: 9 (Burmese), 8 (Chinese).
---------------------------------------------------------------------
local LUCK = { [8] = 1.5, [9] = 3 }

local function round2(v: number): number
	local mag = 10 ^ math.max(0, math.floor(math.log10(v)) - 1)
	return math.floor(v / mag + 0.5) * mag
end

function Plates.price(text: string): (number?, { string })
	local p, l, n = Plates.parse(text)
	if not p then
		return nil, {}
	end
	local d = { tonumber(n:sub(1, 1)), tonumber(n:sub(2, 2)), tonumber(n:sub(3, 3)), tonumber(n:sub(4, 4)) }
	local num = tonumber(n) :: number
	local why: { string } = {}
	local v = Plates.BASE
	local function add(amount: number, line: string)
		v += amount
		table.insert(why, line)
	end
	local same4 = d[1] == d[2] and d[2] == d[3] and d[3] == d[4]
	if same4 then
		add(400000 * (LUCK[d[1]] or 1), string.format("four %ds", d[1]))
	elseif num % 1000 == 0 then
		add(150000 * (LUCK[d[1]] or 1), "round thousand")
	else
		local up, down = true, true
		for i = 2, 4 do
			up = up and d[i] == d[i - 1] + 1
			down = down and d[i] == d[i - 1] - 1
		end
		if up or down then
			add(250000, "sequence " .. n)
		end
		if d[1] == d[2] and d[2] == d[3] then
			add(70000 * (LUCK[d[1]] or 1), string.format("three %ds", d[1]))
		elseif d[2] == d[3] and d[3] == d[4] then
			add(70000 * (LUCK[d[2]] or 1), string.format("three %ds", d[2]))
		elseif num % 100 == 0 then
			add(40000, "round hundred")
		end
		if d[1] == d[4] and d[2] == d[3] and d[1] ~= d[2] then
			add(80000, "mirror number")
		elseif d[1] == d[3] and d[2] == d[4] and d[1] ~= d[2] then
			add(60000, "repeating pair")
		elseif d[1] == d[2] and d[3] == d[4] and d[1] ~= d[3] then
			add(50000, "double pairs")
		end
		local lucky = 0
		for _, x in d do
			if x == 8 or x == 9 then
				lucky += 1
			end
		end
		if lucky == 4 then
			add(150000, "only 8s and 9s")
		elseif lucky >= 2 then
			add(15000 * lucky, string.format("%d lucky 8s / 9s", lucky))
		end
	end
	if (d[1] + d[2] + d[3] + d[4]) % 9 == 0 then
		add(15000, "adds up to 9")
	end
	if same4 and p == d[1] then
		v *= 2.5
		table.insert(why, string.format("matches the %d in front", p))
	elseif p == d[1] and #why > 0 then
		v *= 1.2
		table.insert(why, string.format("starts with its %d series", p))
	end
	if (p == 9 or p == 8) and #why > 0 then
		v *= 1.15
		table.insert(why, string.format("lucky %d series", p))
	end
	if #why == 0 then
		table.insert(why, "your own pick")
	end
	return round2(v), why
end

---------------------------------------------------------------------
-- Fancy plate ideas for the office list (any series; the server checks who holds them)
---------------------------------------------------------------------
function Plates.ideas(rng: Random, count: number): { string }
	local out, seen = {}, {}
	local function put(t: string)
		if not seen[t] and Plates.valid(t) then
			seen[t] = true
			table.insert(out, t)
		end
	end
	local tries = 0
	while #out < count and tries < 200 do
		tries += 1
		local p = rng:NextInteger(1, 9)
		local k = rng:NextInteger(1, #Plates.LETTERS)
		local l = Plates.LETTERS:sub(k, k)
		local kind = rng:NextInteger(1, 6)
		local x = rng:NextInteger(1, 9)
		local y = (x + rng:NextInteger(1, 8)) % 10
		local n = if kind == 1 then string.rep(tostring(x), 4)
			elseif kind == 2 then tostring(x) .. "000"
			elseif kind == 3 then ({ "1234", "2345", "3456", "4567", "5678", "6789", "9876", "8765", "7654", "6543", "5432", "4321" })[rng:NextInteger(1, 12)]
			elseif kind == 4 then tostring(x) .. tostring(y) .. tostring(y) .. tostring(x)
			elseif kind == 5 then tostring(x) .. tostring(x) .. tostring(x) .. tostring(rng:NextInteger(0, 9))
			else string.format("%d%d%d%d", rng:NextInteger(8, 9), rng:NextInteger(8, 9), rng:NextInteger(8, 9), rng:NextInteger(8, 9))
		put(p .. l .. "-" .. n)
	end
	return out
end

---------------------------------------------------------------------
-- Drawing: the real look (black / white, red for taxis), top line "YGN-nn", big number, Latin only
---------------------------------------------------------------------
local COLORS = {
	private = { bg = Color3.fromRGB(16, 16, 18), fg = Color3.fromRGB(246, 246, 242) },
	taxi = { bg = Color3.fromRGB(176, 24, 30), fg = Color3.fromRGB(250, 248, 244) },
}
local FONT = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold) -- (condensed, like the real plates)

-- draws into `parent` (a SurfaceGui or a Frame), replacing an older drawing there
-- lettersOnly: no ground and rim (street cars: those are real there, Plates.mount)
-- car: the car's name for today's third line; "" = a plate of before 2021
function Plates.draw(parent: Instance, text: string, kind: string?, lettersOnly: boolean?, car: string?)
	local old = parent:FindFirstChild("PlateDraw")
	if old then
		old:Destroy()
	end
	local real = Plates.valid(text) or string.match(text, "^(%u)%1%-[1-9]%d%d%d$") ~= nil
	local c = COLORS[if kind == "taxi" then "taxi" else "private"]
	local bg = Instance.new("Frame")
	bg.Name = "PlateDraw"
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = c.bg
	bg.BackgroundTransparency = if lettersOnly then 1 else 0
	bg.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.08, 0)
	corner.Parent = bg
	-- the raised rim
	local rim = Instance.new("Frame")
	rim.AnchorPoint = Vector2.new(0.5, 0.5)
	rim.Position = UDim2.fromScale(0.5, 0.5)
	rim.Size = UDim2.new(1, -6, 1, -6)
	rim.BackgroundTransparency = 1
	rim.Parent = bg
	local rc = Instance.new("UICorner")
	rc.CornerRadius = UDim.new(0.08, 0)
	rc.Parent = rim
	local st = Instance.new("UIStroke")
	st.Color = c.fg
	st.Thickness = 2
	st.Transparency = if lettersOnly then 1 else 0.15
	st.Parent = rim
	local function line(t: string, y: number, h: number)
		local l = Instance.new("TextLabel")
		l.Name = if h > 0.5 then "Number" else "Region"
		l.BackgroundTransparency = 1
		l.Position = UDim2.fromScale(0.04, y)
		l.Size = UDim2.fromScale(0.92, h)
		l.FontFace = FONT
		l.TextScaled = true
		l.TextColor3 = c.fg
		l.Text = t
		l.Parent = bg
	end
	if real and car and car ~= "" then
		line("YGN-" .. Plates.township(text), 0.09, 0.2)
		line(text, 0.255, 0.56)
		line(car, 0.785, 0.16)
	elseif real then
		line(if car then "YGN" else "YGN-" .. Plates.township(text), 0.06, 0.26)
		line(text, 0.3, 0.64)
	else
		line(text, 0.14, 0.72) -- an event plate (GGFEST26)
	end
	bg.Parent = parent
end

---------------------------------------------------------------------
-- The real plate (27 Dec 2026, owner: "it look like its just a flat paper with license plate numbers instead of a license
-- plate", then "the license plate looks abit fake"): pressed metal, two screws in slots, seals, a holder behind it, and a piece for
-- every letter. Version 5: a letter is ONE flat tile with its picture, flush in an opening of the sheet, because this far from the
-- middle of the map the engine moves every corner of a mesh by up to 1/512 stud and chews a letter that is made of corners.
-- The pieces lie in ReplicatedStorage.PlateKit (tools/plates/kit); attribute At = the piece's middle on the plate in studs (x right
-- as you read, y up, z towards you), Turn = how it is turned. Middles below: measured on eight real plates (vault "2026-12-27 Number
-- plate - real one against ours.md"), the same numbers as in tools/plates/kit/layout.py (tools/plates/test_plates.py compares them).
-- A piece with a SurfaceAppearance: its picture is see-through where the sheet's paint shows, so its Color makes it black or red.
---------------------------------------------------------------------
Plates.SIZE = Vector2.new(1.074, 0.486) -- 358 x 162 mm at 3 studs a metre
Plates.DEEP = 0.039 -- from the sheet to the back of its holder: this much in front of the bodywork
local MM = 0.003
local BIG_X, BIG_Y = { -133.5 * MM, -86.5 * MM, -11 * MM, 36 * MM, 83 * MM, 130 * MM }, -4.5 * MM
local SMALL_X, SMALL_Y = { 36 * MM, 65 * MM }, 54.5 * MM
local TILE, SMALL_TILE, SMALL_DOWN = Vector2.new(47 * MM, 81 * MM), Vector2.new(29 * MM, 33 * MM), 2 * MM -- a digit's tile; line one's sits 2 mm lower than its digit
local ROW = 314 * MM -- the open row of an event's plate
local PAINT = { private = Color3.fromRGB(40, 41, 45), taxi = Color3.fromRGB(184, 18, 28) }

-- the third line's letters in one picture (tools/plates/kit/paint.py, plate_names.png 1024 x 512, 12 in a row): pressed letters
-- with their light and shade. "" = not uploaded yet, then the words are drawn with a font
Plates.NAME_ART = "rbxassetid://127580516217174"
local CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-.&()/"
local CELL = Vector2.new(84, 128) -- pixels for 17.06 x 26 mm
local NAME_Y, NAME_STEP, NAME_MAX = -58, 12.8, 318 -- mm: middle of the line, from letter to letter, the longest line

-- the car's name at the bottom, drawn on the pressed plate (20 letters more in metal would be 20 more parts)
local function words(body: BasePart, k: Vector3, car: string, fg: Color3)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.CanvasSize = Vector2.new(436, 200)
	sg.LightInfluence = 1
	sg.MaxDistance = 45
	local w, h = body.Size.X / k.X / MM, body.Size.Y / k.Y / MM -- mm
	car = car:gsub("\195[\136\137\168\169]", "E"):gsub("[\128-\255]", "") -- (a plate has no accents)
	if Plates.NAME_ART ~= "" then
		local step = math.min(NAME_STEP, NAME_MAX / #car)
		for i = 1, #car do
			local at = string.find(CHARS, car:sub(i, i), 1, true)
			if at then
				local l = Instance.new("ImageLabel")
				l.BackgroundTransparency = 1
				l.AnchorPoint = Vector2.new(0.5, 0.5)
				l.Position = UDim2.fromScale(0.5 + (i - (#car + 1) / 2) * step / w, 0.5 - NAME_Y / h)
				l.Size = UDim2.fromScale(CELL.X / CELL.Y * 26 * step / NAME_STEP / w, 26 / h)
				l.Image = Plates.NAME_ART
				l.ImageRectSize = CELL
				l.ImageRectOffset = Vector2.new((at - 1) % 12 * CELL.X, (at - 1) // 12 * CELL.Y)
				l.Parent = sg
			end
		end
	else
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.Position = UDim2.fromScale(0.5, 0.5 - NAME_Y / h)
		l.Size = UDim2.fromScale(300 / w, 20 / 0.78 / h)
		l.FontFace = FONT
		l.TextScaled = true
		l.TextColor3 = fg
		l.Text = car
		l.Parent = sg
	end
	sg.Name = "Words"
	sg.Parent = body
end

export type Where = {
	root: BasePart, -- the plate is welded to this
	parent: Instance,
	cf: CFrame, -- the middle of the sheet, looking out of the car
	size: Vector2?, -- (a holder of another shape)
	text: string,
	kind: string?, -- "taxi" = red
	drawn: boolean?, -- street cars: the number is drawn, not pressed (one part instead of nine)
	car: string?, -- the car's name, the bottom line ("" on a drawn one = a plate of before 2021)
}

function Plates.mount(o: Where): BasePart?
	local kit = game:GetService("ReplicatedStorage"):FindFirstChild("PlateKit")
	if not kit then
		return nil
	end
	local size = o.size or Plates.SIZE
	local k = Vector3.new(size.X / Plates.SIZE.X, size.Y / Plates.SIZE.Y, size.Y / Plates.SIZE.Y)
	local real = Plates.valid(o.text) or string.match(o.text, "^(%u)%1%-[1-9]%d%d%d$") ~= nil
	local function put(name: string, x: number, y: number, narrow: number, into: Instance, tall: number?): BasePart?
		local piece = kit:FindFirstChild(name)
		if not piece then
			return nil
		end
		local at = piece:GetAttribute("At") + Vector3.new(x, y, 0)
		local p = piece:Clone()
		p:SetAttribute("At", nil)
		p:SetAttribute("Turn", nil)
		p.Size = piece.Size * k * Vector3.new(narrow, tall or 1, 1)
		if p:FindFirstChildOfClass("SurfaceAppearance") then
			p.Color = PAINT[if o.kind == "taxi" then "taxi" else "private"]
		end
		p.CFrame = o.cf * CFrame.new(-at.X * k.X, at.Y * k.Y, -at.Z * k.Z) * piece:GetAttribute("Turn")
		p.Parent = into
		local w = Instance.new("WeldConstraint")
		w.Part0 = o.root
		w.Part1 = p
		w.Parent = p
		return p
	end
	-- Body = today's three lines (Body2 = the same with other screws: they differ from car to car); Blank = no words (an event's
	-- plate); Plain = the cheap one that street cars' numbers are drawn on
	local tail = if o.kind == "taxi" then "Taxi" else ""
	local body = if o.drawn or (not real and not kit:FindFirstChild("Blank")) then put("Plain" .. tail, 0, 0, 1, o.parent)
		elseif real then (Plates.township(o.text) % 2 == 1 and put("Body2", 0, 0, 1, o.parent)) or put("Body" .. tail, 0, 0, 1, o.parent)
		else put("Blank", 0, 0, 1, o.parent)
	if not body then
		return nil
	end
	body.Name = "PlateText"
	body:SetAttribute("Car", o.car)
	body:SetAttribute("At", o.cf:ToObjectSpace(body.CFrame):Inverse()) -- (from the body back to the middle of the sheet)
	if o.drawn then
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Front
		sg.CanvasSize = Vector2.new(220, 100)
		sg.LightInfluence = 1
		sg.MaxDistance = 70
		sg.Parent = body
		Plates.draw(sg, o.text, o.kind, true, o.car)
		return body
	end
	if real then
		for i = 1, 6 do -- (two before the dash, four after it)
			put("Big_" .. o.text:sub(if i > 2 then i + 1 else i, if i > 2 then i + 1 else i), BIG_X[i], BIG_Y, 1, body)
		end
		local town = tostring(Plates.township(o.text))
		for i = 1, 2 do -- (a township of one digit: plain paint in the second opening)
			if i <= #town then
				put("Small_" .. town:sub(i, i), SMALL_X[i], SMALL_Y, 1, body)
			else
				put("Fill", SMALL_X[i], SMALL_Y - SMALL_DOWN, SMALL_TILE.X / TILE.X, body, SMALL_TILE.Y / TILE.Y)
			end
		end
		if o.car and o.car ~= "" then
			words(body, k, o.car, COLORS[if o.kind == "taxi" then "taxi" else "private"].fg)
		end
	else -- an event's plate or "LAUNCH 37": one line, as narrow as it must be, plain paint left and right of it
		local step = math.min(TILE.X, ROW / #o.text)
		for i = 1, #o.text do
			local c = o.text:sub(i, i):gsub("O", "0"):gsub("I", "1") -- (no such letters on a real plate, so none in the kit)
			put(if kit:FindFirstChild("Big_" .. c) then "Big_" .. c else "Fill", (i - (#o.text + 1) / 2) * step, BIG_Y, step / TILE.X, body)
		end
		local rest = (ROW - step * #o.text) / 2
		if rest > 0.0005 then
			put("Fill", -(ROW - rest) / 2, BIG_Y, rest / TILE.X, body)
			put("Fill", (ROW - rest) / 2, BIG_Y, rest / TILE.X, body)
		end
	end
	return body
end

-- another number on a plate that is on a car already
function Plates.redraw(plate: BasePart, text: string, kind: string?)
	local sg = plate:FindFirstChildOfClass("SurfaceGui")
	local car = plate:GetAttribute("Car")
	if sg and sg.Name ~= "Words" then
		Plates.draw(sg, text, kind, true, car)
		return
	end
	local w = plate:FindFirstChildOfClass("WeldConstraint")
	local back = plate:GetAttribute("At")
	local kit = game:GetService("ReplicatedStorage"):FindFirstChild("PlateKit")
	local plain = kit and kit:FindFirstChild("Body")
	if not w or not w.Part0 or typeof(back) ~= "CFrame" or not plain then
		return
	end
	local size = Vector2.new(plate.Size.X / plain.Size.X, plate.Size.Y / plain.Size.Y) * Plates.SIZE
	Plates.mount({ root = w.Part0, parent = plate.Parent :: Instance, cf = plate.CFrame * back, size = size, text = text, kind = kind, car = car })
	plate:Destroy()
end

---------------------------------------------------------------------
-- Self-check (run in Studio: require(game.ReplicatedStorage.Shared.Plates).selfTest())
---------------------------------------------------------------------
function Plates.selfTest(): string
	local rng = Random.new(1)
	for _ = 1, 10000 do
		local t = Plates.roll(rng)
		assert(Plates.valid(t), "bad roll " .. t)
		local x = Plates.taxi(rng)
		assert(string.match(x, "^(%u)%1%-[1-9]%d%d%d$"), "bad taxi " .. x)
	end
	for _, bad in { "0E-9999", "9E-0999", "9E-0001", "9I-1234", "9O-1234", "9E-999", "9E9999", "99-9999", "AA-1234" } do
		assert(not Plates.valid(bad), "should be invalid " .. bad)
	end
	assert(Plates.normalize("9e 9999") == "9E-9999")
	assert(Plates.normalize("0e9999") == nil)
	for _, t in Plates.ideas(rng, 50) do
		assert(Plates.valid(t), "bad idea " .. t)
	end
	local top = Plates.price("9E-9999")
	local plain = Plates.price("3Q-3152")
	assert(plain == Plates.BASE, "plain " .. tostring(plain))
	assert(top and top >= 2000000, "top " .. tostring(top))
	assert((Plates.price("1A-1221") :: number) < 500000)
	local out = {}
	for _, t in { "9E-9999", "8E-8888", "1A-1111", "9E-9000", "5K-1234", "3Q-1221", "7M-2020", "2B-8989", "4C-7704", "3Q-3152" } do
		local v, why = Plates.price(t)
		table.insert(out, string.format("%s $%d (%s)", t, v :: number, table.concat(why, ", ")))
	end
	return "ok\n" .. table.concat(out, "\n")
end

return Plates
