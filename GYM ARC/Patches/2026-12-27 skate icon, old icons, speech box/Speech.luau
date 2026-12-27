-- IconMenus.Speech (27 Dec 2026, owner about the old box: "this is so ugly"): THE one box for words somebody says. A thin plate of brushed dark steel, gold rim,
-- the speaker's own face, name in gold, the line in clean light letters (no outline), as narrow as the words, never one word alone on a line, a small tail to him.
-- Switch: Config/GlowUI IconSpeech (Studio: TestIconSpeech). Drawing: vault GYM ARC/Art/UIKit/look_a_26dec/speech_box_draw.py
local TextService, RunService = game:GetService("TextService"), game:GetService("RunService")
local M = require(script.Parent)
local Paint = require(script.Parent.Paint)
local Glow = require(script.Parent.Parent.Glow)
local New = Glow.New
local Speech = {}
-- px of the 844 x 390 drawing. Letters are TextSize (this font: 1.48 x the letters)
local NAME, LINE, PITCH, PAD, GAP, FACE, TAIL, WIDE = 14, 20, 17, 5, 8, 38, 7, 235
local GOLD, LIGHT = Color3.fromHex("#FFD257"), Color3.fromHex("#EEF2F8")
local STEEL = { Color3.fromHex("#4A5161"), Color3.fromHex("#2B303C"), Color3.fromHex("#171B23") }

function Speech.On(): boolean return M.On("Speech") and M.On("Skin") and Paint.A end

local function wide(text: string, size: number): number
	local ask = Instance.new("GetTextBoundsParams")
	ask.Text, ask.Font, ask.Size, ask.Width = text, Paint.Font, size, 4000
	local ok, box = pcall(TextService.GetTextBoundsAsync, TextService, ask)
	return if ok then math.ceil(box.X) else #text * size * 0.36
end
-- one line, or two (three for a speech) even ones: the split whose widest line is the shortest
function Speech.Lines(text: string, most: number): ({ string }, number)
	local all = wide(text, LINE)
	if all <= most then return { text }, all end
	local words, count = string.split(text, " "), math.clamp(math.ceil(all / most), 2, 3)
	local best, width = { text }, math.huge
	local function try(list) local w = 0 for _, l in ipairs(list) do w = math.max(w, wide(l, LINE)) end if w < width then best, width = list, w end end
	if #words < 4 then return { text }, all end
	for i = 2, #words - 2 do
		if count == 2 then try({ table.concat(words, " ", 1, i), table.concat(words, " ", i + 1) })
		else for j = i + 2, #words - 2 do try({ table.concat(words, " ", 1, i), table.concat(words, " ", i + 1, j), table.concat(words, " ", j + 1) }) end end
	end
	return best, width
end

