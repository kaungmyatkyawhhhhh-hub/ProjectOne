-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- SHOP (switch IconShop): Shared/UI/GlowStore (built, off) with the bought icons. Every price, product and buy button is StoreClient's own, untouched.
local PATCH = {
	{ C.StoreClient, {
		{ "if require(Shared.Config.GlowUI).On(\"Windows\") and not require(Shared.Config.GlowUI).OldFrame.Store then\n",
			"if (require(Shared.Config.GlowUI).On(\"Windows\") or require(Shared.Config.GlowUI).On(\"IconShop\")) and not require(Shared.Config.GlowUI).OldFrame.Store then -- (after Christmas: IconShop)\n" },
		{ "		modal = modal, items = items, tabs = tabs, hasTab = hasTab,", "		icons = if require(Shared.Config.GlowUI).On(\"IconShop\") then require(Shared.UI.IconMenus.Shop) else nil,\n		modal = modal, items = items, tabs = tabs, hasTab = hasTab," },
	} },
	{ S.UI.Glow, {
		{ "		left, right = math.max(safe.Min.X, 0), math.max(full.X - safe.Max.X, 0)\n	end)\n	local bar = GuiService.TopbarInset\n", "		zero = (GuiService :: any):GetInsetArea(Enum.ScreenInsets.None).Min.X\n		left, right = math.max(safe.Min.X - zero, 0), math.max(full.X - (safe.Max.X - zero), 0)\n	end)\n	local bar = GuiService.TopbarInset\n" },
		{ "	local left, right = 0, 0\n	pcall(function()\n", "	local left, right = 0, 0\n	local zero = 0 -- (a phone with a notch: Roblox counts from the safe area, so the screen itself starts at -62)\n	pcall(function()\n" },
		{ "barLeft = bar.Min.X / scale / blow", "barLeft = (bar.Min.X - zero) / scale / blow" },
	} },
	{ S.UI.GlowStore, {
		{ "	local modal = ctx.modal\n", "	local modal = ctx.modal\n	local icons, M = ctx.icons, if ctx.icons then require(script.Parent.IconMenus) else nil -- (after Christmas, switch IconShop: the bought icons)\n	local tilt = nil -- (switch Tilt3D)\n	local function tapRoom(w: number, h: number): UDim2 return UDim2.fromOffset(math.max(w, M.Touch), math.max(h, M.Touch)) end\n	local function purseText(): string -- (a phone has no room for 1,251,300 beside four tabs)\n		local text = ctx.coins()\n		return if icons and Glow.Screen().phone and not string.find(text, \"%a\") then Kit.Short(tonumber((string.gsub(text, \"%D\", \"\"))) or 0) else text\n	end\n" },
		{ "		if ui and sig == drawn then ui.coins.Text = ctx.coins() return end\n", "		if ui and sig == drawn then ui.coins.Text = purseText() return end\n" },
		{ "		local cw = if ph then 100 else 156\n", "		local cw = if ph then (if icons then 84 else 100) else 156\n" },
		{ "Glow.Text(purse, ctx.coins(),", "Glow.Text(purse, purseText()," },
		{ "if entry.item.key == ctx.bestSeller and not ctx.owned(entry) then", "if entry.item.key == ctx.bestSeller and not icons and not ctx.owned(entry) then" },
		{ "Size = UDim2.fromOffset(w, h) }, parent)\n		local k = math.clamp(h / 60, 0.5, 1)\n		if kind == \"green\" then Glow.Piece(b, \"green\", k) else Glow.Glass(b, k) end\n		robuxRow(b, text, robux, size, if kind == \"off\" then Glow.Quiet else WHITE)\n",
			"Size = UDim2.fromOffset(w, h) }, parent)\n		local k = math.clamp(h / 60, 0.5, 1)\n		local face = b\n		if icons then -- (the finger gets more room than the picture shows)\n			b.Size = tapRoom(w, h)\n			face = New(\"Frame\", { Name = \"Face\", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(w, h) }, b)\n		end\n		if kind == \"green\" then Glow.Piece(face, \"green\", k) else Glow.Glass(face, k) end\n		robuxRow(face, text, robux, size, if kind == \"off\" then Glow.Quiet else WHITE)\n" },
		{ "		local id = (GlowUI.StorePictures or {})[idOf(entry)]\n", "		local own = icons and icons.Picture(parent, entry, cx, cy, box)\n		if own then return own end\n		local id = (GlowUI.StorePictures or {})[idOf(entry)]\n" },
		{ "		if art then Glow.Image(parent, art, {", "		if art and icons then M.Icon(parent, if art == \"i_exp\" then \"star_blue\" else \"coins\", x, y - size * 0.1, s * 1.1)\n		elseif art then Glow.Image(parent, art, {" },
		{ "			local ns, ls = if ph then 24 else 44, if ph then 14 else 19\n", "			local ns, ls = if ph then (if icons then 32 else 24) else 44, if ph then (if icons then 17 else 14) else (if icons then 24 else 19)\n			if icons and icons.Words[entry.item.key] and not icons.Words[entry.item.key][3] then line = icons.Words[entry.item.key][2] end\n" },
		{ "		elseif ph then\n			-- (23 Dec: the perk words were 7 px high)", "		elseif icons then\n			icons.Card(b, entry, name, line, w, h, not text, function(face, cx, cy, size)\n				px, py, box = cx, cy, size\n				Glow.Image(inside, \"soft\", { ImageColor3 = color, ImageTransparency = 0.55, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.3, 0.4), Size = UDim2.fromScale(1.2, 1.4) })\n				return picture(face, entry, cx, cy, size)\n			end, function(face, x0, y0, bw, bh) press(face, \"Buy\", text, robux, kind, x0, y0, bw, bh, 21, function() buyNow(entry) end) end)\n		elseif ph then\n			-- (23 Dec: the perk words were 7 px high)" },
		{ "			local s = if ph then 11.5 elseif", "			local s = if ph then (if icons then 13 else 11.5) elseif" },
		{ "		if not text then\n			-- yours:", "		if not text and (tall or not icons) then\n			-- yours:" },
		{ "		local title = Glow.Text(stage, \"Store\", if ph then 26 else 40, titleX,", "		if icons then\n			M.Floor(stage)\n			local s0 = if ph then 50 else 64\n			M.Icon(stage, \"bag\", titleX - 6, if ph then 3 else math.clamp(s.barBottom + 1, 30, 68) - 8, s0, { Name = \"TitleIcon\" })\n			titleX += s0\n		end\n		local title = Glow.Text(stage, if icons then \"Shop\" else \"Store\", if ph then 26 else 40, titleX," },
		{ "titleX + widthOf(\"Store\", if ph", "titleX + widthOf(if icons then \"Shop\" else \"Store\", if ph" },
		{ "		close.Activated:Connect(modal.close)\n", "		close.Activated:Connect(modal.close)\n		if icons then New(\"TextButton\", { Name = \"Room\", Text = \"\", Selectable = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = tapRoom(th, th) }, close).Activated:Connect(modal.close) end\n" },
		{ "		Glow.Image(purse, \"i_coin\", {", "		if icons then M.Icon(purse, \"coins\", if ph then 3 else 6, if ph then 6 else 5, if ph then 32 else 40) end\n		Glow.Image(purse, \"i_coin\", { Visible = not icons," },
		{ "				local w = widthOf(tab.text, ts) + (if ph then 18 else 36)\n", "				local look = icons and icons.Tab[tab.id]\n				if look then tab = { id = tab.id, text = look[1], art = look[2] } end\n				local pic = if look then (if ph then 28 else 40) else 0\n				local w = widthOf(tab.text, ts) + (if look then pic + (if ph then 8 else 22) elseif ph then 18 else 36)\n" },
		{ "			local b = New(\"TextButton\", { Name = tab.id, Text = \"\", AutoButtonColor = false, Position = UDim2.fromOffset(tx, 0), Size = UDim2.new(0, w, 1, 0) }, row)\n",
			"			local b = New(\"TextButton\", { Name = tab.id, Text = \"\", AutoButtonColor = false, Position = UDim2.fromOffset(tx, 0), Size = UDim2.new(0, w, 1, 0) }, row)\n			if icons then New(\"TextButton\", { Name = \"Room\", Text = \"\", Selectable = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = tapRoom(w, th) }, b).Activated:Connect(function() ctx.pickTab(tab.id) end) end\n" },
		{ "			Glow.Text(b, tab.text, ts, 0, 0, w, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),", "			local pic = if tab.art then (if ph then 28 else 40) else 0\n			if tab.art then M.Icon(b, tab.art, if ph then 4 else 8, (th - pic) / 2, pic) end\n			Glow.Text(b, tab.text, ts, 0, 0, w - pic - (if tab.art then 6 else 0), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, pic + (if tab.art then 4 else 0), 0.5, 0)," },
		{ "		holder:ClearAllChildren()\n		local s = Glow.Screen()\n", "		local GuiService = game:GetService(\"GuiService\")\n		local on = if icons then GuiService.SelectedObject else nil -- (a controller keeps its place when the Shop is drawn again)\n		on = if on and on:IsDescendantOf(holder) then on.Name else nil\n		if tilt then tilt.start(ui == nil) end\n		holder:ClearAllChildren()\n		local s = Glow.Screen()\n" },
		{ "		New(\"TextButton\", { Name = \"Shade\", Text = \"\", AutoButtonColor = false, Selectable = false, BackgroundColor3 = Color3.fromHex(\"#07080A\"), BackgroundTransparency = 0.3, Size = UDim2.fromScale(1, 1) }, root)\n		Glow.Image(root, \"vignette\", { Size = UDim2.fromScale(1, 1) })\n		for _ = 1, 2 do\n",
			"		local flat = not (tilt and tilt.active()) -- (in 3D the dark sheet behind the window does this)\n		if flat then\n			New(\"TextButton\", { Name = \"Shade\", Text = \"\", AutoButtonColor = false, Selectable = false, BackgroundColor3 = Color3.fromHex(\"#07080A\"), BackgroundTransparency = 0.3, Size = UDim2.fromScale(1, 1) }, root).Activated:Connect(function() if icons then modal.close() end end)\n			Glow.Image(root, \"vignette\", { Size = UDim2.fromScale(1, 1) })\n		end\n		for _ = 1, if flat then 2 else 0 do\n" },
		{ "			Glow.Text(t, tag, s, 0, 0, tw,", "			if icons then M.Soft(t, if ph then 5 else 7) end\n			Glow.Text(t, tag, s, 0, 0, tw," },
		{ "			if on then Glow.Solid(b, WHITE, 9, { Name = \"Face\", Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 1, -10) }) end\n", "			if on then\n				local plate = Glow.Solid(b, WHITE, 9, { Name = \"Face\", Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 1, -10) })\n				if icons then M.Soft(plate, 9) end\n			end\n" },
		{ "		ui = new\n", "		ui = new\n		if on then GuiService.SelectedObject = stage:FindFirstChild(on, true) or stage:FindFirstChild(\"Buy\", true) or stage:FindFirstChild(\"Close\", true) end\n" },
		{ "		opened = false\n		holder:ClearAllChildren()\n", "		opened = false\n		if tilt then tilt.stop(true) end\n		holder:ClearAllChildren()\n" },
		{ "	local api = {}\n", "	tilt = if icons then require(script.Parent.IconMenus.Tilt).Attach(modal, holder, modal.close) else nil\n	local api = {}\n" },
	} },
}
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
