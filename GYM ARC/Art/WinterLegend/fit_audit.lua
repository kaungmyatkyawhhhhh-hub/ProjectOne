-- FIT AUDIT (8 Dec 2026): run in the Client datamodel during Play. Opens the CHRISTMAS window page by page (and the HOW?
-- card) and reports, at the current screen size: a text that does not fit its box, and a text / bar that overlaps a button
-- it is not part of. Empty report = clean. Returns one line per page.
local Players = game:GetService("Players")
local gui = Players.LocalPlayer.PlayerGui
local cam = workspace.CurrentCamera
local function rect(g) return g.AbsolutePosition, g.AbsolutePosition + g.AbsoluteSize end
local function hit(a, b)
	local a1, a2 = rect(a)
	local b1, b2 = rect(b)
	local ix = math.min(a2.X, b2.X) - math.max(a1.X, b1.X)
	local iy = math.min(a2.Y, b2.Y) - math.max(a1.Y, b1.Y)
	return ix > 2 and iy > 2
end
local function shown(g)
	local p = g
	while p and p:IsA("GuiObject") do
		if not p.Visible then return false end
		p = p.Parent
	end
	return g.AbsoluteSize.X > 1 and g.AbsoluteSize.Y > 1
end
local function isButtonPart(g)
	local p = g
	while p do
		if p:IsA("GuiButton") and (p.Name == "Buy" or p.Name == "Open" or p.Name == "Go" or p.Name == "Invite") then return p end
		p = p.Parent
	end
	return nil
end
local function audit(root, tag)
	local problems = {}
	local buttons, things = {}, {}
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("GuiButton") and (d.Name == "Buy" or d.Name == "Open" or d.Name == "Go" or d.Name == "Invite") and shown(d) then table.insert(buttons, d) end
		if (d:IsA("TextLabel") and d.Text ~= "" and d.TextTransparency < 0.9) or d.Name == "Progress" or d.Name == "Bar" then
			if shown(d) and not isButtonPart(d) then table.insert(things, d) end
		end
	end
	for _, t in ipairs(things) do
		if t:IsA("TextLabel") and not t.TextFits and not t.TextScaled then
			table.insert(problems, "OVERFLOW " .. t:GetFullName():gsub("^.-Body%.", "") .. " '" .. t.Text:sub(1, 30) .. "'")
		end
		for _, b in ipairs(buttons) do
			if hit(t, b) and not t:IsDescendantOf(b) then
				table.insert(problems, "UNDER " .. b.Name .. ": " .. t:GetFullName():gsub("^.-Body%.", "") .. " '" .. (t:IsA("TextLabel") and t.Text:sub(1, 24) or t.Name) .. "'")
			end
		end
	end
	return tag .. ": " .. (#problems == 0 and "clean" or (#problems .. " problems\n  " .. table.concat(problems, "\n  ")))
end
local out = { "viewport " .. tostring(cam.ViewportSize) }
local xmas = gui:FindFirstChild("Christmas")
if xmas then
	xmas.Enabled = true
	local body = xmas:FindFirstChild("Body", true)
	local pages = {}
	for _, p in ipairs(body:GetChildren()) do if p:IsA("Frame") and ({ Rewards = 1, Climb = 1, Present = 1, Saturday = 1, Calendar = 1 })[p.Name] then pages[p.Name] = p end end
	for _, name in ipairs({ "Rewards", "Climb", "Saturday", "Present", "Calendar" }) do
		for n, p in pairs(pages) do p.Visible = n == name end
		task.wait(0.4)
		if pages[name] then table.insert(out, audit(pages[name], name)) end
	end
	for n, p in pairs(pages) do p.Visible = n == "Rewards" end
	-- a Kit.Badge (its "Edge" stroke) with a UIPadding: its gloss is pushed in from the ends = a second shape on the pill
	local padded = {}
	for _, d in ipairs(xmas:GetDescendants()) do
		local pad = d:IsA("GuiObject") and d:FindFirstChildOfClass("UIPadding")
		if pad and d:FindFirstChild("Edge") and (pad.PaddingLeft.Offset > 0 or pad.PaddingRight.Offset > 0) then table.insert(padded, d:GetFullName()) end
	end
	table.insert(out, "Badges: " .. (#padded == 0 and "clean" or ("PADDED " .. table.concat(padded, ", "))))
end
local how = gui:FindFirstChild("WinterLifts")
if how then
	how.Enabled = true
	task.wait(0.4)
	table.insert(out, audit(how, "HOW?"))
end
return table.concat(out, "\n")