-- the box in `host` (an empty frame; it gets the box's size). say(name, text, model or nil, most?) draws one line; the tail follows the speaker while the host shows
function Speech.New(host: Frame)
	local box = { width = 0 }
	host:SetAttribute("KeepLook", true) -- (no capitals and no outline from Dress: a spoken sentence stays a sentence)
	local faces: { [Model]: ViewportFrame | false } = setmetatable({}, { __mode = "k" }) :: any
	local tail: { GuiObject }, speaker: Model?, token = {}, nil, 0
	local function face(well: Frame, model: Model): boolean
		local made = faces[model]
		if made == nil then
			local view = New("ViewportFrame", { Name = "Head", Size = UDim2.fromScale(1, 1) }, nil)
			local ok, good = pcall(require(script.Parent.First).Head, view, model, 14)
			if ok and good then made = view else view:Destroy() made = false end
			faces[model] = made :: any
		end
		if made then (made :: ViewportFrame).Parent = well end
		return made ~= false
	end
	local function follow()
		if #tail == 0 then return end
		local head = speaker and speaker.Parent and speaker:FindFirstChild("Head")
		local camera, x = workspace.CurrentCamera, nil
		if head and head:IsA("BasePart") and camera then
			local at, seen = camera:WorldToViewportPoint(head.Position)
			local k = math.max(host.AbsoluteSize.X / math.max(host.Size.X.Offset, 1), 0.01)
			if at.Z > 0 then x = math.clamp((at.X - host.AbsolutePosition.X) / k, 18, box.width - 18) end
			if not seen and at.Z <= 0 then x = nil end
		end
		for _, piece in ipairs(tail) do
			piece.Visible = x ~= nil
			if x then piece.Position = UDim2.new(0, x, 1, piece:GetAttribute("Y")) end
		end
	end
	function box.say(name: string, text: string, model: Model?, most: number?)
		token += 1
		local mine = token
		local lines, w = Speech.Lines(text, math.min(most or WIDE, WIDE))
		local nameWide = if name ~= "" then wide(string.upper(name), NAME) else 0
		if token ~= mine then return end
		for _, view in pairs(faces) do if view then view.Parent = nil end end -- (kept for his next line)
		host:ClearAllChildren()
		tail, speaker = {}, model
		local words = (if name ~= "" then 14 else 0) + PITCH * #lines
		local tall = math.max(words + 2 * PAD + 1, if model then FACE + 2 * PAD else 0)
		local left = PAD + 5
		local well: Frame? = nil
		-- the tail: a small steel corner with the gold rim, under the plate
		local function corner(color: Color3, size: number, y: number)
			local piece = New("Frame", { Name = "Tail", AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, Size = UDim2.fromOffset(size, size), BackgroundTransparency = 0, BackgroundColor3 = color, Visible = false }, host)
			piece:SetAttribute("Y", y) piece:SetAttribute("KeepColor", true)
			table.insert(tail, piece)
		end
		if model then corner(Paint.Ink, 16, 0) corner(Color3.fromHex("#D3A02C"), 14, -0.5) corner(STEEL[3], 11, -0.5) end
		local plate = New("Frame", { Name = "Plate", Size = UDim2.fromScale(1, 1) }, host)
		if model then
			well = New("Frame", { Name = "Face", Position = UDim2.fromOffset(PAD + 1, (tall - FACE) / 2), Size = UDim2.fromOffset(FACE, FACE), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#1B2029"), ClipsDescendants = true }, host)
			well:SetAttribute("KeepColor", true)
			New("UICorner", { CornerRadius = UDim.new(0, 3) }, well)
			New("UIStroke", { Color = Color3.fromHex("#76809A"), Thickness = 1 }, well)
			if face(well :: Frame, model) then left = PAD + 1 + FACE + GAP else (well :: Frame):Destroy() end
		end
		box.width = math.ceil(left + math.max(w, nameWide) + PAD + 7)
		host.Size = UDim2.fromOffset(box.width, tall)
		Paint.SteelPlate(plate, { STEEL[1], STEEL[2], STEEL[3], rim = Color3.fromHex("#E0AC34") }, box.width, tall, { line = 1.2, r = 5, down = 1.5, brushed = 0.55, rim = 1, rimK = 0.17 })
		local y = (tall - words) / 2 - 1
		local function word(what: string, text2: string, size: number, at: number, color: Color3)
			local label = New("TextLabel", { Name = what, Text = text2, FontFace = Paint.Font, TextSize = size, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(left, at), Size = UDim2.fromOffset(box.width - left, size) }, host)
			for _, mark in ipairs({ "KeepFont", "KeepColor" }) do label:SetAttribute(mark, true) end
		end
		if name ~= "" then word("Who", string.upper(name), NAME, y, GOLD) y += 14 end
		for i, line in ipairs(lines) do word("Line" .. i, line, LINE, y + (i - 1) * PITCH - 1.5, LIGHT) end
		follow()
		task.spawn(function()
			while token == mine and host.Parent do if host.Visible then follow() end RunService.RenderStepped:Wait() end
		end)
	end
	return box
end
return Speech
