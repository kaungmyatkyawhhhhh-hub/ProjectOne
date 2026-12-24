-- Paint: the bright look itself (23-24 Dec): colours, plates, buttons, title band. IconMenus draws the new windows with it and
-- IconMenus.Dress dresses every older window with it. ANOTHER LOOK FOR THE WHOLE GAME = CHANGE THIS FILE ONLY.
-- It may require only the two configs (Loadline, Theme and Kit reach it while they load).
local Shared = script.Parent.Parent.Parent
local GlowUI = require(Shared:WaitForChild("Config"):WaitForChild("GlowUI"))
local IconArt = require(Shared.Config:WaitForChild("IconArt"))
local M = {} -- (named M: the pieces read the same as in IconMenus)
local INK = Color3.fromHex("#0B0D12")
M.Ink = INK
M.Color = { Red = Color3.fromHex("#FF5A4A"), Blue = Color3.fromHex("#4AA3FF"), Purple = Color3.fromHex("#A878FF"), Gold = Color3.fromHex("#FFC23D"),
	Orange = Color3.fromHex("#FF8A3A"), Green = Color3.fromHex("#3DDC97"), Coin = Color3.fromHex("#FFD84A"), Warm = Color3.fromHex("#FFB35C"), Sky = Color3.fromHex("#8FD0FF"),
	White = Color3.new(1, 1, 1), Quiet = Color3.fromHex("#C3C8D2") }
M.Rays, M.Dots = true, true -- light rays in a card, dots on the window: false = without

-- (one counter for the layers: IconMenus hands over Glow.New, so plates and words of a card stay in the order they are made)
local order = 0
local make = function(class: string, props: { [string]: any }, parent: Instance?): any
	local item = Instance.new(class)
	if item:IsA("GuiObject") then
		order += 1
		item.ZIndex, item.BackgroundTransparency, item.BorderSizePixel = order % 30000 + 1, 1, 0
	end
	for key, value in pairs(props) do (item :: any)[key] = value end
	item.Parent = parent
	return item
end
local function New(class: string, props: { [string]: any }, parent: Instance?): any return make(class, props, parent) end
M.New = New
function M.Use(fn) make = fn end

