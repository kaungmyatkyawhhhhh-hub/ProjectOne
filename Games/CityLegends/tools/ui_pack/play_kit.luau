-- play_kit.luau: helpers for looking at screens in a Studio Play test (run on the CLIENT, once per Play).
--   _G.phone()  puts every screen into an 812 x 375 box (needs workspace PreviewPhone = true, set in Edit before Play)
--   _G.pick(words, guiName?, n?)  picks a button by its name / words; then press Return (MCP clicks don't reach the game)
--   _G.off()  takes the pick away before a picture;  _G.open()  names the open screens
local p = game.Players.LocalPlayer or game.Players.PlayerAdded:Wait()
workspace:SetAttribute("PreviewHour", 13)
p:SetAttribute("TestDrive", true)
p:SetAttribute("TestGearbox", "Auto")
p:SetAttribute("TestLowEnd", false)
_G.phone = function()
	if not workspace:GetAttribute("PreviewPhone") then
		return
	end
	local W, H = 812, 375
	local cam = workspace.CurrentCamera.ViewportSize
	for _, g in p.PlayerGui:GetChildren() do
		if g:IsA("ScreenGui") and g.Name ~= "HudWarm" and g.Name ~= "Freecam" then
			local phone = g:FindFirstChild("PhonePreview")
			if not phone then
				phone = Instance.new("Frame")
				phone.Name = "PhonePreview"
				phone.BackgroundTransparency = 1
				phone.AnchorPoint = Vector2.new(0.5, 0.5)
				phone.Position = UDim2.fromScale(0.5, 0.5)
				phone.ClipsDescendants = true
				Instance.new("UIScale").Parent = phone
				phone.Parent = g
			end
			phone.Size = UDim2.fromOffset(W, H)
			phone:FindFirstChildOfClass("UIScale").Scale = math.min(cam.X / W, cam.Y / H)
			for _, c in g:GetChildren() do
				if c ~= phone and c:IsA("GuiObject") then
					c.Parent = phone
				end
			end
		end
	end
end
local function shown(o)
	while o and not o:IsA("ScreenGui") do
		if o:IsA("GuiObject") and not o.Visible then
			return false
		end
		o = o.Parent
	end
	return o ~= nil and o.Enabled
end
_G.pick = function(words, guiName, n)
	_G.phone()
	local found = {}
	for _, d in p.PlayerGui:GetDescendants() do
		if d:IsA("GuiButton") and shown(d) and (not guiName or d:FindFirstAncestorOfClass("ScreenGui").Name == guiName) then
			local hit = d.Name == words or (d:IsA("TextButton") and d.Text == words)
			if not hit then
				for _, t in d:GetDescendants() do
					if t:IsA("TextLabel") and (t.Text == words or t:GetAttribute("En") == words) then
						hit = true
						break
					end
				end
			end
			if hit then
				table.insert(found, d)
			end
		end
	end
	local b = found[n or 1]
	if not b then
		return "not found: " .. words
	end
	b.Selectable = true
	game:GetService("GuiService").SelectedObject = b
	return b:GetFullName() .. " (" .. #found .. ")"
end
_G.open = function()
	local o = {}
	for _, g in p.PlayerGui:GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled then
			table.insert(o, g.Name)
		end
	end
	return table.concat(o, ", ")
end
_G.off = function()
	_G.phone()
	game:GetService("GuiService").SelectedObject = nil
	return _G.open()
end
for _ = 1, 60 do
	if p.PlayerGui:FindFirstChild("MainMenu") and p.PlayerGui.MainMenu.Enabled then
		break
	end
	task.wait(0.5)
end
task.wait(4)
return "ready"
