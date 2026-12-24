-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- ONE LOOK FOR EVERY WINDOW (switch IconRest, off; works only with IconSkin). Last of all, on the game as v4849 left it. Run 0_modules.luau first.
-- UI/IconMenus/Dress dresses every older window; Xmas draws all its pages; boost labels, Top list, phone controls. Studio: workspace attribute TestIconRest = true.
local REST = "(function() local look = require(game:GetService(\"ReplicatedStorage\"):WaitForChild(\"Shared\"):WaitForChild(\"Config\"):WaitForChild(\"GlowUI\")) return look.On(\"IconRest\") and look.On(\"IconSkin\") end)()"
local function hook(at: string, kind: string, args: string) return { at, "\n-- (24 Dec) the bright look on every window (switch IconRest)\nif " .. REST .. " then require(" .. (if kind == "Loadline" then "UI" else "script.Parent") .. ":WaitForChild(\"IconMenus\"):WaitForChild(\"Dress\"))." .. kind .. "(" .. args .. ") end" .. at } end
local PATCH = {
	{ S.Config.GlowUI, { { "	IconLive = ", "	IconPoses = false, -- (25 Dec) the Poses window: your real character on the left, eight colour cards on the right (needs IconSkin)\n	IconRest = false, -- (bright look) every other window too: Pass, Trainers, Genes, Crew, Poses, Settings, Physique, Home ... and the walking screen's labels\n	IconLive = " } } },
	{ S.UI.Loadline, { hook("\n\nreturn Loadline", "Loadline", "Loadline") } },
	{ S.UI.Theme, { { "local CASCADE_STEP, CASCADE_MAX = 0.03, 0.42", "local CASCADE_STEP, CASCADE_MAX = 0.05, 0.4" }, hook("\n\nreturn Theme", "Theme", "Theme") } },
	{ S.UI.Kit, { hook("\n\nreturn Kit", "Kit", "Kit, Theme") } },
	-- the Shop's packs: two sizes of words on a card, what is inside, nothing shouted
	{ S.UI.GlowStore, {
		{ "			if #extra > 0 and not lim then line = ", "			if skin and #extra > 1 and not entry.isXPass and not lim then\n				table.remove(extra, 1)\n				for i, more in ipairs(extra) do extra[i] = require(script.Parent.IconMenus.Dress).Write(more) end\n			end\n			if #extra > 0 and not lim then line = " },
		{ "			local es = if ph then 12.5 else 16\n", "			local es = if skin then ls elseif ph then 12.5 else 16\n			if skin and not lim then\n				-- (the picture keeps a third of the card: what does not fit is on the item's own page)\n				local function high(): number\n					local n = rowsOf(line, ls, w - 2 * pad) * 1.219\n					for _, more in ipairs(extra) do n += rowsOf(more, es, w - 2 * pad) * 1.42 end\n					return n * ls\n				end\n				while #extra > 0 and by - high() - ns * 1.219 - 20 < h * 0.32 do table.remove(extra) end\n			end\n" },
		{ "		local note = ctx.owners(entry)\n", "		if skin then\n			-- (nothing twice: a line that says the same as the one above it goes)\n			local function plain(text: string): string return (string.gsub(string.lower(text), \"[^%w]\", \"\")) end\n			local top, kept = plain(line), {}\n			for _, text in ipairs(lines) do\n				local p = plain(text)\n				if p ~= top and not (p == \"yoursforever\" and string.find(top, \"forever\", 1, true)) then table.insert(kept, text) end\n			end\n			lines = kept\n		end\n		local note = ctx.owners(entry)\n" },
	} },
	{ C.EmoteClient, {
		{ "title = \"Emotes\", icon = \"smile\", width = 540, height = 262, displayOrder = 24,\n	tabs = { { id = \"Poses\", text = \"Poses\", icon = \"biceps-flexed\" } } })", "title = \"Poses\", icon = \"smile\", width = 540, height = 262, displayOrder = 24 })" },
		{ "\nfor order, emote in ipairs(ShowOff.Emotes) do\n", [[

-- (25 Dec, switch IconPoses) Shared/UI/IconMenus/Poses draws this window: you on the left, eight colour cards on the right; a tap keeps it open
local iconPoses = require(Shared.Config.GlowUI).On("IconPoses") and require(Shared.Config.GlowUI).On("IconSkin")
if iconPoses then require(Shared.UI.IconMenus.Poses).Start({ modal = modal, list = ShowOff.Emotes, use = function(id) remote:FireServer(id) end }) end
for order, emote in ipairs(if iconPoses then {} else ShowOff.Emotes) do
]] },
	} },
	{ S.Config.Guides, { { "		{ target = \"Root.Group.Panel.Body.Grid.FrontDoubleBiceps\", line = \"Tap a pose to hit it.\" },", "		{ target = if require(script.Parent.GlowUI).On(\"IconPoses\") then \"IconPoses.GlowRoot.Stage.FrontDoubleBiceps\" else \"Root.Group.Panel.Body.Grid.FrontDoubleBiceps\", line = \"Tap a pose to hit it.\",\n			over = if require(script.Parent.GlowUI).On(\"IconPoses\") then \"IconPoses.GlowRoot.Stage.DexSpot\" else nil }," } } },
	-- (phone) the walk stick and the jump button leave while a window is open: they lay over its buttons
	{ C.JoystickClient, { { "	local want = not onMachine()\n", "	local want = not onMachine() and not (player:GetAttribute(\"WindowOpen\") == true and rest)\n" }, { "local function apply()\n", "local rest = " .. REST .. "\nlocal function apply()\n" } } },
	{ C.ActiveBoostsClient, {
		{ "local badgeHolder = ", "local rest = skin ~= nil and require(Shared.Config.GlowUI).On(\"IconRest\")\nlocal badgeHolder = " },
		{ "local function makeBadge(label: string, x: number, y: number, w: number, shown: string?)\n", [[
-- (switch IconRest) a boost is a small coloured card: its picture, how much, one word
local WORD = { ["biceps-flexed"] = { "EXP", "Blue", "star_blue" }, coin = { "Coins", "Gold", "coins" }, timer = { "Speed", "Orange", "bolt" }, zap = { "Stamina", "Green", "treadmill" }, ["heart-pulse"] = { "Cardio", "Green", "treadmill" },
	flame = { "Pump", "Red", "flame" }, dumbbell = { nil, "Purple", "dumbbell" } }
local function brightWords(label: string, short: boolean): string
	local num, after = label:match("^(%S+x)%s+(.+)$")
	local time = label:match("%((%w+)%)$")
	local word = (WORD[iconOf[label] or ""] or {})[1] or (after or ""):match("^(.-) today") or ""
	if not num then return if short then "Max" else "Max " .. string.lower(word) end
	word = string.upper(string.sub(word, 1, 1)) .. string.sub(word, 2)
	return num .. (if short then "" else " " .. word) .. (if time then "  " .. time else "")
end
local function brightWidth(words: string): number
	return 10 + BADGE_H + math.ceil(TextService:GetTextSize(words, BADGE_TEXT, Enum.Font.GothamBold, MEASURE_LIMIT).X * 1.14) + 8
end
local function brightBadge(label: string, words: string, x: number, y: number, w: number)
	local look = WORD[iconOf[label] or ""] or { nil, "Blue", "star_blue" }
	local badge = Theme.New("Frame", { Name = "Badge", BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, BADGE_H), Parent = badgeHolder })
	skin.Tile(skin.Under(badge), skin.Color[look[2] ], w, BADGE_H, { k = 0.62, at = false })
	skin.Icon(badge, look[3], 3, -3, BADGE_H + 5)
	skin.Text(badge, words, BADGE_TEXT, BADGE_H + 10, (BADGE_H - BADGE_TEXT) / 2 - 1, w - BADGE_H - 14, nil, Enum.TextXAlignment.Left)
end
local function makeBadge(label: string, x: number, y: number, w: number, shown: string?)
]] },
		{ "player:GetAttribute(\"LiftHud\") ~= true\n	gui.Enabled = show", "player:GetAttribute(\"LiftHud\") ~= true\n	local board = rest and playerGui:FindFirstChild(\"Leaderboard\")\n	if board and board.Enabled then show = false end -- (never on the Top list)\n	gui.Enabled = show" },
		{ "		local w = badgeWidth(shown)\n", "		if rest then shown = brightWords(label, short) end\n		local w = if rest then brightWidth(shown) else badgeWidth(shown)\n" },
		{ "		makeBadge(label, colRight - w, y, w, shown)\n", "		if rest then brightBadge(label, shown, colRight - w, y, w) else makeBadge(label, colRight - w, y, w, shown) end\n" },
	} },
	{ C.LeaderboardClient, {
		{ "\nlocal popping = false", [[

-- (24 Dec, switch IconRest) the steel look: the rubber window, an orange title bar with the trophy, a card for each player
local bright = if ]] .. REST .. [[ then require(UIFolder.IconMenus) else nil
if bright then
	for _, item in ipairs(panel:GetChildren()) do
		if item:IsA("UIStroke") or item:IsA("UIGradient") then item:Destroy() elseif item:IsA("ImageLabel") or item:IsA("Folder") or item.Name == "Rule" then item:Destroy() end
	end
	panel.BackgroundTransparency = 1
	local Paint = require(UIFolder.IconMenus.Paint)
	Paint.Window(bright.Under(panel, -2))
	local band = new("Frame", { Name = "Band", BackgroundTransparency = 1, Position = UDim2.fromOffset(-4, -10), Size = UDim2.new(1, 8, 0, 44), ZIndex = -1, Parent = panel })
	Paint.Band(band, bright.Color.Orange)
	bright.Icon(panel, "trophy", -2, -10, 48)
	title.Text, title.TextSize, title.Position, title.ZIndex = "Top list", 26, UDim2.fromOffset(48, 0), 5
	Paint.Write(title)
	bright.Edge(title, 22)
	count.TextColor3 = Color3.new(1, 1, 1)
	Paint.Write(count)
	bright.Edge(count, count.TextSize)
end

local popping = false]] },
		{ "	row = { frame = frame, rank = rank,", [[
	if bright then
		frame.BackgroundTransparency = 1
		bright.Tile(bright.Under(frame, -1), if mine then bright.Color.Gold else bright.Color.Blue, WIDTH - 16, ROW, { k = 0.8, at = false, calm = not mine })
		for _, item in ipairs(frame:GetChildren()) do
			if item:IsA("TextLabel") then
				local old = item:FindFirstChildOfClass("UIStroke")
				if old then old:Destroy() end
				require(UIFolder.IconMenus.Paint).Write(item)
				bright.Edge(item, item.TextSize)
			end
		end
	end
	row = { frame = frame, rank = rank,]] },
	} },
	{ C.AdventClient, {
		{ "local function showPrize(index: number)\n", "local won = {} -- (switch IconXmas: what came out of the last Star Present, its picture, how to draw the page again)\nlocal function showPrize(index: number)\n" },
		{ "XmasFX.Burst(XmasFX.Center(prizeTile), rc,", "won.prize, won.n = r, (won.n or 0) + 1\n	if won.show then won.show() end\n	XmasFX.Burst(XmasFX.Center(won.pic or prizeTile), rc," },
		{ "prize = (Advent.Rewards[Advent.Days].name or \"Big gift\") .. \"!\"", "prize = (Advent.ShopById[Advent.Rewards[Advent.Days].unlock or \"\"] or { name = \"Big gift\" }).name .. \"!\"" },
		{ "		tab = function()\n			for id, p in pairs(pages) do if p.Visible then return id end end\n			return \"Calendar\"\n		end,\n", [[
		tab = function()
			for id, p in pairs(pages) do if p.Visible then return if id == "Saturday" then "Rewards" else id end end
			return "Calendar"
		end,
]] .. "@FIELDS@" },
	} },
}
local FIELDS = [[
		format = Kit.Format,
		now = function()
			local out = { tostring(won.n), tostring(player:GetAttribute("Pass_HolidayPass")) }
			for _, list in ipairs({ Advent.Shop, Advent.Climb, Advent.Saturday }) do
				for _, item in ipairs(list) do table.insert(out, tostring(owns(item.id)) .. tostring(climbWearing(item)) .. (if Advent.DropOpen(item) then "" else satLeft(item.day))) end
			end
			return table.concat(out, ",")
		end,
		prizes = function()
			local out = {}
			for _, list in ipairs({ Advent.Shop, Advent.Saturday }) do for _, item in ipairs(list) do table.insert(out, won.entry(item)) end end
			return out
		end,
		climb = function()
			local out = {}
			for i, item in ipairs(Advent.Climb) do table.insert(out, won.entry(item, i)) end
			return out
		end,
		use = function(id)
			local item = Advent.ShopById[id]
			if not Advent.DropOpen(item) then return end
			if owns(id) then
				local on = climbWearing(item)
				if item.kind == "aura" then ReplicatedStorage.Remotes.PlayerAction:FireServer("AuraEquip", if on then nil else id) else remote:FireServer(if on then "TakeOff" else "Wear", id) end
			elseif canesNow() >= item.price then remote:FireServer("Buy", id)
			else won.need(item.price) end
		end,
		seen = function(id, face, pic)
			local c = cards[id]
			if c then c.card, c.pic = face, pic end -- (the burst when you get it)
		end,
		packs = function()
			local Monetization, out = require(Shared.Config.Monetization), {}
			local base = Monetization.ProductByKey.Canes150
			for _, key in ipairs({ "Canes150", "Canes500", "Canes1600" }) do
				local p = Monetization.ProductByKey[key]
				if p and p.id then
					local more = if p == base or not base then 0 else math.floor(((p.canes / p.price) / (base.canes / base.price) - 1) * 20 + 0.5) * 5
					table.insert(out, { key = key, canes = p.canes, price = p.price, more = if more > 0 then more else nil, buy = function() pcall(function() game:GetService("MarketplaceService"):PromptProductPurchase(player, p.id) end) end })
				end
			end
			return out
		end,
		pass = function()
			local pass = require(Shared.Config.Monetization).PassByKey.HolidayPass
			if not (pass and pass.id) then return nil end
			return { price = pass.price, mine = player:GetAttribute("Pass_HolidayPass") == true, buy = function() pcall(function() game:GetService("MarketplaceService"):PromptGamePassPurchase(player, pass.id) end) end }
		end,
		gift = won.gift(),
		present = { price = Advent.Present.Price, list = won.list(), got = function() return won.prize and won.line(won.prize) end, seen = function(pic) won.pic = pic end,
			open = function()
				if opening then return end
				if canesNow() < Advent.Present.Price then return won.need(Advent.Present.Price) end
				opening = true
				remote:FireServer("OpenPresent")
				task.delay(4, function() opening = false end)
			end },
]]
local HELP = [[
	local IconArt = require(Shared.Config.IconArt)
	local nice = require(Shared.UI.IconMenus.Dress).Write
	function won.need(price: number)
		Audio.Denied()
		Notify.Reward("Need " .. Kit.Format(price - canesNow()) .. " more", "Every lift gives Candy Canes. Blizzard = 3x!", "gift", Colors.Muted)
	end
	function won.entry(item, step: number?)
		local state = if not Advent.DropOpen(item) then "soon" elseif owns(item.id) then (if climbWearing(item) then "worn" else "mine") elseif canesNow() >= item.price then "ready" else "save"
		return { id = item.id, name = item.name, image = item.image, perk = nice(boostText(item) or item.line), price = item.price, color = item.color, step = step, state = state, left = if state == "soon" then satLeft(item.day) else nil }
	end
	function won.line(r)
		local boost, parts = r.item and Boosts.ById[r.item], {}
		if r.item then table.insert(parts, (if (r.n or 1) > 1 then r.n .. " " else "") .. (if r.item == "Shake" then "Shakes" else boost and boost.name or r.item)) end
		if r.dna then table.insert(parts, r.dna .. " DNA") end
		if r.coins then table.insert(parts, (if r.item then Kit.Short(r.coins) else Kit.Format(r.coins)) .. " coins") end
		return { rarity = r.rarity, art = if r.item then IconArt.Item[r.item] or "shaker" elseif r.dna then "dna" else "coins", text = table.concat(parts, " + ") }
	end
	function won.list()
		local out, total = {}, 0
		for _, r in ipairs(Advent.Present.Rewards) do total += r.w end
		for _, r in ipairs(Advent.Present.Rewards) do
			local line = won.line(r)
			line.chance = string.format("%g%%", math.floor(r.w / total * 1000 + 0.5) / 10)
			table.insert(out, line)
		end
		return out
	end
	function won.gift()
		local Picker, Monetization, choices = require(Shared.UI.GiftPicker), require(Shared.Config.Monetization), {}
		for _, key in ipairs({ "Canes150", "Canes500", "Canes1600" }) do
			local p = Monetization.ProductByKey[key]
			if p and Picker.Can("product", key) then table.insert(choices, { kind = "product", key = key, label = "+" .. Kit.Format(p.canes), width = 84 }) end
		end
		if Picker.Can("pass", "HolidayPass") then table.insert(choices, { kind = "pass", key = "HolidayPass", label = "Holiday Pass", width = 124 }) end
		if #choices == 0 then return nil end
		return function() Picker.Open(choices[1].kind, choices[1].key, { choices = choices, back = function() modal.open() end }) end
	end
]]
for _, item in ipairs(PATCH) do
	if item[1] == C.AdventClient then
		local list = item[2]
		local a = string.find(list[#list][2], "@FIELDS@", 1, true)
		list[#list][2] = string.sub(list[#list][2], 1, a - 1) .. FIELDS
		table.insert(list, { "	local screen = require(Shared.UI.IconMenus.Xmas).Start(", HELP .. "	local screen = require(Shared.UI.IconMenus.Xmas).Start(" })
		table.insert(list, { "	calendarPage:GetPropertyChangedSignal(\"Visible\"):Connect(screen.refresh)\n", "	for _, p in pairs(pages) do p:GetPropertyChangedSignal(\"Visible\"):Connect(screen.refresh) end\n	won.show = screen.refresh\n	player:GetAttributeChangedSignal(\"Pass_HolidayPass\"):Connect(screen.refresh)\n" })
	end
end
local bad, ready = {}, {}
for _, item in ipairs(PATCH) do
	local where, src = item[1], item[1].Source
	for i, p in ipairs(item[2]) do
		local a, b = string.find(src, p[1], 1, true)
		if not a then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": not found")
		elseif string.find(src, p[2], 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": already in")
		elseif string.find(src, p[1], b + 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": found twice")
		else src = string.sub(src, 1, a - 1) .. p[2] .. string.sub(src, b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then table.insert(bad, where:GetFullName() .. ": " .. tostring(err)) end
	table.insert(ready, { where, src })
end
if #bad > 0 then return "NOTHING WRITTEN\n" .. table.concat(bad, "\n") end
for _, r in ipairs(ready) do
	-- (a script over 200,000 letters cannot be set through .Source)
	if #r[2] >= 200000 then game:GetService("ScriptEditorService"):UpdateSourceAsync(r[1], function() return r[2] end) else r[1].Source = r[2] end
end
return "patched " .. #ready .. " scripts"
