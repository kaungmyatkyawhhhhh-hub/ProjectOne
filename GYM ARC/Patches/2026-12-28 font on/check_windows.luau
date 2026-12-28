-- Client datamodel, in a Play (temporary data). Paste the whole file into execute_luau (timeout 600).
-- Opens every window by itself and lists, per window: cut or broken words, words over each other, words off the screen or
-- out of their button, words under 5 px from the edge of their box, old fonts, and the smallest capital.
-- False alarms seen: "!" badges; left-aligned words in a column that has no drawn box (AuraRoll Side, Genetics Odds, Codes title).
-- Sizes: workspace.TestPhoneSize = Vector2.new(844,390) / (568,320) / (1024,768) / nil (this window). workspace.TestLowEnd = true = flat windows.
local TS = game:GetService("TextService")
local p = game.Players.LocalPlayer
local gui = p.PlayerGui
local cam = workspace.CurrentCamera
local function measure(text, font, size, width)
	local q = Instance.new("GetTextBoundsParams") q.Text, q.Font, q.Size, q.Width = text, font, size, width
	local ok, b = pcall(TS.GetTextBoundsAsync, TS, q) return ok and b or Vector2.zero
end
local function shown(o)
	local clip = nil local a = o
	while a and a ~= gui do
		if a:IsA("GuiObject") then
			if not a.Visible then return false end
			if a:IsA("CanvasGroup") and a.GroupTransparency > 0.9 then return false end
			if a ~= o and a.ClipsDescendants then local q, s = a.AbsolutePosition, a.AbsoluteSize local c = { q.X, q.Y, q.X+s.X, q.Y+s.Y }
				clip = clip and { math.max(clip[1],c[1]), math.max(clip[2],c[2]), math.min(clip[3],c[3]), math.min(clip[4],c[4]) } or c end
		elseif a:IsA("LayerCollector") and not a.Enabled then return false end
		a = a.Parent
	end
	return true, clip
end
local function zoom(o) local k, a = 1, o while a and a ~= gui do local s = a:FindFirstChildOfClass("UIScale") if s then k *= s.Scale end a = a.Parent end return k end
local function name(o) local n = o:GetFullName():gsub("^Players%.[^%.]+%.PlayerGui%.", "") return #n > 60 and "~" .. n:sub(-60) or n end
local function sweep()
	local view = cam.ViewportSize
	local list, bad = {}, {}
	for _, o in gui:GetDescendants() do
		if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.TextTransparency < 0.9 and o.Text:gsub("<[^>]*>", ""):find("%S") then
			local ok, clip = shown(o)
			local q, s, b = o.AbsolutePosition, o.AbsoluteSize, o.TextBounds
			if ok and s.X > 2 and b.X > 0 and q.X < view.X and q.Y < view.Y and q.X+s.X > 0 and q.Y+s.Y > 0 then
				local x = o.TextXAlignment == Enum.TextXAlignment.Left and q.X or o.TextXAlignment == Enum.TextXAlignment.Right and q.X+s.X-b.X or q.X+(s.X-b.X)/2
				local y = o.TextYAlignment == Enum.TextYAlignment.Top and q.Y or o.TextYAlignment == Enum.TextYAlignment.Bottom and q.Y+s.Y-b.Y or q.Y+(s.Y-b.Y)/2
				local r = { x, y, x+b.X, y+b.Y }
				local hidden = clip and (r[1] < clip[1]-2 or r[2] < clip[2]-2 or r[3] > clip[3]+2 or r[4] > clip[4]+2)
				if not hidden then table.insert(list, { o = o, r = r, text = o.Text:gsub("<[^>]*>", "") }) end
			end
		end
	end
	local least, who = 1e9, ""
	for _, t in list do
		local o, k = t.o, zoom(t.o)
		local font, b = o.FontFace, o.TextBounds / k
		local why = {}
		if (font.Family:find("Oswald") or font.Family:find("Luckiest")) and not o:FindFirstAncestor("Ladder") then table.insert(why, "old font") end
		local size = o.TextSize
		if o.TextScaled then
			local lo, hi = 1, 100
			for _ = 1, 9 do local m = (lo+hi)/2 local got = measure(t.text, font, math.floor(m), o.TextWrapped and b.X+1.5 or 4000) if got.X <= b.X+1.5 and got.Y <= b.Y+1.5 then lo = m else hi = m end end
			size = math.floor(lo)
		end
		local cap = size * 0.574 * k
		-- (names over heads and boards in the world are not menu words)
		if cap < least and o:FindFirstAncestorWhichIsA("ScreenGui") then least, who = cap, t.text:sub(1,30) end
		-- TextFits says false on a word that fills its own box exactly: that one is not cut
		if not o.TextFits and not (not o.TextScaled and not o.TextWrapped and o.TextBounds.X <= o.AbsoluteSize.X+1.5 and o.TextBounds.Y <= o.AbsoluteSize.Y+1.5) then table.insert(why, "cut") end
		if o.TextTruncate ~= Enum.TextTruncate.None and not o.TextWrapped and measure(t.text, font, size, 4000).X > o.AbsoluteSize.X/k+1.5 then table.insert(why, "dots") end
		if o.TextWrapped then for word in t.text:gmatch("%S+") do if measure(word, font, size, 4000).X > o.AbsoluteSize.X/k+1.5 then table.insert(why, "word broken? "..word) break end end end
		if t.r[1] < -2 or t.r[3] > view.X+2 or t.r[4] > view.Y+2 then table.insert(why, "off screen") end
		local button = o:FindFirstAncestorWhichIsA("GuiButton")
		if button then local q, s = button.AbsolutePosition, button.AbsoluteSize
			if s.X > 40 and (t.r[1] < q.X-3 or t.r[3] > q.X+s.X+3) then table.insert(why, "pokes out of button " .. math.floor(math.max(q.X-t.r[1], t.r[3]-q.X-s.X))) end end
		local a = o.Parent
		while a and a ~= gui do
			if a:IsA("GuiObject") and a.AbsoluteSize.X >= 100 and a.AbsoluteSize.Y >= 80 then break end
			a = a.Parent
		end
		if a and a ~= gui and a.AbsoluteSize.X < view.X*0.6 and not a:IsA("ScrollingFrame") and not o:FindFirstAncestor("Badge") then
			local left, right = t.r[1]-a.AbsolutePosition.X, a.AbsolutePosition.X+a.AbsoluteSize.X-t.r[3]
			if math.min(left, right) < 5 then table.insert(why, `near edge L{math.floor(left)} R{math.floor(right)} ({a.Name})`) end
		end
		if #why > 0 then table.insert(bad, `{name(o)} "{t.text:sub(1,30)}": {table.concat(why, ", ")}`) end
	end
	for i = 1, #list do for j = i+1, #list do
		local a, c = list[i], list[j]
		if a.text:upper() ~= c.text:upper() and a.o:FindFirstAncestorWhichIsA("LayerCollector") == c.o:FindFirstAncestorWhichIsA("LayerCollector") and not a.o:IsAncestorOf(c.o) and not c.o:IsAncestorOf(a.o) then
			local ha, hc = a.r[4]-a.r[2], c.r[4]-c.r[2]
			local w = math.min(a.r[3], c.r[3]) - math.max(a.r[1], c.r[1])
			local h = math.min(a.r[4]-ha*0.18, c.r[4]-hc*0.18) - math.max(a.r[2]+ha*0.18, c.r[2]+hc*0.18)
			if w > 3 and h > 3 then table.insert(bad, `overlap "{a.text:sub(1,20)}" x "{c.text:sub(1,20)}" ({math.floor(w)}x{math.floor(h)}) {name(a.o)}`) end
		end
	end end
	return #list, math.floor(least*10)/10, who, bad
