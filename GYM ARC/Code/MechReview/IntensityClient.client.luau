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
holder.Size = UDim2.fromOffset(330, 64)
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
local row, setActive = Loadline.Tabs(list, pick, { Size = UDim2.fromOffset(330, 28), Position = UDim2.new(0, 0, 1, 0), AnchorPoint = Vector2.new(0, 1) })
row:FindFirstChildOfClass("UIListLayout").HorizontalAlignment = Enum.HorizontalAlignment.Right
row.Parent = holder

local repeatBtn = Loadline.Button("Repeat last set", { Size = UDim2.fromOffset(150, 26), Position = UDim2.new(1, 0, 1, -34), AnchorPoint = Vector2.new(1, 1) }, { kind = "secondary", textSize = 13 })
repeatBtn.Parent = holder
repeatBtn.Visible = false
repeatBtn.Activated:Connect(function()
	local cur = PlateRack.Machine()
	local id = cur and lastPick[cur.id]
	if id and id ~= "PR" then pick(id) end
end)

-- the PR tab only lights up when a record is possible
local function tabOf(id: string): GuiObject?
	for _, d in ipairs(row:GetDescendants()) do
		if d:IsA("GuiButton") and d.Name == id then return d end
	end
	return nil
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
	local on = cur ~= nil and ratio ~= nil and panel ~= nil and panel.Visible and not busy
	holder.Visible = on
	if not on then return end
	if cur.id ~= lastMachine then
		lastMachine = cur.id
		chosenPR = false
	end
	-- sit on top of the rack, right edges lined up
	local p = panel.AbsolutePosition
	local inset = if panel:FindFirstAncestorOfClass("ScreenGui") and panel:FindFirstAncestorOfClass("ScreenGui").IgnoreGuiInset then 0 else game:GetService("GuiService"):GetGuiInset().Y
	holder.Position = UDim2.fromOffset(p.X + panel.AbsoluteSize.X, p.Y + inset - 6)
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
	local last = lastPick[cur.id]
	repeatBtn.Visible = last ~= nil and last ~= "PR" and last ~= level
end)
