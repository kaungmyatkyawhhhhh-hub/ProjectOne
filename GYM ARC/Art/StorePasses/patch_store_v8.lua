-- store-design v8 (7 Dec, owner via founder: "so many things like these and they look placeholder"):
--  * the North Star stock line is a real Kit.Bar (the kit's track + metal fill + gain shine), filled by the LIVE count
--    (left / stock), never the plain gold strip;
--  * "ON SALE UNTIL 7 JAN" becomes a live countdown to the real endsAt ("ENDS IN 31D 4H", under a day "ENDS IN 5:32:10"),
--    ticking once a second while the Store is open on Auras;
--  * every perk chip stays a Kit.Tag (flat-pills is rebuilding Kit.Tag itself; the fix lands here too) with short words:
--    number + one word ("+10% SPURT", "+20% PRIZES").
-- Runs after v6/v6b/v7. Honest: the bar and the countdown read only LimitedService's live numbers and Config's endsAt.
local SSS = game:GetService("ScriptEditorService")

local sc = game.StarterPlayer.StarterPlayerScripts.StoreClient
local src = sc.Source
local function rep(old, new)
	local a = string.find(src, old, 1, true)
	assert(a, "not found: " .. old:sub(1, 80))
	assert(not string.find(src, old, a + 1, true), "twice: " .. old:sub(1, 80))
	src = src:sub(1, a - 1) .. new .. src:sub(a + #old)
end

-- 1. short chip words (number + one word)
rep([[	local function perkWords(aura): { string }
		local list = {}]], [[	-- (v8) a chip says number + one word: the long names get their short word
	local SHORT = { ["SPURT PROGRESS"] = "SPURT", ["SHOW PRIZES"] = "PRIZES", ["EVERYTHING"] = "ALL STATS" }
	local function shortPerk(text: string): string
		text = string.upper(text)
		local num, rest = string.match(text, "^([%+%d%.%%X]+)%s+(.+)$")
		if num and SHORT[rest] then return num .. " " .. SHORT[rest] end
		return text
	end
	local function endsIn(item): string
		local s = math.max(0, (item.endsAt or 0) - os.time())
		local d, h, m = s // 86400, (s % 86400) // 3600, (s % 3600) // 60
		if d >= 1 then return "ENDS IN " .. d .. "D " .. h .. "H" end
		return string.format("ENDS IN %d:%02d:%02d", h, m, s % 60)
	end
	local function perkWords(aura): { string }
		local list = {}]])
rep([[			if word ~= "" then table.insert(list, string.upper(word)) end]], [[			if word ~= "" then table.insert(list, shortPerk(word)) end]])
rep([[			pill = Kit.Tag(string.upper(aura.bonus), GOLD, { Name = "PerkPill",]], [[			pill = Kit.Tag(shortPerk(aura.bonus), GOLD, { Name = "PerkPill",]])

-- 2. the stock line: Kit.Bar, filled by the live count
rep([=[			local track = New("Frame", { Name = "Track", BackgroundColor3 = Color3.fromHex("#24190B"), Size = UDim2.new(1, 0, 0, 16), ZIndex = 6, Parent = box }, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
				New("UIStroke", { Color = Color3.fromHex("#B68739"), Thickness = 1.5 }),
			})
			New("Frame", { Name = "Fill", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = 7, Parent = track }, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
				New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#FFE05C"), Color3.fromHex("#B87509")) }),
				New("Frame", { Name = "Shine", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.6, BorderSizePixel = 0, Position = UDim2.fromOffset(4, 2),
					Size = UDim2.new(1, -8, 0, 3), ZIndex = 8 }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
			})
			local count = Kit.Text({ Name = "Count", Text = "", Font = "Chunky", TextSize = 13, Size = UDim2.fromScale(1, 1), ZIndex = 9, Parent = track })
			count:SetAttribute("AllowSmall", true)]=], [=[			-- (v8) the kit's own bar: track, metal fill, gain shine; its label is the live count
			local track, setBar = Kit.Bar(GOLD, { Name = "Track", Size = UDim2.new(1, 0, 0, 18), ZIndex = 6, Parent = box }, { text = true, textSize = 12 })
			card.stockBar = setBar
			local count = track:FindFirstChild("Text")
			if count then count.Name = "Count" count:SetAttribute("AllowSmall", true) end]=])
rep([[		local track = box.Track
		local frac = if left and stock and stock > 0 then math.clamp(left / stock, 0, 1) else 0
		track.Fill.Size = UDim2.fromScale(math.max(frac, if frac > 0 then 0.06 else 0), 1)
		track.Fill.Visible = frac > 0
		track.Count.Text = if serial]], [[		local frac = if serial then 1 elseif left and stock and stock > 0 then math.clamp(left / stock, 0, 1) else 0
		local countText = if serial]])
rep([[			elseif state == "soldout" then "SOLD OUT" elseif state == "ended" then "ENDED" else ""
		box.Date.Text = if state == "ended" then "NO LONGER FOR SALE" else ("ON SALE UNTIL " .. string.upper(limitedEnds(lim)))]],
	[[			elseif state == "soldout" then "SOLD OUT" elseif state == "ended" then "ENDED" else ""
		if card.stockBar then card.stockBar(frac, countText) end
		card.countdownOf = if state == "on" and not serial then lim else nil
		box.Date.Text = if state == "ended" then "NO LONGER FOR SALE" elseif serial then ("SALE ENDS " .. string.upper(limitedEnds(lim))) else endsIn(lim)]])

-- 3. the countdown ticks once a second (inside the existing Heartbeat, before the reduced-motion return)
rep([[		if not modal.isOpen() or currentTab ~= "Auras" then return end
		if Theme.ReducedMotion and Theme.ReducedMotion() then return end
		local t = os.clock()]], [[		if not modal.isOpen() or currentTab ~= "Auras" then return end
		local now = os.time()
		if now ~= lastTick then
			lastTick = now
			for _, c in pairs(cards) do
				local box = c.countdownOf and c.cell.Visible and c.tile:FindFirstChild("Showpiece")
				if box and box:FindFirstChild("Date") then box.Date.Text = endsIn(c.countdownOf) end
			end
		end
		if Theme.ReducedMotion and Theme.ReducedMotion() then return end
		local t = os.clock()]])
rep([[RunService.Heartbeat:Connect(function()
		if not modal.isOpen()]], [[local lastTick = 0
	RunService.Heartbeat:Connect(function()
		if not modal.isOpen()]])

local fn, err = loadstring(src)
assert(fn, err)
SSS:UpdateSourceAsync(sc, function() return src end)
return "v8 applied"
