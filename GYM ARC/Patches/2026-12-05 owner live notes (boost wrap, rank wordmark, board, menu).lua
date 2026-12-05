-- GYM ARC patch, 5 Dec 2026 ~14:30 UTC (founder, owner's live notes). Tested in Studio, then that Studio window closed
-- before Team Create kept the edits. Run in the Command Bar / execute_luau (Edit) of the GYM ARC place. Each step asserts
-- its old text, so it fails loudly instead of double-patching.
local SES = game:GetService("ScriptEditorService")
local function patch(scr, list)
	local src = scr.Source
	for _, p in ipairs(list) do
		local a, b = src:find(p[1], 1, true)
		assert(a, scr.Name .. " not found: " .. p[1]:sub(1, 70))
		assert(not src:find(p[1], b + 1, true), scr.Name .. " twice: " .. p[1]:sub(1, 70))
		src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1)
	end
	assert(loadstring(src))
	SES:UpdateSourceAsync(scr, function() return src end)
end
local SPS = game.StarterPlayer.StarterPlayerScripts

-- 1) ActiveBoostsClient: the boost row wraps upward before the hotbar (it ran under slots 1-2 on a 1920 px PC)
patch(SPS.ActiveBoostsClient, {
	{ [[local MAX_SHOWN = 8 -- (31 Oct: 6 -> 8, the game passes and Roblox Plus have tiles now)]],
	  [[local MAX_SHOWN = 12 -- (31 Oct: 6 -> 8, the game passes and Roblox Plus have tiles now; 5 Dec: 12, the row wraps above the hotbar)]] },
	{ [[local started = false
local function step()]], [[-- (5 Dec, owner's live screenshot: 7 tiles + BOOST ran under hotbar slots 1-2 on a 1920 px PC) the row wraps upward
-- before the hotbar's first slot: tiles per line = the room left of the hotbar (all of MAX_SHOWN when there's no hotbar)
local LINE = TILE + GAP + 4 * SIZE -- (one line up: the tile, the gap, the "x2" tag's overhang)
local perRow = MAX_SHOWN + 2
local function measurePerRow(): number
	local hb = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("Hotbar")
	local slots = hb and hb:IsA("LayerCollector") and hb.Enabled and hb:FindFirstChild("Slots", true)
	if not (slots and slots:IsA("GuiObject") and slots.Visible and slots.AbsoluteSize.X > 4) then return MAX_SHOWN + 2 end
	local scale = row.AbsoluteSize.Y / TILE
	if scale <= 0.01 then return MAX_SHOWN + 2 end
	local room = (slots.AbsolutePosition.X - row.AbsolutePosition.X - 8) / scale
	return math.max(3, math.floor((room + GAP) / (TILE + GAP)))
end
local function cell(n: number): UDim2 -- n from 0
	return UDim2.fromOffset((n % perRow) * (TILE + GAP), -(n // perRow) * LINE)
end
local started = false
local function step()
	perRow = measurePerRow()]] },
	{ [[tile.frame.Position = UDim2.fromOffset((i - 1) * (TILE + GAP), 0)]], [[tile.frame.Position = cell(i - 1)]] },
	{ [[more.Position = UDim2.fromOffset(shownCount * (TILE + GAP), 0)]], [[more.Position = cell(shownCount)]] },
	{ [[plusTile.frame.Position = UDim2.fromOffset(count * (TILE + GAP), 0)]], [[plusTile.frame.Position = cell(count)]] },
	{ [[local height = if row.Visible and count > 0 then 10 + TILE + 4 * SIZE else 0]], [[local height = if row.Visible and count > 0 then 10 + TILE + 4 * SIZE + ((count - 1) // perRow) * LINE else 0]] },
	{ [[card.Position = UDim2.new(0, math.max(8, x - 6), 1, -(10 + TILE + 8))]], [[card.Position = UDim2.new(0, math.max(8, x - 6), 1, -(10 + TILE + 8) + tile.frame.Position.Y.Offset)]] },
})

-- 2) LeaderboardClient: back after RANKS / PROFILE closes; tap a row = PROFILE button
patch(SPS.LeaderboardClient, {
	{ [[local rows = {}
local function rowFor(other)]], [[local rows = {}
-- (owner, 5 Dec: "leaderboard shouldnt close after closing ranks menu"; "when u click a player on the leaderstats, it opens
-- like PROFILE button beside the name ... like tds") a tapped row shows PROFILE where its TOTAL was; RANKS and PROFILE
-- close the board while their window is up (it would sit over the window) and the board comes back when it closes
local selected = nil
local handOff -- (below, once setOpen exists)
local function selectRow(other)
	selected = other
	for o, row in pairs(rows) do
		local on = o == selected
		row.profile.Visible = on
		row.value.Visible = not on
		row.stroke.Thickness = if on then 2 else 1
		row.stroke.Transparency = if on then 0 elseif o == player then 0.35 else 0.86
	end
end
local function rowFor(other)]] },
	{ [[	row = { frame = frame, rank = rank, value = value, emblem = emblem, word = word }]],
	  [[	local tap = new("TextButton", { Name = "Tap", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = frame })
	local profile = Kit.Button("Quiet", "Profile", { Name = "Profile", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), ZIndex = 4, Parent = frame },
		{ width = 78, height = 26, textSize = 13 })
	profile.Visible = false
	tap.Activated:Connect(function()
		pcall(function() require(ReplicatedStorage.Shared.Audio).PlayUI("Click") end)
		selectRow(if selected == other then nil else other)
	end)
	profile.Activated:Connect(function()
		handOff("Profile", function() UIBus.OpenProfile:Fire(other.UserId) end)
	end)
	row = { frame = frame, rank = rank, value = value, emblem = emblem, word = word, profile = profile, stroke = frame:FindFirstChildOfClass("UIStroke") }]] },
	{ [[		if other.Parent ~= Players then row.frame:Destroy() rows[other] = nil end]],
	  [[		if other.Parent ~= Players then row.frame:Destroy() rows[other] = nil if selected == other then selected = nil end end]] },
	{ [[	else
		gui.Enabled = false
	end
end]], [[	else
		gui.Enabled = false
		selectRow(nil)
	end
end
local handToken = nil
handOff = function(guiName, fire)
	setOpen(false)
	fire()
	local token = {}
	handToken = token
	task.spawn(function()
		local pg = player:WaitForChild("PlayerGui")
		local window, started = nil, os.clock()
		repeat
			task.wait(0.1)
			window = pg:FindFirstChild(guiName)
		until (window and window:IsA("LayerCollector") and window.Enabled) or os.clock() - started > 3
		if not (window and window:IsA("LayerCollector") and window.Enabled) then return end
		while window.Parent and window.Enabled do task.wait(0.15) end
		task.wait(0.1)
		if handToken ~= token or open or UIBus.MenuOpen or UIBus.Training or Kit.ModalOpen() then return end
		setOpen(true)
	end)
end]] },
	{ [[	setOpen(false)
	UIBus.OpenRanks:Fire()]], [[	handOff("Ranks", function() UIBus.OpenRanks:Fire() end)]] },
})

-- 3) NameplateClient: the overhead rank = the RANKS window's drawn wordmark
patch(SPS.NameplateClient, {
	{ [[local LiftRanks = require(Shared.Config.LiftRanks)]], [[local LiftRanks = require(Shared.Config.LiftRanks)
local Wordmark = require(Shared.UI.Wordmark)
local UIFonts = require(Shared.UI.UIFonts)]] },
	{ [[	-- line 2
	local parts = {}
	local rankIndex = tonumber(other:GetAttribute("LiftRank"))
	local rank = rankIndex and LiftRanks.Ranks[rankIndex]
	if rank and rank.name then
		table.insert(parts, string.format('<font color="%s">%s</font>', rank.color or "#FFFFFF", rank.name))
	end]], [[	-- line 2 (owner, 5 Dec: "the overhead rank tag should have same font as the one in the ranks menu") the rank is the
	-- RANKS window's drawn wordmark (Wordmark "rank"), then ALTER n · [CREW] as text
	local parts = {}
	local rankIndex = tonumber(other:GetAttribute("LiftRank"))
	local rank = rankIndex and LiftRanks.Ranks[rankIndex]
	local rankLabel = entry.rank
	if rank and rank.name then
		local art = Wordmark.Get("rank", rank.name)
		rankLabel.Text = rank.name
		rankLabel.TextColor3 = LiftRanks.Color(rankIndex)
		rankLabel.UIAspectRatioConstraint.AspectRatio = if art then art.aspect else math.max(1, #rank.name * 0.62)
		local image = Wordmark.Apply(rankLabel, "rank", rank.name, { scale = 1.1 })
		if image then image.ImageTransparency = entry.fade end
		rankLabel.Visible = true
	else
		rankLabel.Visible = false
	end]] },
	{ [[	entry.sub.Text = table.concat(parts, '  <font color="#6B7280">·</font>  ')
	entry.sub.Visible = #parts > 0]], [[	local sep = '  <font color="#6B7280">·</font>  '
	local restText = table.concat(parts, sep)
	if restText ~= "" and rankLabel.Visible then restText = sep .. restText end
	entry.rest.Text = restText
	entry.rest.Visible = restText ~= ""
	local plain = string.gsub(restText, "<[^>]+>", "")
	-- (the line is 6 x 0.36 studs: ~16.7 heights wide; a capital is ~0.6 of a height)
	entry.rest.Size = UDim2.fromScale(math.min(1, (utf8.len(plain) or #plain) * 0.6 / 16.7), 1)
	entry.sub.Visible = rankLabel.Visible or restText ~= ""]] },
	{ [[	local sub = New("TextLabel", { Name = "Sub", BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0.6), Size = UDim2.fromScale(1, 0.38),
		TextScaled = true, RichText = true, FontFace = Theme.Fonts.Heading, TextColor3 = MUTED, Text = "", TextTransparency = fade, Parent = gui }, {
		New("UIStroke", { Color = INK, Thickness = 1.5, Transparency = fade }),
	})
	plates[other] = { gui = gui, name = name, sub = sub }]], [[	local sub = New("Frame", { Name = "Sub", BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0.62), Size = UDim2.fromScale(1, 0.36), Parent = gui }, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local rankLabel = New("TextLabel", { Name = "Rank", LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), TextScaled = true,
		FontFace = UIFonts.Display, Text = "", TextTransparency = fade, Visible = false, Parent = sub }, {
		New("UIAspectRatioConstraint", { AspectRatio = 3, DominantAxis = Enum.DominantAxis.Height }),
		New("UIStroke", { Color = INK, Thickness = 1.5, Transparency = fade }),
	})
	local rest = New("TextLabel", { Name = "Rest", LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.fromScale(0.4, 1), TextScaled = true, RichText = true,
		FontFace = Theme.Fonts.Heading, TextColor3 = MUTED, Text = "", TextTransparency = fade, Parent = sub }, {
		New("UIStroke", { Color = INK, Thickness = 1.5, Transparency = fade }),
	})
	plates[other] = { gui = gui, name = name, sub = sub, rank = rankLabel, rest = rest, fade = fade }]] },
})

-- 4) SideMenu: no full-screen shield under the open MENU drawer (camera works; an outside click no longer closes it)
patch(game.ReplicatedStorage.Shared.UI.SideMenu, {
	{ "\tshield.Visible = show\n", "\t-- (owner, 5 Dec: \"when i open menu ... i cant move my camera around and also when i click somewhere that is not the menu ... the\n\t-- menu closes\") no full-screen shield: the world stays live under the open drawer; MENU closes it (and a window, a\n\t-- machine or a top card)\n\tshield.Visible = false\n" },
})
return "patched"
