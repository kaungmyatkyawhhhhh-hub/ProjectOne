-- RepFeel (ReplicatedStorage.Shared.UI.RepFeel), 15 Dec 2026, Silver's Gym study #1: the REP feels like pushing.
-- A slim vertical PUSH meter beside the lifter fills with every tap and drains when you stop (brass near the top, ember
-- when it drops low); one word under it climbs READY > CLICK! > CLICK!! > NICE! (at the lockout, the meter says REP!);
-- a thin top line "REP n · DON'T LET THE BAR DROP". Each rep's lockout flashes the trained parts (a short chalk-and-ember
-- edge, Muscles.Body pump parts) and dumbbell moves draw a pale smear arc behind the hands. Our LOADLINE look (matte
-- carbon, chalk, brass, ember, Montserrat), not Silver's. Nothing fails: letting the meter drop only slows the reps; AUTO
-- reps never show the meter (it shows only while you tap). Hidden in the tutorial. MachineClient calls Tap / Rep inline.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Loadline = require(Shared.UI.Loadline)
local Kit = require(Shared.UI.Kit)
local UIBus = require(Shared.UI.UIBus)

local RigCompat = require(Shared.RigCompat) -- (16 Dec, R6 switch: R15 part names -> the R6 limb)
-- (look E) white, ember when it drops, green when it is nearly up
local C = setmetatable({ Chalk = Color3.new(1, 1, 1), Ash = Color3.fromHex("#C9CDD4"), Brass = Color3.fromHex("#3DDC97"), Ember = Color3.fromHex("#FF8A3A") }, { __index = Loadline.Colors })
local function press(): string return require(Shared.UI.ActiveRep).TapWord() end
local F = Loadline.Fonts
local player = Players.LocalPlayer

local RepFeel = {}
local PUSH, DRAIN, SHOW_FOR = 0.14, 0.55, 2.5 -- fill a tap, drain a second once you stop, seconds shown after a tap

local ui = nil
local machineNow = nil -- (23 Dec) the machine of the last rep
local fill, lastTap, tapsThisRep, repN, lockUntil = 0, -math.huge, 0, 0, 0

local function build()
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.IgnoreGuiInset = "RepFeel", false, 5, true
	gui.Parent = player:WaitForChild("PlayerGui")
	local root = Instance.new("Frame")
	root.Name, root.BackgroundTransparency, root.AnchorPoint = "Meter", 1, Vector2.new(0, 0.5)
	root.Position, root.Size, root.Visible = UDim2.new(0.5, 150, 0.52, 0), UDim2.fromOffset(64, 196), false
	root.Parent = gui
	local sc = Instance.new("UIScale") sc.Parent = root
	local function rescale() sc.Scale = Kit.HudScale(1, 12) end
	rescale() Kit.OnScale(rescale)
	local title = Loadline.Text({ Name = "Title", Text = "PUSH", Size = UDim2.new(1, 0, 0, 18), TextXAlignment = Enum.TextXAlignment.Center, Parent = root }, "label")
	title.FontFace, title.TextSize = F.Title, 13
	local track = Loadline.Panel({ Name = "Track", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 22), Size = UDim2.fromOffset(18, 140), Parent = root }, "well")
	local bar = Instance.new("Frame")
	bar.Name, bar.AnchorPoint, bar.Position, bar.Size = "Fill", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -3), UDim2.new(1, -6, 0, 0)
	bar.BorderSizePixel, bar.BackgroundColor3, bar.ZIndex = 0, C.Chalk, 3
	bar.Parent = track
	local mark = Instance.new("Frame") -- the top quarter: where it turns brass
	mark.Name, mark.AnchorPoint, mark.Position, mark.Size = "Mark", Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.25, 0), UDim2.new(1, 4, 0, 1)
	mark.BorderSizePixel, mark.BackgroundColor3, mark.BackgroundTransparency, mark.ZIndex = 0, C.Brass, 0.3, 4
	mark.Parent = track
	local word = Loadline.Text({ Name = "Word", Text = "READY", Position = UDim2.new(0, -20, 0, 168), Size = UDim2.new(1, 40, 0, 24), TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.None, Parent = root }, "value")
	word.TextSize = 18
	local wordScale = Instance.new("UIScale") wordScale.Parent = word
	local top = Loadline.Text({ Name = "TopLine", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 74), Size = UDim2.fromOffset(420, 22), TextXAlignment = Enum.TextXAlignment.Center, RichText = true, Visible = false, Parent = gui }, "label")
	top.TextSize = 14
	ui = { gui = gui, root = root, title = title, bar = bar, word = word, wordScale = wordScale, top = top, sc = sc }
	require(Shared.UI.GlowHud).Push(track, bar, mark, title, word)
end

