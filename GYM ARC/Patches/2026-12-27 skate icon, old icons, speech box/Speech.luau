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

-- every name tag, rank and sign over a head that is on the screen now: { left, top, right, bottom } in the gui's own px. (owner, 27 Dec: a tag never hides or steps aside, so the box does)
local function tags(speaker: Model?): { { number } }
	local camera, out = workspace.CurrentCamera, {}
	local top = game:GetService("GuiService"):GetGuiInset().Y
	local px = camera.ViewportSize.Y / (2 * math.tan(math.rad(camera.FieldOfView) / 2))
	local function of(model: Instance?, far: number)
		local head = model and model:FindFirstChild("Head")
		if not (head and head:IsA("BasePart")) then return end
		local away = (head.Position - camera.CFrame.Position).Magnitude
		if away > far then return end
		for _, gui in ipairs(head:GetChildren()) do
			if not (gui:IsA("BillboardGui") and gui.Enabled and away <= gui.MaxDistance and gui.Size.X.Scale > 0) then continue end
			local at = camera:WorldToViewportPoint(head.Position + camera.CFrame:VectorToWorldSpace(gui.StudsOffset) + gui.StudsOffsetWorldSpace)
			if at.Z <= 1 then continue end
			local w, h, words = gui.Size.X.Scale * px / at.Z, gui.Size.Y.Scale * px / at.Z, 0
			for _, d in ipairs(gui:GetDescendants()) do if d:IsA("TextLabel") and d.Visible then words = math.max(words, d.TextBounds.X) end end
			if words > 0 then w = math.min(w, words) end
			table.insert(out, { at.X - w / 2, at.Y - h / 2 - top, at.X + w / 2, at.Y + h / 2 - top })
		end
	end
	of(speaker, 150)
	for _, p in ipairs(game:GetService("Players"):GetPlayers()) do of(p.Character, 45) end
	for _, name in ipairs({ "NPCs", "LocalTrainers" }) do
		local folder = workspace:FindFirstChild(name)
		if folder then for _, model in ipairs(folder:GetChildren()) do if model ~= speaker then of(model, 45) end end end
	end
	return out
end

local CoachPortrait = require(script.Parent.Parent.CoachPortrait)
local COACH = string.upper(require(script.Parent.Parent.Parent.Config.Quests).CoachName)
-- the name on his own tag: the box and the tag always say the same
function Speech.NameOf(model: Model?): string?
	local head = model and model:FindFirstChild("Head")
	local tag = head and head:FindFirstChild("NameTag")
	for _, d in ipairs(tag and tag:GetDescendants() or {}) do if d:IsA("TextLabel") and #d.Text > 1 then return d.Text end end
	return nil
end
-- the plate and the letters of the box, for a talk that has its own buttons (CoachDialog)
function Speech.Plate(frame: Instance, w: number, h: number)
	Paint.SteelPlate(frame, { STEEL[1], STEEL[2], STEEL[3], rim = Color3.fromHex("#E0AC34") }, w, h, { line = 1.2, r = 5, down = 1.5, brushed = 0.55, rim = 1, rimK = 0.17 })
end
Speech.Size, Speech.Height = LINE, PITCH / LINE
function Speech.Letters(label: TextLabel, size: number, color: Color3?)
	for _, old in ipairs(label:GetChildren()) do if old:IsA("UIStroke") or old:IsA("UIGradient") then old:Destroy() end end
	for _, mark in ipairs({ "KeepFont", "KeepColor" }) do label:SetAttribute(mark, true) end
	label.FontFace, label.TextSize, label.TextColor3 = Paint.Font, size, color or LIGHT
end
-- a film's line: the same box at the bottom of the picture, above the black bar
function Speech.Film(gui: Instance, bar: number, z: number)
	local root = require(script.Parent.Parent.Kit).Root(gui, "Talk")
	root.ZIndex = z
	local host = New("Frame", { Name = "Line", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1 - bar, -12), Visible = false }, root)
	local box, turn = Speech.New(host), 0
	return {
		say = function(name: string, text: string, model: Model?)
			turn += 1
			local mine = turn
			box.say(name, (string.gsub(text, "<[^>]->", "")), model)
			if mine == turn then host.Visible = true end
		end,
		hush = function() turn += 1 host.Visible = false end,
	}
end

