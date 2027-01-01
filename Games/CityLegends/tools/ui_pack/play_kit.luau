-- play_kit.luau: helpers for looking at screens in a Studio Play test. Put it in the place as ReplicatedStorage._PlayKit
-- (ModuleScript) before the Play, take it out before a save. On the CLIENT, once per Play:
--   _G.K = require(game.ReplicatedStorage:WaitForChild("_PlayKit"))   K.start(lang?, lowEnd?)  waits for the main menu
--   pick, then press Return. (MCP mouse clicks reach the game too, on turned windows as well: y = the picture's y - 58)
--   K.real() shows a true picture of what the player sees (screen_capture alone leaves the turned windows out); K.un() takes it away
--   K.phone()  every screen into an 812 x 375 box (needs workspace PreviewPhone = true, set in Edit)
--   K.pick(words, gui?, n?)   K.seq({ {words, gui?, n?}, ... }, gap?)  one button per Return
--   K.row(gui, word) smallest shown button with that name / word   K.shut() the X on top   K.lab(gui, text)   K.press(name, on)
--   K.shot(from, to, fov?, hideGui?) holds the camera   K.free() gives it back
--   K.see(gui?) selection off + errors + what is open    K.bad(gui) cut / tiny words, low or off-screen buttons
local p = game.Players.LocalPlayer
local GS, UIS = game:GetService("GuiService"), game:GetService("UserInputService")
local K = { errs = {}, seqLog = {} }
game:GetService("ScriptContext").Error:Connect(function(m, tr)
	for _, e in K.errs do if e.m == m then e.n += 1 return end end
	if #K.errs < 20 then table.insert(K.errs, { m = m, n = 1, tr = string.sub(tr or "", 1, 160) }) end
end)
function K.wrong() local o = {} for _, e in K.errs do table.insert(o, e.n .. "x " .. e.m .. " | " .. e.tr) end return "errs " .. #K.errs .. " " .. table.concat(o, "\n") end
function K.start(lang, lowEnd)
	workspace:SetAttribute("PreviewHour", 13)
	p:SetAttribute("TestDrive", true) p:SetAttribute("TestGearbox", "Auto") p:SetAttribute("TestLowEnd", lowEnd == true) p:SetAttribute("TestLang", lang or "en")
	local m = p.PlayerGui:WaitForChild("MainMenu", 90)
	local t = os.clock()
	while m and not m.Enabled and os.clock() - t < 30 do task.wait(0.5) end
	task.wait(5)
	K.phone()
	return K.wrong() .. "\n" .. K.open()
end
function K.phone()
	if not workspace:GetAttribute("PreviewPhone") then return end
	local W, H = 812, 375
	local cam = workspace.CurrentCamera.ViewportSize
	for _, g in p.PlayerGui:GetChildren() do
		if g:IsA("ScreenGui") and g.Name ~= "HudWarm" and g.Name ~= "Freecam" and g.Name ~= "MapWindow" then -- (the map window measures the real screen as it opens)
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
-- (24 Dec) a window stands on PackKit's glass: PlayerGui.Glass.Screen, attribute Of = the ScreenGui it belongs to
local function guiOf(o)
	local up = o
	while up and up.Parent and up.Parent.Name ~= "Glass" do up = up.Parent end
	local g = if up and up.Parent then p.PlayerGui:FindFirstChild(up:GetAttribute("Of") or "") else o:FindFirstAncestorOfClass("ScreenGui")
	return g, up ~= nil and up.Parent ~= nil and up or nil
end
K.guiOf = guiOf
local function roots(guiName)
	local o = { p.PlayerGui:FindFirstChild(guiName) }
	local glass = p.PlayerGui:FindFirstChild("Glass")
	if glass then for _, s in glass:GetChildren() do if s:GetAttribute("Of") == guiName then table.insert(o, s) end end end
	return o
end
function K.shown(o)
	while o and not o:IsA("LayerCollector") do
		if o:IsA("GuiObject") and not o.Visible then return false end
		o = o.Parent
	end
	return o ~= nil and o.Enabled
end
local function each(guiName)
	local o = {}
	for _, d in p.PlayerGui:GetDescendants() do
		if d:IsA("GuiButton") and K.shown(d) and (not guiName or (guiOf(d) or d).Name == guiName) then table.insert(o, d) end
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
	if not b then GS.SelectedObject = nil return "not found: " .. words end -- (a Return after this presses nothing)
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
function K.open() local o = {} for _, g in p.PlayerGui:GetChildren() do if g:IsA("LayerCollector") and g.Enabled then table.insert(o, g.Name) end end return table.concat(o, ", ") end
function K.off() K.phone() GS.SelectedObject = nil return K.open() end
function K.row(guiName, word)
	local best, size
	for _, d in each(guiName) do
		if d.Name ~= "Pad" and d.AbsoluteSize.X > 0 then
			local hit = string.find(d.Name, word, 1, true)
			if not hit then for _, t in d:GetDescendants() do if t:IsA("TextLabel") and string.find(t:GetAttribute("En") or t.Text, word, 1, true) then hit = true break end end end
			local a = d.AbsoluteSize.X * d.AbsoluteSize.Y
			if hit and (not size or a < size) then best, size = d, a end
		end
	end
	if not best then GS.SelectedObject = nil return "none: " .. word end
	best.Selectable = true GS.SelectedObject = best
	return best:GetFullName()
end
function K.lab(guiName, text)
	for _, root in roots(guiName) do
		for _, d in root:GetDescendants() do
			if d:IsA("TextLabel") and d.Text == text and K.shown(d) then
				local b = d
				while b and not b:IsA("GuiButton") do b = b.Parent end
				if b then GS.SelectedObject = b return b:GetFullName() end
			end
		end
	end
	GS.SelectedObject = nil
	return "none: " .. text
end
function K.shut()
	local best, order
	for _, d in each() do
		local g, screen = guiOf(d)
		local at = if screen then 1000 + screen.ZIndex else g.DisplayOrder
		if d.Name == "Close" and d.AbsoluteSize.X > 0 and g.Name ~= "ActivitiesHUD" and (not order or at >= order) then best, order = d, at end
	end
	GS.SelectedObject = best
	return best and best:GetFullName() or "none"
end
function K.press(name, on)
	for _, d in p.PlayerGui.TouchDrive:GetDescendants() do if d.Name == name and d:IsA("GuiButton") then d:SetAttribute("TestPress", on) return true end end
	return false
end
function K.un() local g = p.PlayerGui:FindFirstChild("CapShow") if g then g:Destroy() end end
function K.real()
	K.off() K.un() task.wait(0.3)
	local cap = nil
	game:GetService("CaptureService"):TakeScreenshotCaptureAsync(function(...) for _, a in { ... } do if typeof(a) ~= "EnumItem" then cap = a end end end, { UICaptureMode = Enum.UICaptureMode.All })
	local t = os.clock()
	while not cap and os.clock() - t < 8 do task.wait(0.1) end
	if not cap then return "no picture" end
	local g = Instance.new("ScreenGui")
	g.Name, g.DisplayOrder, g.IgnoreGuiInset = "CapShow", 5000, true
	local i = Instance.new("ImageLabel")
	i.Size, i.BackgroundColor3, i.BorderSizePixel = UDim2.fromScale(1, 1), Color3.new(), 0
	i.ImageContent = Content.fromObject(cap)
	i.Parent = g
	g.Parent = p.PlayerGui
	task.wait(0.5)
	return "ok"
end
local held, hidden = {}, {}
function K.free()
	for _, c in held do c:Disconnect() end
	for _, g in hidden do g.Enabled = true end
	held, hidden = {}, {}
end
function K.shot(from, to, fov, hideGui)
	K.free()
	local cam, busy = workspace.CurrentCamera, false
	local cf = CFrame.lookAt(from, to)
	local function set() if busy then return end busy = true cam.CFrame = cf cam.FieldOfView = fov or 70 busy = false end
	local R = game:GetService("RunService")
	held = { R.RenderStepped:Connect(set), R.Heartbeat:Connect(set), cam:GetPropertyChangedSignal("CFrame"):Connect(set) }
	if hideGui then for _, g in p.PlayerGui:GetChildren() do if g:IsA("ScreenGui") and g.Enabled then g.Enabled = false table.insert(hidden, g) end end end
	set()
end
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
function K.see(guiName) K.off() task.wait(0.4) return table.concat(K.seqLog, "\n") .. "\n" .. K.wrong() .. "\n" .. (guiName and K.list(guiName) or K.open()) end
-- words that run out of their label, buttons under 30 px high, things off the 812x375 screen
function K.bad(guiName)
	local o = {}
	local all = roots(guiName)
	local g = all[#all] -- (its window on the glass, if it has one)
	if not g then return "no screen named " .. guiName .. "; open: " .. K.open() end
	local ph = g and (g:FindFirstChild("PhonePreview") or (g:FindFirstChild("Preview") and g))
	local k = if ph then ph:FindFirstChildOfClass("UIScale").Scale else 1
	local box = if ph then { ph.AbsolutePosition, ph.AbsoluteSize } else { g.AbsolutePosition, g.AbsoluteSize } -- (without the phone frame: its own edges, they start above the top bar)
	for _, d in g:GetDescendants() do
		if d:IsA("GuiObject") and K.shown(d) and d.AbsoluteSize.X > 1 then
			local a, s = d.AbsolutePosition, d.AbsoluteSize
			local inScroll = d:FindFirstAncestorOfClass("ScrollingFrame") or (d:FindFirstAncestor("Symbols") and d:FindFirstAncestor("Pane")) -- (signs slide past the map's own edge, it cuts them)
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