-- (19 Dec, verifier: phone + weight picker open, DONE and the readout move into the meter's spot right of the lifter and
-- the meter drew on them, "READY" over DONE) the meter steps left of whatever HUD control stands in its spot. Text that
-- draws on no background counts by its letters only (the readout box is mostly air).
local function drawnRect(o: GuiObject): (Vector2?, Vector2?)
	local lo, hi = nil, nil
	local list = o:GetDescendants()
	table.insert(list, o)
	for _, d in ipairs(list) do
		if not (d:IsA("GuiObject") and d.Visible) then continue end
		local p, z = d.AbsolutePosition, d.AbsoluteSize
		local isText = d:IsA("TextLabel") or d:IsA("TextButton")
		if d.BackgroundTransparency >= 0.95 then
			if not (isText and d.Text ~= "" and d.TextTransparency < 0.95) then continue end
			local tb = d.TextBounds
			local x = if d.TextXAlignment == Enum.TextXAlignment.Right then p.X + z.X - tb.X
				elseif d.TextXAlignment == Enum.TextXAlignment.Left then p.X else p.X + (z.X - tb.X) / 2
			p, z = Vector2.new(x, p.Y + (z.Y - tb.Y) / 2), tb
		end
		lo = if lo then Vector2.new(math.min(lo.X, p.X), math.min(lo.Y, p.Y)) else p
		hi = if hi then Vector2.new(math.max(hi.X, p.X + z.X), math.max(hi.Y, p.Y + z.Y)) else p + z
	end
	if not lo then return nil, nil end
	return lo, hi - lo
end
local function placeMeter()
	local gw, gh = ui.gui.AbsoluteSize.X, ui.gui.AbsoluteSize.Y
	local s = ui.sc.Scale
	local w, h, pad = 64 * s, 196 * s, 22 * s -- the word under the meter reaches ~20 px past each side
	local y0 = gh * 0.52 - h / 2
	-- every HUD control that may stand beside the lifter, by what it draws
	local rects = {}
	local pg = player.PlayerGui
	local hud = pg:FindFirstChild("MachineHud")
	local g = hud and hud:FindFirstChild("Root") and hud.Root:FindFirstChild("Group")
	local list = {}
	if g then for _, o in ipairs(g:GetChildren()) do table.insert(list, o) end end
	local ip = pg:FindFirstChild("IntensityPicker")
	if ip and ip.Enabled then local hold = ip:FindFirstChild("Holder") if hold then table.insert(list, hold) end end
	for _, o in ipairs(list) do
		if o:IsA("GuiObject") and o.Visible then
			local p, z = drawnRect(o)
			if p then table.insert(rects, { p, z }) end
		end
	end
	local function free(x: number): boolean
		if x - pad < 4 or x + w + pad > gw - 4 then return false end
		for _, r in ipairs(rects) do
			local p, z = r[1], r[2]
			if p.Y < y0 + h and p.Y + z.Y > y0 and p.X < x + w + pad + 6 and p.X + z.X > x - pad - 6 then return false end
		end
		return true
	end
	-- right of the lifter (PC, phone while just lifting); its mirror on the left; else just right of the left-strip
	-- controls, never past the lifter's edge (a06 + picker: tabs, lifter, DONE leave only that gap). No free spot: the
	-- meter hides (it is optional feedback; the reps still count)
	local right, left = gw * 0.5 + 150, gw * 0.5 - 150 - w
	local edge = 0
	for _, r in ipairs(rects) do
		local p, z = r[1], r[2]
		if p.X + z.X / 2 < gw * 0.5 and p.Y < y0 + h and p.Y + z.Y > y0 then edge = math.max(edge, p.X + z.X) end
	end
	local gap = edge + pad + 10
	local x = nil
	for _, c in ipairs({ right, left, gap }) do
		if free(c) and (c >= gw * 0.5 or c + w + pad <= gw * 0.5 - 40) then x = c break end
	end
	ui.hidden = x == nil
	if x then ui.root.Position = UDim2.fromOffset(x, y0 + h / 2) end
	-- (19 Dec, Doctor UI.Centre) the top line sits under the top bar, above the middle 50% on a short screen
	ui.top.Position = UDim2.new(0.5, 0, 0, math.min(74, math.floor(gh * 0.25 - 24)))
end

local function setWord(text: string, color: Color3, pop: boolean)
	if ui.word.Text ~= text then
		ui.word.Text, ui.word.TextColor3 = text, color
		if pop and not Loadline.Reduced() then
			ui.wordScale.Scale = 1.18
			TweenService:Create(ui.wordScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { Scale = 1 }):Play()
		end
	end
end

local function muscleParts(machine): { BasePart }
	local ok, Muscles = pcall(require, Shared.Config.Muscles)
	local character = player.Character
	local out, seen = {}, {}
	if not ok or not character or not machine then return out end
	for _, entry in ipairs(machine.muscles or {}) do
		local body = Muscles.Body and Muscles.Body[entry.id]
		for _, name in ipairs(body and body.pump or {}) do
			local part = RigCompat.Part(character, name)
			if part and not seen[part] then seen[part] = true table.insert(out, part) end
		end
	end
	return out
end