-- the box in `host` (an empty frame; it gets the box's size). say(name, text, model or nil, most?) draws one line; the tail follows the speaker while the host shows
function Speech.New(host: Frame)
	local box = { width = 0 }
	host:SetAttribute("KeepLook", true) -- (no capitals and no outline from Dress: a spoken sentence stays a sentence)
	local faces: { [Model]: ViewportFrame | false } = setmetatable({}, { __mode = "k" }) :: any
	local tail: { GuiObject }, speaker: Model?, token = {}, nil, 0
	local dex: Model? = nil
	local function face(well: Frame, model: Model): boolean
		local made = faces[model]
		if made == nil then
			local view = New("ViewportFrame", { Name = "Head", Size = UDim2.fromScale(1, 1) }, nil)
			local ok, good = pcall(require(script.Parent.First).Head, view, model, 14)
			if ok and good then made = view else view:Destroy() made = false end
			if made then faces[model] = made :: any end -- (not loaded yet: his next line tries again)
		end
		if made then (made :: ViewportFrame).Parent = well end
		return made ~= false
	end
	-- the nearest place on the top of the screen where the box covers no tag: beside where it was asked to be, or a little lower
	local base, moved, looked, slide = nil :: UDim2?, Vector2.zero, 0, nil :: Tween?
	local function aside(first: boolean)
		local root = host.Parent
		if not (base and root and root:IsA("GuiObject")) or host.AnchorPoint ~= Vector2.new(0.5, 0) then return end -- (beside TAP! in the arm fight it has its own corner)
		looked = os.clock()
		local scale = root:FindFirstChildOfClass("UIScale")
		local k = if scale and scale.Scale > 0 then scale.Scale else 1
		local w, h = box.width * k, (host.Size.Y.Offset + 9) * k
		local x = root.AbsolutePosition.X + root.AbsoluteSize.X * base.X.Scale + base.X.Offset * k - w / 2
		local y = root.AbsolutePosition.Y + root.AbsoluteSize.Y * base.Y.Scale + base.Y.Offset * k
		local from, to = root.AbsolutePosition.X + 84 * k, root.AbsolutePosition.X + root.AbsoluteSize.X - 78 * k - w -- (the buttons left and right)
		local list = tags(speaker)
		local function covered(dx: number, dy: number): number
			local sum, l, t = 0, x + dx * k - 3 * k, y + dy * k - 3 * k
			for _, r in ipairs(list) do
				sum += math.max(math.min(l + w + 6 * k, r[3]) - math.max(l, r[1]), 0) * math.max(math.min(t + h + 6 * k, r[4]) - math.max(t, r[2]), 0)
			end
			return sum / (k * k)
		end
		if not first and covered(moved.X, moved.Y) == 0 then return end
		-- (of two free places the one on his side)
		local head, side = speaker and speaker:FindFirstChild("Head"), 0
		if head and head:IsA("BasePart") and head:IsDescendantOf(workspace) then
			local at = workspace.CurrentCamera:WorldToViewportPoint(head.Position)
			if at.Z > 0 then side = math.sign(at.X - (x + w / 2)) end
		end
		local best, cost = moved, math.huge
		for _, dy in ipairs({ 0, 24, 48 }) do
			for step = -24, 24 do
				local dx = step * 14
				if x + dx * k < from and step ~= 0 or x + dx * k > to and step ~= 0 then continue end
				local c = covered(dx, dy) * 50 + math.abs(dx) + dy * 3 + (if dx * side < 0 then 120 else 0)
				if c < cost then best, cost = Vector2.new(dx, dy), c end
			end
		end
		if best == moved and not first then return end
		moved = best
		local goal = base + UDim2.fromOffset(best.X, best.Y)
		if first then host.Position = goal else slide = game:GetService("TweenService"):Create(host, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { Position = goal }); slide:Play() end
	end
	local function follow()
		if os.clock() - looked > 0.3 then aside(false) end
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
		if slide then slide:Cancel() end
		-- (Coach Dex talks from anywhere: too far away to be loaded = the face of his ready copy)
		if string.upper(name) == COACH and not (model and model:FindFirstChild("Head")) then
			dex = dex or CoachPortrait.Clone()
			model = dex
		end
		base, moved = host.Position, Vector2.zero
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
		if model and host.AnchorPoint.Y == 0 then corner(Paint.Ink, 16, 0) corner(Color3.fromHex("#D3A02C"), 14, -0.5) corner(STEEL[3], 11, -0.5) end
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
		Speech.Plate(plate, box.width, tall)
		aside(true)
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
