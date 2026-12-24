-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- THE BRIGHT LOOK (switch IconSkin, off). Last of all, on the game as v4841 left it: run 0_modules.luau first (the drawing is all in UI/IconMenus), then this one.
-- Drawings and numbers: Art/UIKit/pack_tricks_24dec. Studio: workspace attribute TestIconSkin = true.
local SKIN = "(require(Shared.Config.GlowUI).On(\"IconWalk\") and require(Shared.Config.GlowUI).On(\"IconSkin\"))"
local PATCH = {
	{ S.Config.GlowUI, {
		{ "	Tilt3D = false, -- the windows above hang in 3D and turn towards the mouse\n", "	Tilt3D = false, -- the windows above hang in 3D and turn towards the mouse\n	IconSkin = false, -- the bright look of all of them: coloured cards in one dark window\n	IconLive = false, -- (bright look) your live character on the Shop's VIP card; off = your head picture with the crown\n",
			"	Tilt3D = true, -- the windows above hang in 3D and turn towards the mouse\n", "	Tilt3D = true, -- the windows above hang in 3D and turn towards the mouse\n	IconSkin = false, -- the bright look of all of them: coloured cards in one dark window\n	IconLive = false, -- (bright look) your live character on the Shop's VIP card; off = your head picture with the crown\n" },
	} },
	{ S.UI.GlowStore, {
		{ "	local tilt = nil -- (switch Tilt3D)\n", [[
	local skin = M ~= nil and M.Skin() -- (switch IconSkin: the bright look, drawn in IconMenus)
	local function say(parent: Instance, text: string, size: number, x: number, y: number, w: number, props: { [string]: any }): TextLabel
		if skin then return M.Text(parent, text, size, x, y + size * 0.085, w, nil, Enum.TextXAlignment.Left, props) end
		return Glow.Text(parent, text, size, x, y, w, props)
	end
	local tilt = nil -- (switch Tilt3D)
]] },
		{ "return if icons and Glow.Screen().phone and", "return if icons and (skin or Glow.Screen().phone) and" },
		{ "	local function lightOf(entry): Color3\n", "	local function lightOf(entry): Color3\n		if skin then return icons.Color(entry, if LIGHT[idOf(entry)] then Color3.fromHex(LIGHT[idOf(entry)]) else ctx.color(entry)) end\n" },
		{ "		local label = Glow.Text(parent, text, size, 0, 0, 10, { Name = \"Words\"", "		local label = say(parent, text, size, 0, 0, 10, { Name = \"Words\"" },
		{ "TextStrokeTransparency = 0.75 })\n		New(\"UISizeConstraint\"", "TextStrokeTransparency = 0.75 })\n		if skin then label.Position -= UDim2.fromOffset(0, 1) end -- (over the button's lip)\n		New(\"UISizeConstraint\"" },
		{ "		if kind == \"green\" then Glow.Piece(face, \"green\", k) else Glow.Glass(face, k) end\n", "		if skin then M.Plate(face, kind, h) elseif kind == \"green\" then Glow.Piece(face, \"green\", k) else Glow.Glass(face, k) end\n" },
		{ "		if kind ~= \"off\" then\n			Glow.Press(b)\n", "		if kind ~= \"off\" then\n			if skin then M.Press(b, face, w, 12) else Glow.Press(b) end\n" },
		{ "		Glow.Text(parent, text, size, x + dx, y, w - dx, props)\n", "		say(parent, text, size, x + dx, y, w - dx, props)\n" },
		{ "		Glow.Glass(b, if ph then 0.86 else 1, color, star)\n", "		if skin then M.Tile(b, color, w, h, { calm = mine, at = if tall then { w / 2, h * 0.35 } else { w * 0.25, h * 0.33 } }) else Glow.Glass(b, if ph then 0.86 else 1, color, star) end\n" },
		{ "UDim2.new(1, -4, 1, -4) }, b)\n		local name, line = words(entry)\n", "UDim2.new(1, -4, 1, -4), Visible = not skin }, b)\n		local name, line = words(entry)\n" },
		{ "		local px, py, box\n		if tall then\n", [[
		local px, py, box
		local vip = skin and tall and entry.item.key == "VIP" and star
		if vip then
			icons.Vip(b, entry, picture, if text then function(face, x0, y0, bw, bh) press(face, "Buy", text, robux, kind, x0, y0, bw, bh, 28, function() buyNow(entry) end) end else nil)
		elseif tall then
]] },
		{ "			Glow.Text(b, name, ns, pad, ny, w - 2 * pad, { Name = \"Name\" })\n", "			say(b, name, ns, pad, ny, w - 2 * pad, { Name = \"Name\" })\n" },
		{ "				Glow.Text(b, more, es, pad + 1, ey, tw, props)\n", "				say(b, more, es, pad + 1, ey, tw, props)\n" },
		{ "				if left then Glow.Text(b, left,", "				if left then say(b, left," },
		{ "		if not text and (tall or not icons) then\n", "		if not text and (tall or not icons) and not vip then\n" },
		{ "			Glow.Text(b, \"Owned\", if ph then 16 else 20,", "			say(b, \"Owned\", if ph then 16 else 20," },
		{ "			local t = Glow.Solid(b, color, if ph", "			local t = Glow.Solid(b, if skin then M.Color.Coin else color, if ph" },
		{ "			Glow.Text(t, tag, s, 0, 0, tw, { AnchorPoint", "			say(t, tag, s, 0, 0, tw, { TextStrokeTransparency = 1, AnchorPoint" },
		{ "		b.Activated:Connect(function() ctx.pick(entry) end)\n		Glow.Press(b)\n", "		b.Activated:Connect(function() ctx.pick(entry) end)\n		if skin then M.Press(b, b, w, 13) else Glow.Press(b) end\n" },
		{ "		Glow.Glass(left, if ph then 0.86 else 1, color, true)\n", "		if skin then M.Tile(left, color, lw, height, { at = { lw / 2, height / 2 } }) else Glow.Glass(left, if ph then 0.86 else 1, color, true) end\n" },
		{ "		Glow.Image(left, \"soft\", {", "		Glow.Image(left, \"soft\", { Visible = not skin," },
		{ "		Glow.Glass(right, if ph then 0.86 else 1)\n", "		if skin then M.Tile(right, color, rw, height, { calm = true }) else Glow.Glass(right, if ph then 0.86 else 1) end\n" },
		{ "		Glow.Text(right, name, if ph", "		say(right, name, if ph" },
		{ "then Glow.Text(right, text, math.min(", "then say(right, text, math.min(" },
		{ "			Glow.Text(fb, first,", "			say(fb, first," },
		{ "			Glow.Text(right, \"Owned\",", "			say(right, \"Owned\"," },
		{ "		local ph = s.phone\n		local W, H", "		local ph = s.phone or skin -- (the bright look: one layout, bigger on a PC)\n		local W, H" },
		{ "		local side = if ph then math.max(20, math.max(s.left, s.right) + 6) else 34\n		local width = math.min(W, base.X * 1.15)\n", "		local side = if skin then 24 elseif ph then math.max(20, math.max(s.left, s.right) + 6) else 34\n		local width = if skin then M.W else math.min(W, base.X * 1.15)\n" },
		{ "		local new = { root = root, stage = stage, tab = ctx.tab() }\n", [[
		local new = { root = root, stage = stage, tab = ctx.tab() }
		if skin then
			local k, left = M.Fit(s)
			New("UIScale", { Scale = k }, stage)
			M.Floor(stage)
			local tabs = {}
			for _, tab in ipairs(ctx.tabs) do
				local look = icons.Tab[tab.id]
				if (ctx.hasTab[tab.id] and filled(tab.id)) or tab.id == ctx.tab() then table.insert(tabs, { id = tab.id, text = look[1], art = look[2] }) end
			end
			local top = { click = function() end, shut = modal.close }
			M.Top(stage, s, k, left, { title = "Shop", art = require(script.Parent.Parent.Config.IconArt).Button.Shop, color = "Orange", tabs = tabs, tab = ctx.tab, pick = ctx.pickTab, tabName = true, have = purseText }, top)
			new.coins = top.have
		else
]] },
		{ "		-- the cards\n		local y0 = if ph then 62 else 118\n		local height = base.Y - y0 - (if ph then 12 else 33)\n		local inner = width - 2 * side\n", "		end\n		-- the cards\n		local y0 = if skin then 64 elseif ph then 62 else 118\n		local height = if skin then 308 else base.Y - y0 - (if ph then 12 else 33)\n		local inner = if skin then 802 else width - 2 * side\n" },
		{ "			local sw = if ph then 268 else 474\n			local rest", "			local sw = if skin then 306 elseif ph then 268 else 474\n			local rest" },
		{ "				local m = 8\n", "				local m = if skin then 12 else 8\n				local g, gy = if skin then 8 else g, if skin then 6 else g\n" },
		{ "				local h = if rows <= 2 then (height - g) / 2 elseif ph then 142 else 266\n", "				local h = if rows <= 2 then (height - gy) / 2 elseif ph then 142 else 266\n" },
		{ "UDim2.fromOffset(inner - left + 2 * m, height + 2 * m), Scroll", "UDim2.fromOffset(inner - left + (if skin then 16 else 2 * m), height + (if skin then 19 else 2 * m)), Scroll" }, -- (never over the window's own edge)
		{ "m + n // cols * (h + g), w, h, false", "m + n // cols * (h + gy), w, h, false" },
		{ "UDim2.fromOffset(0, rows * (h + g) - g + 2 * m)", "UDim2.fromOffset(0, rows * (h + gy) - gy + (if skin then 19 else 2 * m))" },
		{ "		task.defer(Glow.FadeIn, mine.root, 0.2)\n", "		task.defer(if M then M.Fade else Glow.FadeIn, mine.root, 0.2)\n" },
	} },
	{ S.UI.TopBar, {
		{ "				ink.Parent = label\n			end\n", "				ink.Parent = label\n			end\n			local look = require(script.Parent.Parent.Config.GlowUI)\n			if button and look.On(\"IconWalk\") and look.On(\"IconSkin\") then require(script.Parent.IconMenus).Pill(icon, button, label) end -- (the bright look)\n" },
	} },
	{ S.UI.RightColumn, {
		{ "	Loadline.HudPlate(face)\n", "	local look = require(script.Parent.Parent.Config.GlowUI)\n	if look.On(\"IconWalk\") and look.On(\"IconSkin\") then require(script.Parent.IconMenus).Mini(face) else Loadline.HudPlate(face) end -- (the bright look)\n" },
		{ "	Loadline.HudPlate(plate)\n", "	local look = require(script.Parent.Parent.Config.GlowUI)\n	if look.On(\"IconWalk\") and look.On(\"IconSkin\") then require(script.Parent.IconMenus).Mini(plate) else Loadline.HudPlate(plate) end\n" },
	} },
	{ C.ActiveBoostsClient, {
		{ "local badgeHolder = ", "local skin = if " .. SKIN .. " then require(Shared.UI.IconMenus) else nil -- (the bright look)\nlocal badgeHolder = " },
		{ "	Loadline.HudPlate(badge, true)", "	if skin then skin.Mini(badge) else Loadline.HudPlate(badge, true) end" },
		{ "	local id = Icon3D[iconOf[label] or \"sparkles\"] or Icon3D.sparkles\n", "	local id = Icon3D[iconOf[label] or \"sparkles\"] or Icon3D.sparkles\n	if skin then id = require(Shared.Config.IconArt).Get(skin.Boost[iconOf[label] or \"sparkles\"] or \"star_blue\") or id end\n" },
	} },
	{ C.SkateClient, {
		{ "-- skating: a gold ring just outside", "if newArt and " .. SKIN .. " then require(Shared.UI.IconMenus).Behind(button, Color3.fromHex(\"#FF8A3A\"), BUTTON.PcSize) end -- (the bright look)\n-- skating: a gold ring just outside" },
	} },
}
-- (the switch line: Tilt3D is on in the game, off in a fresh copy)
for _, p in ipairs(PATCH[1][2]) do
	if not string.find(S.Config.GlowUI.Source, p[1], 1, true) then p[1], p[2] = p[3], p[4] end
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