-- the lockout: a short chalk edge with an ember rim on the parts this machine trains
local function flash(machine)
	local character = player.Character
	if not character or character:GetAttribute("EquippedAura") then return end
	local h = Instance.new("Highlight")
	h.Name = "RepFlash"
	h.FillColor, h.OutlineColor = C.Chalk, C.Ember
	h.FillTransparency, h.OutlineTransparency = 0.72, 0.25
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	-- one Highlight on a temporary model of the parts is not possible (they belong to the character): adorn the first part,
	-- and the rest each get their own short one
	local parts = muscleParts(machine)
	if #parts == 0 then h:Destroy() return end
	for i, part in ipairs(parts) do
		local one = if i == 1 then h else h:Clone()
		one.Adornee = part
		one.Parent = part
		TweenService:Create(one, TweenInfo.new(0.24, Enum.EasingStyle.Quad), { FillTransparency = 1, OutlineTransparency = 1 }):Play()
		task.delay(0.26, function() one:Destroy() end)
	end
end

-- dumbbell moves: a pale smear arc behind each hand while the weight moves
local trails = setmetatable({}, { __mode = "k" })
local function smear(on: boolean)
	local character = player.Character
	if not character then return end
	for _, hand in ipairs({ "LeftHand", "RightHand" }) do
		local part = RigCompat.Part(character, hand)
		if part then
			local t = trails[part]
			if not t and on then
				local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
				a0.Name, a1.Name = "SmearA", "SmearB"
				local y = if part.Name == hand then 0 else -part.Size.Y * 0.5 + 0.35 -- (R6: the hand end of the arm)
				a0.Position, a1.Position = Vector3.new(0, y + 0.35, 0), Vector3.new(0, y - 0.35, 0)
				a0.Parent, a1.Parent = part, part
				t = Instance.new("Trail")
				t.Name, t.Attachment0, t.Attachment1 = "RepSmear", a0, a1
				t.Lifetime, t.MinLength, t.FaceCamera = 0.16, 0.05, true
				t.Color = ColorSequence.new(C.Chalk, Color3.fromRGB(176, 196, 214))
				t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) })
				t.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.2) })
				t.LightEmission, t.Enabled = 0.3, false
				t.Parent = part
				trails[part] = t
			end
			if t then t.Enabled = on end
		end
	end
end

function RepFeel.Tap()
	if not ui then build() end
	lastTap = os.clock()
	fill = math.min(1, fill + PUSH)
	tapsThisRep += 1
end

-- a rep starts: n = the rep number in this session, lockAt = seconds to the lockout, duration = the whole rep
function RepFeel.Rep(machine, n: number, lockAt: number?, duration: number?)
	if not ui then build() end
	repN, tapsThisRep, machineNow = n, 0, machine
	local lock = math.max(0.05, lockAt or 0.6)
	if machine and machine.dumbbell and not Loadline.Reduced() then
		smear(true)
		task.delay(lock + 0.05, function() smear(false) end)
	end
	task.delay(lock, function()
		flash(machine)
		if os.clock() - lastTap < SHOW_FOR then
			lockUntil = os.clock() + 0.4
			setWord("NICE!", C.Brass, true)
		end
	end)
end

RunService.RenderStepped:Connect(function(dt)
	if not ui then return end
	local now = os.clock()
	local on = now - lastTap < SHOW_FOR and not UIBus.TutorialRunning() and player:GetAttribute("AutoLiftOn") ~= true
		-- (23 Dec) one instruction at a time: a lift with the timing bar has no push meter, and none before the first rep says which it is
		and machineNow ~= nil and not require(Shared.UI.ActiveRep).Owns(machineNow)
	ui.root.Visible, ui.top.Visible = on, false -- (look E: the big count says it) -- (23 Dec: it was drawn over NEW PERSONAL RECORD)
	if not on then fill = math.max(0, fill - DRAIN * dt) return end
	placeMeter()
	if ui.hidden then ui.root.Visible = false end
	local draining = now - lastTap > 0.25
	if draining then fill = math.max(0, fill - DRAIN * dt) end
	local f01 = math.clamp(fill, 0, 1)
	ui.bar.Size = UDim2.new(1, -6, f01, -6 * f01)
	ui.bar.BackgroundColor3 = if fill >= 0.75 then C.Brass elseif draining and fill < 0.4 then C.Ember else C.Chalk
	if now < lockUntil then
		ui.title.Text, ui.title.TextColor3 = "REP!", C.Brass
	else
		ui.title.Text, ui.title.TextColor3 = "PUSH", C.Ash
		if tapsThisRep == 0 then setWord("READY", C.Ash, false)
		elseif tapsThisRep < 3 then setWord(press() .. "!", C.Chalk, true)
		else setWord(press() .. "!!", C.Ember, true) end
	end
	ui.top.Text = string.format('<font color="#F2F1ED">REP %d</font>  ·  DON\'T LET THE BAR DROP', repN)
end)

return RepFeel
