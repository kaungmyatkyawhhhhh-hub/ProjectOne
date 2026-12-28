--[[
	GunBar (client, 27 Dec 2026): the weapon bar, on foot only (client/GunsClient says what is in it and what a press does).
	  * one thing: the one tile there always was, with the bullets left (Q on a keyboard)
	  * more: at most 4 small slots in a row, one press each. A phone: at the bottom middle, as in PUBG Mobile. A keyboard: at the
	    bottom right, keys 1 to 4
	  * the one that is out has the outline and the glow, and only it shows its bullets. The stun gun counts its seconds down in
	    its slot, out or not
	Pictures: GunData.Icons (one table). Pieces: PackKit. The name stands there while a picture is missing.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local G = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GunData"))
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))

local GunBar = {}

local touch = UI.isTouch
local function q(pc: number, ph: number): number
	return if touch then ph else pc
end

type Slot = { b: any, pic: any, name: any, word: any, key: any, id: string }
local holder: any = nil
local slots: { Slot } = {}
local shown = "" -- (the ids the slots were made for)
GunBar.onPress = nil :: ((id: string, alone: boolean) -> ())?

local W, H, GAP = q(108, 56), q(66, 47), q(8, 4) -- (four on a 667 px phone: clear of RELOAD, 44 px and more for the finger)

local function make(i: number, id: string, alone: boolean): Slot
	local w, h = if alone then q(150, 76) else W, if alone then q(84, 50) else H
	local at = if alone then UDim2.fromOffset(0, 0) else UDim2.fromOffset((i - 1) * (W + GAP), 0)
	local b: any = Pack.piece("tile", nil, { Name = "Slot" .. i, Position = at, Size = UDim2.fromOffset(w, h), Parent = holder }, "ImageButton")
	local s: Slot = { b = b, id = id } :: any
	-- (square with air above and below the gun)
	local size = if alone then q(98, 50) else q(80, 52)
	s.pic = Pack.new("ImageLabel", { Name = "Picture", BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Image = G.Icons[id] or "", AnchorPoint = Vector2.new(0.5, 0.5), Position = if alone then UDim2.new(0, q(8, 4) + size / 2, 0.5, 0) else UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size), ZIndex = 2, Parent = b })
	-- (28 Dec: a soft light behind it, as in the shop: black steel was lost on the dark glass)
	Pack.new("ImageLabel", { Name = "Light", BackgroundTransparency = 1, Image = Pack.IDS.soft, ImageColor3 = Color3.fromRGB(176, 186, 200), ImageTransparency = 0.1, AnchorPoint = Vector2.new(0.5, 0.5), Position = s.pic.Position, Size = UDim2.fromOffset(size, h - 4), ZIndex = 1, Parent = b })
	if (G.Icons[id] or "") == "" then
		s.name = Pack.text(G.Guns[id].name, q(17, 10.5), 0, { Name = "Tool", TextWrapped = true, Position = UDim2.fromOffset(q(8, 4), 0), Size = UDim2.new(1, -q(16, 8), 1, 0), ZIndex = 2, Parent = b })
	end
	s.word = Pack.text("", q(if alone then 34 else 25, if alone then 18 else 15), q(if alone then 7 else 5, if alone then 4 else 3.4), { Name = "Bullets", TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = if alone then Enum.TextYAlignment.Center else Enum.TextYAlignment.Bottom, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(if alone then 12 else 8, if alone then 7 else 5), 0, if alone then 0 else -q(3, 2)), Size = UDim2.fromScale(0.5, 1), ZIndex = 3, Parent = b })
	if not touch then
		local key = Pack.piece("gold", 4, { Name = "Key", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(if alone then 32 else 28, if alone then 32 else 28), ZIndex = 5, Parent = b })
		Pack.text(if alone then "Q" else tostring(i), if alone then 18 else 16, 0, { TextColor3 = Pack.ON_GOLD, ZIndex = 6, Parent = key })
	end
	b.Activated:Connect(function()
		if GunBar.onPress then
			GunBar.onPress(id, alone)
		end
	end)
	return s
end

-- list = GunData.slots; out = the one in the hand; words(id) = what stands in its slot, and whether that is a warning
function GunBar.show(list: { string }, visible: boolean, out: string?, words: (id: string) -> (string, boolean))
	if not visible or #list == 0 then
		if holder then
			holder.Visible = false
		end
		return
	end
	if not holder then
		holder = Pack.scaled({
			Name = "GunBar",
			AnchorPoint = Vector2.new(q(1, 0.5), 1),
			Position = if touch then UDim2.new(0.5, 0, 1, -8) else UDim2.new(1, -28, 1, -28),
			Size = UDim2.fromOffset(10, 10),
			Parent = UI.screen(),
		})
	end
	local all = table.concat(list, ",")
	local alone = #list == 1
	if all ~= shown then
		shown = all
		for _, s in slots do
			s.b:Destroy()
		end
		slots = {}
		holder.Size = if alone
			then UDim2.fromOffset(q(150, 76), q(84, 50))
			else UDim2.fromOffset(#list * (W + GAP) - GAP, H)
		for i, id in list do
			slots[i] = make(i, id, alone)
		end
	end
	holder.Visible = true
	for _, s in slots do
		local word, warn = words(s.id)
		local loading = word == "..." or (word ~= "" and G.Guns[s.id].stun) -- (dim until it can fire again, out or not)
		s.word.Text = word
		s.word.TextColor3 = if warn then Pack.RED else Pack.WHITE
		s.pic.ImageTransparency = if loading then 0.5 else 0
		if s.name then
			s.name.TextTransparency = if word ~= "" then 0.6 else 0
		end
		Pack.paint(s.b, if s.id == out then "pick" else "tile")
	end
end

function GunBar.clear()
	if holder then
		holder:Destroy()
	end
	holder, slots, shown = nil, {}, ""
end

return GunBar