local BLACK, BROWN = Color3.fromHex("#0D0F14"), Color3.fromHex("#2A0A00")
local function seq(...): ColorSequence -- colour, or { at, colour }
	local list, points = { ... }, {}
	for i, c in ipairs(list) do table.insert(points, if type(c) == "table" then ColorSequenceKeypoint.new(c[1], c[2]) else ColorSequenceKeypoint.new((i - 1) / (#list - 1), c)) end
	return ColorSequence.new(points)
end
local function hex(a: string, b: string): ColorSequence return seq(Color3.fromHex(a), Color3.fromHex(b)) end
local function bright(c: Color3): ColorSequence return seq(c:Lerp(M.Color.White, 0.16), { 0.38, c }, c:Lerp(BROWN, 0.36)) end
local function brown(c: Color3): ColorSequence return seq(c:Lerp(Color3.fromHex("#10131C"), 0.1), { 0.45, c:Lerp(Color3.fromHex("#10131C"), 0.3) }, c:Lerp(Color3.fromHex("#0A0C12"), 0.56)) end
local function calm(c: Color3): ColorSequence return seq(c:Lerp(Color3.fromHex("#14171E"), 0.38), c:Lerp(BLACK, 0.74)) end
local function top1(colors: ColorSequence): Color3 return colors.Keypoints[1].Value end
-- one plain rounded plate inside `parent`: left, top, right, bottom = how far in from its edges
local function plate(parent: Instance, name: string, radius: number, l: number, t: number, r: number, b: number, color: Color3 | ColorSequence, clear: number?): ImageLabel
	local id = IconArt.Shape.plate
	local own = id ~= ""
	-- (our plate has 16 empty px round it, corner 64; without its id the game's older plate stands in: corner 32, no empty edge)
	local k = radius / (if own then 64 else 32)
	local m = if own then 16 * k else 0
	local item = New("ImageLabel", { Name = name, Image = if own then id else GlowUI.Art.solid, ScaleType = Enum.ScaleType.Slice, SliceCenter = if own then Rect.new(84, 84, 172, 172) else Rect.new(36, 36, 124, 124), SliceScale = k,
		Position = UDim2.fromOffset(l - m, t - m), Size = UDim2.new(1, 2 * m - l - r, 1, 2 * m - t - b), ImageTransparency = clear or 0 }, parent)
	if typeof(color) == "ColorSequence" then New("UIGradient", { Rotation = 90, Color = color }, item) else item.ImageColor3 = color end
	return item
end
-- outline, colour, light line on top, lip at the bottom, shadow. spec: r, line, fill, light 0-1, down (shadow), lip { height, colour }
local function box(parent: Instance, spec): ImageLabel
	local r, e, lip = spec.r, spec.line, spec.lip and spec.lip[1] or 0
	if spec.down then plate(parent, "Shadow", r, 0, spec.down, 0, -spec.down, INK, spec.dim or 0.5) end
	plate(parent, "Ink", r, 0, 0, 0, 0, INK)
	local inner = math.max(r - e, 2)
	if spec.lip then plate(parent, "Lip", inner, e, e, e, e, spec.lip[2]) end
	if spec.light then plate(parent, "Light", inner, e, e, e, e + lip, top1(spec.fill):Lerp(M.Color.White, spec.light)) end
	return plate(parent, "Fill", inner, e, e + (if spec.light then 2 else 0), e, e + lip, spec.fill)
end
-- light rays from behind the icon at cx, cy (the card is w x h; only the shape counts, so any unit does)
local function rays(parent: Instance, e: number, r: number, w: number, h: number, cx: number, cy: number)
	local id = IconArt.Shape.rays
	if not M.Rays or id == "" then return end
	local far = math.max(cx, w - cx, cy, h - cy)
	local k = 512 / far -- (the picture is 1024 x 1024, its middle is the light)
	local item = New("ImageLabel", { Name = "Rays", Image = id, ImageTransparency = 0.83, ImageRectOffset = Vector2.new(512 - cx * k, 512 - cy * k), ImageRectSize = Vector2.new(w * k, h * k),
		Position = UDim2.fromOffset(e, e + 2), Size = UDim2.new(1, -2 * e, 1, -2 * e - 2) }, parent)
	New("UICorner", { CornerRadius = UDim.new(0, math.max(r - e, 2)) }, item)
end
local FACE = { green = { "#6BFAA9", "#17B45C", "#0A6E35", 0.56 }, red = { "#FF8A7E", "#E0303F", "#8C1322", 0.56 }, glass = { "#3A404E", "#1A1D26", "#08090C", 0.3 }, off = { "#59627A", "#3A4256", "#262C3A", 0.22 } }
function M.Plate(face: Instance, art: string, h: number)
	local f = FACE[art] or FACE.glass
	box(face, { r = math.min(h * 0.3, 12.4), line = 3.5, fill = hex(f[1], f[2]), light = f[4], lip = { math.min(5, h * 0.12), Color3.fromHex(f[3]) }, down = 3, dim = 0.55 })
end
-- the thick white cross on the X button: two bars with a dark edge (plates, so it stays smooth when the window tilts)
local function cross(face: Instance)
	for _, p in ipairs({ { 34, 14, INK, 6.5 }, { 27, 7.5, M.Color.White, 3.4 } }) do
		for _, turn in ipairs({ 45, -45 }) do
			local bar = New("Frame", { Name = "Cross", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -2), Size = UDim2.fromOffset(p[1], p[2]), Rotation = turn }, face)
			plate(bar, "Bar", p[4], 0, 0, 0, 0, p[3])
		end
	end
end
-- the title band with its two streaks of light
function M.Band(parent: Instance, color: Color3, shine: boolean?)
	box(parent, { r = 13, line = 4, fill = seq(color:Lerp(M.Color.White, 0.42), { 0.45, color }, color:Lerp(BROWN, 0.22)) })
	if not shine then return end
	local light = plate(parent, "Shine", 9, 4, 4, 4, 4, M.Color.White, 0.65)
	local points = {}
	for _, p in ipairs({ { 0, 1 }, { 0.66, 1 }, { 0.661, 0 }, { 0.77, 0 }, { 0.771, 1 }, { 0.81, 1 }, { 0.811, 0 }, { 0.855, 0 }, { 0.856, 1 }, { 1, 1 } }) do table.insert(points, NumberSequenceKeypoint.new(p[1], p[2])) end
	New("UIGradient", { Rotation = 16, Transparency = NumberSequence.new(points) }, light)
end
-- the dark window behind everything
function M.Window(parent: Instance) box(parent, { r = 17, line = 4.5, fill = hex("#333A49", "#171A22"), light = 0.25, down = 7, dim = 0.4 }) end
-- a tab: the picked one white, the others slate
function M.Tab(face: Instance, on: boolean)
	if on then box(face, { r = 13, line = 3.5, fill = hex("#FFFFFF", "#E3E8F2"), lip = { 4, Color3.fromHex("#B9C2D3") }, down = 3, dim = 0.55 }) else box(face, { r = 13, line = 3, fill = hex("#66738F", "#3D475C"), light = 0.35 }) end
end
M.Seq, M.Hex, M.Bright, M.Brown, M.Calm, M.Plate1, M.Box, M.RaysAt, M.Cross = seq, hex, bright, brown, calm, plate, box, rays, cross
M.TabWord = Color3.fromHex("#12151C") -- the word on the picked tab
return M
