-- IntensityClient (StarterPlayerScripts), 15 Dec 2026, mechanics review 2 P1 #2 + #3: TRAINING INTENSITY on the lift panel.
-- One LOADLINE tab row just above the plate rack: Light / Working / Heavy / PR attempt. A pick only loads the plates
-- (PlateRack.ApplyTarget: Light = 65% of LOAD BEST, Working = LOAD BEST, Heavy = 115% capped by what you can lift fresh,
-- PR attempt = your working max, only when that would be a new record); manual plates still work and the row shows the
-- level they land in (Config/Intensity: the server pays by the real load). "Repeat last set" re-loads the level you last
-- picked on this machine. Calm: no flashing, no numbers, one word per tab. Hidden in the tutorial, on pin / cardio
-- stations and while a moment (PR attempt, rank up) holds the screen.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Intensity = require(Shared.Config.Intensity)
local PlateRack = require(Shared.UI.PlateRack)
local PRAttempt = require(Shared.UI.PRAttempt)
local Loadline = require(Shared.UI.Loadline)
local Kit = require(Shared.UI.Kit)
local UIBus = require(Shared.UI.UIBus)
local Audio = require(Shared.Audio)
local MachineHudUI = require(Shared.UI.MachineHud)

local player = Players.LocalPlayer

local SHARE = { Light = Intensity.LightLoad, Heavy = Intensity.HeavyLoad }
local lastPick = {} -- machine id -> the level last picked there (this session)
local chosenPR = false

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.IgnoreGuiInset = "IntensityPicker", false, 6, true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local holder = Instance.new("Frame")
holder.Name, holder.BackgroundTransparency, holder.AnchorPoint = "Holder", 1, Vector2.new(1, 1)
holder.Size = UDim2.fromOffset(330, 88)
holder.Visible = false
holder.Parent = gui
local scale = Instance.new("UIScale")
scale.Parent = holder
local function rescale() scale.Scale = Kit.HudScale(1, 12) end
rescale()
Kit.OnScale(rescale)