end
local WINDOWS = { "-HUD", "OpenShop:Passes", "OpenShop:Auras", "OpenShop:Boosts", "OpenShop:Bundles", "OpenInventory", "OpenInventory:Auras", "OpenInventory:Skins", "OpenAgency", "OpenMuscles", "OpenQuests", "OpenSettings", "OpenCodes", "OpenProfile", "OpenRanks", "OpenRoad", "OpenAuraRoll", "OpenBoostShop", "OpenNeeds", "OpenGenetics", "OpenHallOfFame", "OpenStarTrack", "OpenCalendar" }
local out = {}
for _, w in WINDOWS do
	workspace:SetAttribute("TestOpenWindow", "x") workspace:SetAttribute("TestOpenWindow", "")
	task.wait(0.4)
	if w ~= "-HUD" then workspace:SetAttribute("TestUIBus", "") workspace:SetAttribute("TestUIBus", w) end
	task.wait(1.6)
	local n, least, who, bad = sweep()
	local seen = {} for _, b in bad do seen[b] = true end
	for _, sc in gui:GetDescendants() do
		if sc:IsA("ScrollingFrame") and shown(sc) and sc.AbsoluteWindowSize.Y > 60 and w ~= "-HUD" then
			local start = sc.CanvasPosition
			local max = sc.AbsoluteCanvasSize.Y - sc.AbsoluteWindowSize.Y
			local y, steps = 0, 0
			while y < max and steps < 8 do
				y = math.min(max, y + sc.AbsoluteWindowSize.Y*0.8) steps += 1
				sc.CanvasPosition = Vector2.new(0, y) task.wait(0.25)
				local _, l2, w2, more = sweep()
				if l2 < least then least, who = l2, w2 end
				for _, b in more do if not seen[b] then seen[b] = true table.insert(bad, b) end end
			end
			sc.CanvasPosition = start
		end
	end
	table.insert(out, `== {w}: {n} texts, smallest capital {least} ("{who}"), {#bad} faults, open={tostring(p:GetAttribute("WindowOpen"))}`)
	for i = 1, math.min(#bad, 8) do table.insert(out, "   " .. bad[i]) end
end
workspace:SetAttribute("TestOpenWindow", "x") workspace:SetAttribute("TestOpenWindow", "")
return table.concat(out, "\n") .. "\nview " .. tostring(cam.ViewportSize)
