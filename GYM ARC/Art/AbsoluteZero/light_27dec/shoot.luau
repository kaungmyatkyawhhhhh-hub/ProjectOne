-- Run in a Play, CLIENT datamodel, after pasting AbsoluteZeroLight.luau into ReplicatedStorage.AZTest (ModuleScript made in the Play, gone when it stops).
-- Shows one look at a time on the own character: _G.AZ is not shared, so this whole block is a Script (RunContext = Client) reading an attribute:
--   workspace:SetAttribute("AZLook", "D_fountain")   "" = none      workspace:SetAttribute("AZBurst", os.clock()) = one rep
local AZ = require(game.ReplicatedStorage:WaitForChild("AZTest"))
local me = game.Players.LocalPlayer
local now
local function show()
	if now then now:Destroy() now = nil end
	local look = workspace:GetAttribute("AZLook")
	if me.Character and AZ.Has(look) then
		now = AZ.Build(me.Character, look, {})
		now:SetPower(1)
	end
end
-- every picture once as an ImageLabel: IsLoaded tells the truth, PreloadAsync doesn't
local gui = Instance.new("ScreenGui")
gui.Name = "AZLoad"
gui.Parent = me.PlayerGui
local seen, all = {}, {}
for _, look in AZ.Looks do for _, L in look do
	if not seen[L.tex] then
		seen[L.tex] = true
		local i = Instance.new("ImageLabel")
		i.Size, i.BackgroundTransparency, i.ImageTransparency, i.Image = UDim2.fromOffset(4, 4), 1, 0.9, L.tex
		i.Parent = gui
		table.insert(all, i)
	end
end end
task.delay(8, function()
	local bad = {}
	for _, i in all do if not i.IsLoaded then table.insert(bad, i.Image) end end
	workspace:SetAttribute("AZLoaded", #all .. " pictures, not loaded: " .. table.concat(bad, " "))
end)
workspace:GetAttributeChangedSignal("AZLook"):Connect(show)
workspace:GetAttributeChangedSignal("AZBurst"):Connect(function() if now then now:Burst(false) end end)
show()