local function pick(id: string)
	local cur = PlateRack.Machine()
	if not cur then return end
	chosenPR = false
	local ok
	if id == "Working" then
		ok = PlateRack.ApplyTarget(1) -- (your working max: the server's WORKING line)
	elseif id == "PR" then
		ok = PlateRack.CanPR() and PlateRack.ApplyTarget(nil, true)
		if ok then
			chosenPR = true
			PRAttempt.Arm(true)
			pcall(function() ReplicatedStorage.Remotes.MachineAction:FireServer("PRArm", true) end)
		end
	else
		ok = PlateRack.ApplyTarget(SHARE[id])
	end
	if id ~= "PR" then
		PRAttempt.Arm(false)
		if player:GetAttribute("PRAttemptArmed") then pcall(function() ReplicatedStorage.Remotes.MachineAction:FireServer("PRArm", false) end) end
	end
	if ok then
		lastPick[cur.id] = id
		pcall(Audio.PlayUI, "Click")
	else
		pcall(Audio.PlayUI, "Denied")
	end
end

local list = {}
for _, id in ipairs(Intensity.Order) do table.insert(list, { id = id, text = Intensity.Levels[id].word }) end
local glow = if require(Shared.Config.GlowUI).On("Hud") then require(Shared.UI.GlowHud) else nil -- (look E)
local row, setActive = (if glow then glow.Tabs else Loadline.Tabs)(list, pick, { Size = UDim2.fromOffset(330, 28), Position = UDim2.new(0, 0, 1, 0), AnchorPoint = Vector2.new(0, 1) })
row:FindFirstChildOfClass("UIListLayout").HorizontalAlignment = if glow then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Right
row.Parent = holder

local repeatBtn = if glow then glow.Small("Repeat last set", { Size = UDim2.fromOffset(150, 30), Position = UDim2.new(0, 150, 1, -40), AnchorPoint = Vector2.new(1, 1) }) else Loadline.Button("Repeat last set", { Size = UDim2.fromOffset(150, 26), Position = UDim2.new(1, 0, 1, -34), AnchorPoint = Vector2.new(1, 1) }, { kind = "secondary", textSize = 13 })
repeatBtn.Parent = holder
repeatBtn.Visible = false
repeatBtn.Activated:Connect(function()
	local cur = PlateRack.Machine()
	local id = cur and lastPick[cur.id]
	if id and id ~= "PR" then pick(id) end
end)

local function tabOf(id: string): GuiObject?
	for _, d in ipairs(row:GetDescendants()) do
		if d:IsA("GuiButton") and d.Name == id then return d end
	end
	return nil
end

-- (15 Dec, Silver's Gym study #2) the numbers before the set, one calm line over the row: 1RM, ~reps at this weight,
-- RECOMMENDED (the working weight) or TOO HEAVY over the 1RM; FATIGUE only after a long session
local info = Loadline.Text({ Name = "Numbers", Size = UDim2.fromOffset(330, 20), TextXAlignment = Enum.TextXAlignment.Right, RichText = true, TextTruncate = Enum.TextTruncate.None, Parent = holder }, "label")
if glow then
	info.TextXAlignment, info.TextSize, info.FontFace = Enum.TextXAlignment.Left, 17, require(Shared.UI.Glow).Black
	info.Position = UDim2.fromOffset(2, -4)
	info.TextStrokeColor3, info.TextStrokeTransparency = Color3.new(0, 0, 0), 0.6
	for _, mark in ipairs({ "KeepFont", "KeepColor" }) do info:SetAttribute(mark, true) end
end
local function lb(n: number): string
	local s = tostring(math.floor(n + 0.5))
	return s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "") .. " LB"
end
local function numbersText(level: string): string
	local ok, n = pcall(PlateRack.Numbers)
	if not ok or not n then return "" end
	if glow then -- (look E) one short line in plain words
		local tired = player:GetAttribute("Fatigue")
		if type(tired) == "number" and tired > 0 then return "<font color=\"#FF8A3A\">Tired " .. math.floor(tired * 100 + 0.5) .. "%</font>" end
		if n.over then return "<font color=\"#FF8A3A\">Too heavy</font>, your max is " .. string.lower(lb(n.oneRM)) end
		return (if n.reps then "About " .. n.reps .. (if n.reps == 1 then " rep" else " reps") else "Max " .. string.lower(lb(n.oneRM)))
			.. (if level == "Working" then "   <font color=\"#3DDC97\">Best for growing</font>" else "")
	end
	local parts = { "1RM <font color=\"#F2F1ED\">" .. lb(n.oneRM) .. "</font>" }
	if n.over then
		table.insert(parts, "<font color=\"#F17852\">TOO HEAVY · MAX " .. lb(n.oneRM) .. "</font>")
	else
		if n.reps then table.insert(parts, "≈ " .. n.reps .. (if n.reps == 1 then " REP" else " REPS")) end
		table.insert(parts, if level == "Working" then "<font color=\"#65C69B\">RECOMMENDED ✓</font>"
			else "<font color=\"#C49A48\">RECOMMENDED " .. lb(n.work) .. "</font>")
	end
	local fatigue = player:GetAttribute("Fatigue")
	if type(fatigue) == "number" and fatigue > 0 then
		table.insert(parts, "<font color=\"#F17852\">FATIGUE " .. math.floor(fatigue * 100 + 0.5) .. "%</font>")
	end
	return table.concat(parts, "  ·  ")
end

-- (18 Dec, owner on a phone: "screen is so packed") on a phone the four tabs stand in a narrow stack above DONE, right
-- edges lined up, so the row never runs across the lifter; no rail, no numbers line; "Repeat last set" on top
local layoutMode = nil
local pcLook = nil
local function setLayout(phone: boolean)
	local mode = if phone then "phone" else "pc"
	if mode == layoutMode then return end
	layoutMode = mode
	local list = (pcLook and pcLook.list) or row:FindFirstChildOfClass("UIListLayout")
	local rail = row:FindFirstChild("PinRail")
	if not pcLook then
		pcLook = { holder = holder.Size, rowSize = row.Size, rowPos = row.Position, rowAnchor = row.AnchorPoint, rep = repeatBtn.Position, tabs = {} }
		for _, b in ipairs(row:GetChildren()) do
			if b:IsA("TextButton") then
				local l = b:FindFirstChild("Label")
				pcLook.tabs[b] = { size = b.Size, auto = b.AutomaticSize, lSize = l and l.Size, lAuto = l and l.AutomaticSize, lWrap = l and l:IsA("TextLabel") and l.TextWrapped }
			end
		end
	end
	local W, H, GAP = 118, 32, 5
	local stackH = 4 * H + 3 * GAP
	if list then
		list.FillDirection = if phone then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal
		list.Padding = UDim.new(0, if phone then GAP else 6)
	end
	-- (19 Dec, verifier) PinRail is a Folder: hide the rail, sockets and pin inside it (the old line never ran, so the rail
	-- drew across AUTO REP on a phone)
	if rail then
		if rail:IsA("GuiObject") then rail.Visible = not phone end
		for _, d in ipairs(rail:GetChildren()) do if d:IsA("GuiObject") then d.Visible = not phone end end
	end
	info.Visible = not phone
	for b, look in pairs(pcLook.tabs) do
		local l = b:FindFirstChild("Label")
		b.AutomaticSize = if phone then Enum.AutomaticSize.None else look.auto
		b.Size = if phone then UDim2.fromOffset(W, H) else look.size
		if l then
			l.AutomaticSize = if phone then Enum.AutomaticSize.None else look.lAuto
			l.Size = if phone then (if glow then UDim2.new(1, -16, 1, -8) else UDim2.fromScale(1, 1)) else look.lSize
			-- (19 Dec, Doctor TEXTFIT) a 78 px tab: "PR attempt" goes on two lines
			if l:IsA("TextLabel") then l.TextWrapped = if phone then true else (look.lWrap == true) end
		end
	end
	-- (19 Dec, Doctor UI.Centre) phone: a 2x2 grid of 40 px tabs (it stands in the left strip above AUTO REP, see below)
	if not pcLook.list then pcLook.list, pcLook.repSize = list, repeatBtn.Size end
	if not pcLook.grid then
		local g = Instance.new("UIGridLayout")
		g.CellSize, g.CellPadding = UDim2.fromOffset(78, 40), UDim2.fromOffset(4, 4)
		g.SortOrder = if pcLook.list then pcLook.list.SortOrder else Enum.SortOrder.LayoutOrder
		pcLook.grid = g
	end
	if pcLook.list then pcLook.list.Parent = if phone then nil else row end
	pcLook.grid.Parent = if phone then row else nil
	if phone then
		holder.Size = UDim2.fromOffset(160, 84 + 36)
		row.AnchorPoint, row.Position, row.Size = Vector2.new(1, 1), UDim2.new(1, 0, 1, 0), UDim2.fromOffset(160, 84)
		repeatBtn.Size = UDim2.fromOffset(160, 30)
		repeatBtn.Position = UDim2.new(1, 0, 1, -(84 + 6))
	else
		holder.Size = pcLook.holder
		row.AnchorPoint, row.Position, row.Size = pcLook.rowAnchor, pcLook.rowPos, pcLook.rowSize
		repeatBtn.Size = pcLook.repSize
		repeatBtn.Position = pcLook.rep
	end
end
local lastMachine, shown = nil, nil
local acc = 0
RunService.RenderStepped:Connect(function(dt)
	acc += dt
	if acc < 0.15 then return end
	acc = 0
	local cur = PlateRack.Machine()
	local panel = PlateRack.Panel()
	local ratio = PlateRack.Ratio()
	local busy = PRAttempt.Active() or (UIBus.MomentBusy and UIBus.MomentBusy() and not chosenPR)
	-- (18 Dec, owner: "screen is so packed") the row lives inside the open CHANGE WEIGHT picker only: while lifting the
	-- screen keeps just the lift controls (it still sits on the DONE button, beside the column)
	local on = cur ~= nil and ratio ~= nil and panel ~= nil and panel.Visible and not busy and PlateRack.IsOpen()
	-- (18 Dec, phone test) during a set the PUSH meter (RepFeel.Meter) stands where the row sits on a phone: the row
	-- steps aside while they would overlap, and comes back between sets
	if on then
		local rf = player.PlayerGui:FindFirstChild("RepFeel")
		local meter = rf and rf:FindFirstChild("Meter")
		if meter and meter:IsA("GuiObject") and meter.Visible and rf.Enabled then
			local mp, ms = meter.AbsolutePosition, meter.AbsoluteSize
			local hp, hs = holder.AbsolutePosition, holder.AbsoluteSize
			local insetM = if rf.IgnoreGuiInset then 0 else game:GetService("GuiService"):GetGuiInset().Y
			mp = mp + Vector2.new(0, insetM)
			if mp.X < hp.X + hs.X and hp.X < mp.X + ms.X and mp.Y < hp.Y + hs.Y and hp.Y < mp.Y + ms.Y then on = false end
		end
	end
	holder.Visible = on
	if not on then return end
	setLayout(MachineHudUI.LayoutMode and MachineHudUI.LayoutMode() == "phone")
	-- (19 Dec, Doctor SPILL) the pin rail adds its sockets later (Loadline.TabPin): keep every piece hidden on a phone
	if layoutMode == "phone" then
		local bits = row:FindFirstChild("PinRail")
		if bits then for _, d in ipairs(bits:GetChildren()) do if d:IsA("GuiObject") and d.Visible then d.Visible = false end end end
	end
	if cur.id ~= lastMachine then
		lastMachine = cur.id
		chosenPR = false
	end
	-- sit on top of the rack, right edges lined up
	local p = panel.AbsolutePosition
	local sg = panel:FindFirstAncestorOfClass("ScreenGui")
	local inset = if sg and sg.IgnoreGuiInset then 0 else game:GetService("GuiService"):GetGuiInset().Y
	-- (19 Dec, Doctor UI.Centre) PC: the row stands LEFT of DONE, on DONE's line (above DONE it stood in the middle of the
	-- screen, and 58 px higher than meant: AbsolutePosition is below the top-bar inset and this gui ignores the inset)
	local gi0 = game:GetService("GuiService"):GetGuiInset().Y
	holder.Position = UDim2.fromOffset(p.X - 8, p.Y + panel.AbsoluteSize.Y + gi0)
	-- (19 Dec, Doctor UI.Centre) phone: DONE now sits low on the bottom edge, and the row above it stood in the middle of
	-- the screen; the tabs go to the left strip, their bottom just above AUTO REP (screen y = AbsolutePosition.Y + inset)
	if layoutMode == "phone" or require(Shared.Config.GlowUI).On("Hud") then -- (look E: over AUTO on a PC too)
		local auto = panel.Parent and panel.Parent:FindFirstChild("Auto")
		if auto and auto:IsA("GuiObject") and auto.Visible then
			local a = auto.AbsolutePosition
			local gi = game:GetService("GuiService"):GetGuiInset().Y
			holder.Position = UDim2.fromOffset(a.X + (if layoutMode == "phone" then 160 * scale.Scale else holder.AbsoluteSize.X), a.Y + gi - (if layoutMode == "phone" then 8 else 12))
		end
	end
	local level = if chosenPR and player:GetAttribute("PRAttemptArmed") then "PR" else Intensity.Of(ratio)
	if level ~= shown then
		shown = level
		setActive(level)
	end
	local pr = tabOf("PR")
	if pr then
		local can = PlateRack.CanPR()
		for _, t in ipairs(pr:GetDescendants()) do if t:IsA("TextLabel") then t.TextTransparency = if can or level == "PR" then 0 else 0.6 end end
	end
	info.Text = numbersText(level)
	local last = lastPick[cur.id]
	repeatBtn.Visible = last ~= nil and last ~= "PR" and last ~= level
end)
