-- play_kit.luau: helpers for looking at screens in a Studio Play test. Put it in the place as ReplicatedStorage._PlayKit
-- (ModuleScript) before the Play, take it out before a save. On the CLIENT, once per Play:
--   workspace:SetAttribute("PreviewHour", 13), player attributes TestDrive true, TestGearbox "Auto", TestLowEnd true / false
--   _G.K = require(game.ReplicatedStorage._PlayKit)      (MCP mouse clicks don't reach the game: pick, then press Return)
--   K.phone()  every screen into an 812 x 375 box (needs workspace PreviewPhone = true, set in Edit)
--   K.pick(words, gui?, n?)   K.seq({ {words, gui?, n?}, ... }, gap?)  one button per Return
--   K.see(gui?) selection off + errors + what is open    K.bad(gui) cut / tiny words, low or off-screen buttons
local p = game.Players.LocalPlayer
local GS, UIS = game:GetService("GuiService"), game:GetService("UserInputService")
local K = { errs = {}, seqLog = {} }
game:GetService("ScriptContext").Error:Connect(function(m, tr) if #K.errs < 40 then table.insert(K.errs, m .. " | " .. string.sub(tr or "", 1, 160)) end end)
function K.phone()
	if not workspace:GetAttribute("PreviewPhone") then return end
	local W, H = 812, 375
	local cam = workspace.CurrentCamera.ViewportSize
	for _, g in p.PlayerGui:GetChildren() do
		if g:IsA("ScreenGui") and g.Name ~= "HudWarm" and g.Name ~= "Freecam" then
			local phone = g:FindFirstChild("PhonePreview")
			if not phone then
				phone = Instance.new("Frame")
				phone.Name = "PhonePreview" phone.BackgroundTransparency = 1 phone.AnchorPoint = Vector2.new(0.5, 0.5)
				phone.Position = UDim2.fromScale(0.5, 0.5) phone.ClipsDescendants = true
				Instance.new("UIScale").Parent = phone
				phone.Parent = g
			end
			phone.Size = UDim2.fromOffset(W, H)
			phone:FindFirstChildOfClass("UIScale").Scale = math.min(cam.X / W, cam.Y / H)
			for _, c in g:GetChildren() do if c ~= phone and c:IsA("GuiObject") and c.Name ~= "Opening" then c.Parent = phone end end -- (the crate opening fits itself to the screen)
		end
	end
end
function K.shown(o)
	while o and not o:IsA("ScreenGui") do
		if o:IsA("GuiObject") and not o.Visible then return false end
		o = o.Parent
	end
	return o ~= nil and o.Enabled
end
local function each(guiName)
	local o = {}
	for _, d in p.PlayerGui:GetDescendants() do
		if d:IsA("GuiButton") and K.shown(d) and (not guiName or d:FindFirstAncestorOfClass("ScreenGui").Name == guiName) then table.insert(o, d) end
	end
	return o
end
function K.pick(words, guiName, n)
	K.phone()
	local found = {}
	for _, d in each(guiName) do
		local hit = d.Name == words or (d:IsA("TextButton") and (d.Text == words or d:GetAttribute("En") == words))
		if not hit then for _, t in d:GetDescendants() do if t:IsA("TextLabel") and (t.Text == words or t:GetAttribute("En") == words) then hit = true break end end end
		if hit then table.insert(found, d) end
	end
	local b = found[n or 1]
	if not b then return "not found: " .. words end
	b.Selectable = true
	GS.SelectedObject = b
	return b:GetFullName() .. " (" .. #found .. ")"
end
function K.list(guiName)
	local o = {}
	for _, d in each(guiName) do
		local w = {}
		if d:IsA("TextButton") and d.Text ~= "" then table.insert(w, d.Text) end
		for _, t in d:GetDescendants() do if t:IsA("TextLabel") and t.Text ~= "" then table.insert(w, t.Text) end end
		table.insert(o, d.Name .. "=" .. table.concat(w, "/"))
	end
	return table.concat(o, " | ")
end
function K.open() local o = {} for _, g in p.PlayerGui:GetChildren() do if g:IsA("ScreenGui") and g.Enabled then table.insert(o, g.Name) end end return table.concat(o, ", ") end
function K.off() K.phone() GS.SelectedObject = nil return K.open() end
function K.seq(list, gap)
	K.seqLog = {}
	local i = 1
	local function go()
		local s = list[i]
		if s then table.insert(K.seqLog, tostring(K.pick(s[1], s[2], s[3]))) else K.off() end
	end
	go()
	if K.conn then K.conn:Disconnect() end
	K.conn = UIS.InputBegan:Connect(function(inp)
		if inp.KeyCode == Enum.KeyCode.Return then
			i += 1
			task.delay(gap or 1.4, go)
			if i > #list then K.conn:Disconnect() end
		end
	end)
	return K.seqLog[1]
end
-- for a picture: selection off, what went wrong, what is on
function K.see(guiName) K.off() task.wait(0.4) return table.concat(K.seqLog, "\n") .. "\nerrs " .. #K.errs .. " " .. table.concat(K.errs, "\n") .. "\n" .. (guiName and K.list(guiName) or K.open()) end
-- words that run out of their label, buttons under 30 px high, things off the 812x375 screen
function K.bad(guiName)
	local o = {}
	local g = p.PlayerGui:FindFirstChild(guiName)
	local ph = g and g:FindFirstChild("PhonePreview")
	local k = if ph then ph:FindFirstChildOfClass("UIScale").Scale else 1
	local box = if ph then { ph.AbsolutePosition, ph.AbsoluteSize } else { Vector2.zero, workspace.CurrentCamera.ViewportSize }
	for _, d in g:GetDescendants() do
		if d:IsA("GuiObject") and K.shown(d) and d.AbsoluteSize.X > 1 then
			local a, s = d.AbsolutePosition, d.AbsoluteSize
			local inScroll = d:FindFirstAncestorOfClass("ScrollingFrame")
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and d.TextTransparency < 1 and d.MaxVisibleGraphemes ~= 0 then
				if not d.TextFits then table.insert(o, "CUT '" .. d.Text .. "'") end
				if d.TextBounds.Y / k < 8.5 then table.insert(o, string.format("TINY %.1f '%s'", d.TextBounds.Y / k, d.Text)) end
			end
			if d:IsA("GuiButton") and s.Y / k < 28 then table.insert(o, string.format("LOW BUTTON %.0f %s", s.Y / k, d.Name)) end
			if d:IsA("GuiButton") and not inScroll and (a.X < box[1].X - 2 or a.Y < box[1].Y - 2 or a.X + s.X > box[1].X + box[2].X + 2 or a.Y + s.Y > box[1].Y + box[2].Y + 2) then table.insert(o, "OFF SCREEN " .. d.Name) end
		end
	end
	return if #o == 0 then "nothing bad" else table.concat(o, "; ", 1, math.min(#o, 30))
end
return K
